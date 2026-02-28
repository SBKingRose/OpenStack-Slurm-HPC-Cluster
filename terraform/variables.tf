# OpenStack authentication - set via env or terraform.tfvars (not committed)
variable "os_auth_url" {
  description = "OpenStack Keystone URL"
  type        = string
}

variable "os_region" {
  description = "OpenStack region"
  type        = string
  default     = "regionOne"
}

variable "os_project_name" {
  description = "OpenStack project/tenant name"
  type        = string
}

variable "os_user_domain_name" {
  description = "User domain name"
  type        = string
  default     = "Default"
}

variable "os_project_domain_name" {
  description = "Project domain name"
  type        = string
  default     = "Default"
}

variable "os_username" {
  description = "OpenStack username"
  type        = string
}

variable "os_password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

# Cluster topology
variable "cluster_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "hpc-slurm"
}

variable "external_network_name" {
  description = "OpenStack external/float network name"
  type        = string
}

variable "image_name" {
  description = "Glance image name (e.g. Ubuntu 22.04)"
  type        = string
  default     = "Ubuntu 22.04"
}

variable "flavor_controller" {
  description = "Nova flavor for Slurm controller"
  type        = string
  default     = "m1.medium"
}

variable "flavor_compute" {
  description = "Nova flavor for Slurm compute nodes"
  type        = string
  default     = "m1.large"
}

variable "compute_node_count" {
  description = "Number of Slurm compute VMs to create"
  type        = number
  default     = 2
}

variable "ssh_key_path" {
  description = "Path to public key for VM access"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_cidrs" {
  description = "CIDRs allowed for SSH (e.g. VPN or office)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
