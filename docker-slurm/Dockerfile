FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    munge \
    slurm-wlm \
    slurm-wlm-doc \
    slurmctld \
    slurmd \
    slurm-client \
    && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /var/spool/slurm/ctld /var/spool/slurm/d /var/log/slurm \
    && chown -R slurm:slurm /var/spool/slurm /var/log/slurm
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
