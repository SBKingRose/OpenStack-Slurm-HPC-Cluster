#!/bin/bash
#SBATCH --job-name=hello
#SBATCH --partition=compute
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --output=hello-%j.out
#SBATCH --error=hello-%j.err
hostname
echo "Hello from Slurm at $(date)"
srun hostname
