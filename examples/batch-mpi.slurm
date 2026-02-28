#!/bin/bash
#SBATCH --job-name=mpi-demo
#SBATCH --partition=compute
#SBATCH --nodes=2
#SBATCH --ntasks-per-node=2
#SBATCH --cpus-per-task=1
#SBATCH --output=mpi-%j.out
#SBATCH --error=mpi-%j.err
#SBATCH --time=00:10:00
module load openmpi 2>/dev/null || true
mpirun -np 4 hostname
