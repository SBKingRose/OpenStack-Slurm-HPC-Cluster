#!/usr/bin/env bash
# Quick health check for Slurm controller (run from login/controller node)
set -e
echo "=== Slurm controller ping ==="
scontrol ping
echo "=== Nodes ==="
sinfo -N -l
echo "=== Partitions ==="
sinfo -s
