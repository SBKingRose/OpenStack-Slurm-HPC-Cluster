#!/bin/bash
#SBATCH --job-name=array-demo
#SBATCH --partition=compute
#SBATCH --array=1-4
#SBATCH --ntasks=1
#SBATCH --output=array-%A_%a.out
echo "Task $SLURM_ARRAY_TASK_ID of $SLURM_ARRAY_TASK_COUNT"
