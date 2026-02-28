# OpenStack + Slurm HPC Cluster

Architected and deployed a private cloud HPC cluster using OpenStack and Slurm, enabling distributed workload scheduling across dynamically provisioned compute nodes.

## Architecture

```
                    ┌─────────────────────────────────────────────────────────┐
                    │                    OpenStack Cloud                       │
                    │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │
                    │  │   Nova      │  │   Neutron   │  │   Heat (optional)│  │
                    │  │  (Compute)  │  │  (Network)  │  │   Auto-scaling   │  │
                    │  └──────┬──────┘  └──────┬──────┘  └────────┬────────┘  │
                    │         │                │                   │           │
                    └─────────┼────────────────┼───────────────────┼───────────┘
                              │                │                   │
         ┌────────────────────┼────────────────┼───────────────────┼────────────────────┐
         │                    ▼                ▼                   ▼                    │
         │  ┌──────────────────────────────────────────────────────────────────────┐   │
         │  │                     Slurm Control Plane                                │   │
         │  │  slurmctld │ slurmd (controller) │ slurmdbd │ mysql/mariadb            │   │
         │  └──────────────────────────────────────────────────────────────────────┘   │
         │                              │                                               │
         │         ┌────────────────────┼────────────────────┐                        │
         │         ▼                    ▼                    ▼                        │
         │  ┌─────────────┐      ┌─────────────┐      ┌─────────────┐                 │
         │  │ Slurm       │      │ Slurm       │      │ Slurm       │   Compute      │
         │  │ Compute #1  │      │ Compute #2  │      │ Compute #N  │   Nodes        │
         │  │ (slurmd)    │      │ (slurmd)    │      │ (slurmd)    │   (VMs)        │
         │  └─────────────┘      └─────────────┘      └─────────────┘                 │
         └─────────────────────────────────────────────────────────────────────────────┘
```

## Components

| Component | Role |
|-----------|------|
| **Terraform** | OpenStack resource provisioning: networks, security groups, key pairs, VM flavors, controller + compute node instances |
| **Ansible** | Idempotent Slurm deployment: controller (slurmctld, slurmdbd), compute (slurmd), Munge, NFS/shared storage wiring |
| **Slurm** | Workload manager: job scheduling, fair-share, partitions, dynamic node registration |
| **Docker Compose** | Local demo: single-node Slurm cluster for testing job submission without OpenStack |

## Quick Start (Local Demo)

No OpenStack required. Runs a minimal Slurm cluster in containers:

```bash
cd docker-slurm
docker compose up -d
docker compose exec slurmctld scontrol show nodes
docker compose exec slurmctld sbatch /jobscripts/hello.slurm
```

## Deployment (OpenStack + Slurm)

1. **Provision infrastructure**
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars   # set OpenStack vars, no secrets in repo
   terraform init && terraform plan && terraform apply
   ```

2. **Deploy Slurm**
   ```bash
   cp ansible/inventory/openstack.example.yml ansible/inventory/openstack.yml
   # Edit openstack.yml with controller/compute IPs from Terraform output
   export ANSIBLE_HOST_KEY_CHECKING=False
   ansible-playbook -i ansible/inventory/openstack.yml ansible/playbooks/site.yml
   ```
   For multi-node, ensure Munge key is identical on all hosts (e.g. generate on controller, fetch, then copy to computes in a separate play).

3. **Verify**
   ```bash
   ssh -i <key> ubuntu@<controller-ip> sinfo
   ssh -i <key> ubuntu@<controller-ip> scontrol show nodes
   ```

## Repository Layout

```
.
├── README.md
├── terraform/                 # OpenStack (Nova, Neutron, optional Heat)
├── ansible/                   # Slurm + Munge + shared config
├── slurm/                     # Slurm configs (slurm.conf, etc.)
├── scripts/                   # Health checks, scale hooks
├── examples/                  # Sample job scripts
└── docker-slurm/              # Runnable Slurm demo (Docker Compose)
```

## Technologies

- **OpenStack**: Nova, Neutron, Glance, Keystone; optional Heat for auto-scaling
- **Slurm**: 23.x; slurmctld, slurmd, slurmdbd, accounting
- **Automation**: Terraform (OpenStack provider), Ansible
- **OS**: Ubuntu 22.04 LTS on controller and compute nodes

