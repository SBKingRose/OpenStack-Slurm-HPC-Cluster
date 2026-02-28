#!/bin/bash
set -e
# Shared Munge key (created once, reused by all containers)
MUNGE_KEY=/etc/munge/munge.key
if [ ! -s "$MUNGE_KEY" ]; then
  echo "Creating Munge key..."
  dd if=/dev/urandom bs=1 count=1024 of="$MUNGE_KEY" 2>/dev/null
  chown munge:munge "$MUNGE_KEY"
  chmod 400 "$MUNGE_KEY"
fi
chown munge:munge /etc/munge
chmod 711 /etc/munge
service munge start
exec "$@"
