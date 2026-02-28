output "controller_public_ip" {
  description = "Floating IP for Slurm controller (login node)"
  value       = openstack_networking_floatingip_v2.controller.address
}

output "controller_private_ip" {
  description = "Private IP of Slurm controller"
  value       = openstack_compute_instance_v2.controller.network[0].fixed_ip_v4
}

output "compute_private_ips" {
  description = "Private IPs of Slurm compute nodes"
  value       = [for i in openstack_compute_instance_v2.compute : i.network[0].fixed_ip_v4]
}

output "ssh_command" {
  description = "Example SSH command to controller"
  value       = "ssh -i <private_key> ubuntu@${openstack_networking_floatingip_v2.controller.address}"
}
