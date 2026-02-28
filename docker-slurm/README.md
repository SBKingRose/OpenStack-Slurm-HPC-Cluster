# Local Slurm Demo (Docker)

Runs a minimal Slurm cluster (1 controller + 1 compute node) with no OpenStack. Uses the same Slurm config patterns as the full deployment.

## Prerequisites

- Docker and Docker Compose v2

## Start cluster

```bash
docker compose up -d
```

Wait until both services are healthy (~30s), then:

```bash
# Node and partition status
docker compose exec slurmctld scontrol show nodes
docker compose exec slurmctld sinfo

# Submit a job
docker compose exec slurmctld sbatch /jobscripts/hello.slurm

# Job queue
docker compose exec slurmctld squeue
```

## Stop

```bash
docker compose down
```
