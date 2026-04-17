#!/usr/bin/env bash

set -euo pipefail

dnf -y clean all
rm -rf /var/cache/dnf/*
rm -rf /tmp/* /var/tmp/*

rm -f /etc/ssh/ssh_host_*
truncate -s 0 /etc/machine-id
rm -f /var/lib/dbus/machine-id
ln -s /etc/machine-id /var/lib/dbus/machine-id

find /var/log -type f -name '*.log' -exec truncate -s 0 {} \; || true
find /var/log/audit -type f -name '*.log' -exec truncate -s 0 {} \; || true

sync
