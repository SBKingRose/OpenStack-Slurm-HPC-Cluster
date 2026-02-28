terraform {
  required_version = ">= 1.0"
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.52"
    }
  }
}

provider "openstack" {
  auth_url    = var.os_auth_url
  region      = var.os_region
  user_name   = var.os_username
  password    = var.os_password
  tenant_name = var.os_project_name
  user_domain_name = var.os_user_domain_name
  project_domain_name = var.os_project_domain_name
}

# Key pair for SSH (public key only in state; private key never in repo)
resource "openstack_compute_keypair_v2" "hpc" {
  name       = "${var.cluster_name}-key"
  public_key = file(pathexpand(var.ssh_key_path))
}

# Private network for Slurm nodes
resource "openstack_networking_network_v2" "slurm" {
  name           = "${var.cluster_name}-net"
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "slurm" {
  name            = "${var.cluster_name}-subnet"
  network_id      = openstack_networking_network_v2.slurm.id
  cidr            = "10.0.1.0/24"
  ip_version      = 4
  dns_nameservers = ["8.8.8.8", "8.8.4.4"]
}

# Router and external connectivity
resource "openstack_networking_router_v2" "slurm" {
  name                = "${var.cluster_name}-router"
  external_network_id = data.openstack_networking_network_v2.ext.id
}

resource "openstack_networking_router_interface_v2" "slurm" {
  router_id = openstack_networking_router_v2.slurm.id
  subnet_id = openstack_networking_subnet_v2.slurm.id
}

# Security group: SSH + Slurm/Munge ports
resource "openstack_networking_secgroup_v2" "slurm" {
  name        = "${var.cluster_name}-sg"
  description = "Slurm controller and compute access"
}

resource "openstack_networking_secgroup_rule_v2" "ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = length(var.allowed_cidrs) > 0 ? var.allowed_cidrs[0] : "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.slurm.id
}

resource "openstack_networking_secgroup_rule_v2" "slurm_controller" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 6817
  port_range_max    = 6817
  remote_ip_prefix = openstack_networking_subnet_v2.slurm.cidr
  security_group_id = openstack_networking_secgroup_v2.slurm.id
}

resource "openstack_networking_secgroup_rule_v2" "slurm_compute" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 6818
  port_range_max    = 6818
  remote_ip_prefix = openstack_networking_subnet_v2.slurm.cidr
  security_group_id = openstack_networking_secgroup_v2.slurm.id
}

resource "openstack_networking_secgroup_rule_v2" "internal_all" {
  direction         = "ingress"
  ethertype         = "IPv4"
  remote_group_id   = openstack_networking_secgroup_v2.slurm.id
  security_group_id = openstack_networking_secgroup_v2.slurm.id
}

# Floating IP pool
data "openstack_networking_network_v2" "ext" {
  name = var.external_network_name
}

# Controller: single node (slurmctld + slurmdbd)
data "openstack_images_image_v2" "ubuntu" {
  name        = var.image_name
  most_recent = true
}

resource "openstack_compute_instance_v2" "controller" {
  name            = "${var.cluster_name}-controller"
  image_id        = data.openstack_images_image_v2.ubuntu.id
  flavor_name     = var.flavor_controller
  key_pair        = openstack_compute_keypair_v2.hpc.name
  security_groups = [openstack_networking_secgroup_v2.slurm.name]

  network {
    uuid = openstack_networking_network_v2.slurm.id
  }

  metadata = {
    role = "slurm-controller"
  }

  user_data = file("${path.module}/../ansible/cloud-init-controller.yml")
}

resource "openstack_networking_floatingip_v2" "controller" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "controller" {
  floating_ip = openstack_networking_floatingip_v2.controller.address
  instance_id = openstack_compute_instance_v2.controller.id
}

# Compute nodes
resource "openstack_compute_instance_v2" "compute" {
  count           = var.compute_node_count
  name            = "${var.cluster_name}-compute-${count.index + 1}"
  image_id        = data.openstack_images_image_v2.ubuntu.id
  flavor_name     = var.flavor_compute
  key_pair        = openstack_compute_keypair_v2.hpc.name
  security_groups = [openstack_networking_secgroup_v2.slurm.name]

  network {
    uuid = openstack_networking_network_v2.slurm.id
  }

  metadata = {
    role = "slurm-compute"
  }

  user_data = templatefile("${path.module}/../ansible/cloud-init-compute.yml", {
    controller_private_ip = openstack_compute_instance_v2.controller.network[0].fixed_ip_v4
  })
}
