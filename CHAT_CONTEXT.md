# Chat Context

This file captures the current technical context discussed in the chat so the
repository carries the important decisions alongside the code.

## Repository

- GitHub repository: `fluzia/os_base`
- Current branch: `main`
- Current structure focus: `os_base/rocky/hyper_v`

## Scope Split

- Stage 1: build the Rocky Linux base image locally with `Packer`
- Stage 2: deploy/install on remote Hyper-V with `Terraform`
- Stage 3: OS configuration later, outside the current repository scope

## Rocky Base Image Decisions

- Base OS: Rocky Linux 9
- Hyper-V VM generation: 2
- Disk size target for the base image: 50 GB
- Keyboard layout: `br-abnt2`
- Timezone: `America/Cuiaba`

## Storage Layout

- `/boot/efi`: 512 MB
- `/boot`: 1 GB
- `swap`: 2 GB
- `/`: 11 GB
- `/var`: 10 GB
- `/var/log`: 5 GB
- `/var/log/audit`: 4 GB
- `/tmp`: 3 GB
- `/opt`: 8 GB
- `/home`: 5.5 GB

LVM policy used in the image build:

- one VG per mount point for the current base image design
- names follow:
  - `vg_swap/lv_swap`
  - `vg_root/lv_root`
  - `vg_var/lv_var`
  - `vg_log/lv_log`
  - `vg_audit/lv_audit`
  - `vg_tmp/lv_tmp`
  - `vg_opt/lv_opt`
  - `vg_home/lv_home`

## Bootstrap User

- bootstrap user is required only so `Packer` can connect after install
- long-term OS configuration is intentionally deferred
- `Ansible` is not part of the current implementation stage

## Management Network Design

- management interface name: `OAM`
- management IP: `10.10.4.92`
- netmask: `255.255.255.0`
- DNS: `10.1.1.7`
- hostname during base install: `OS_BASE_TEMP`
- VLAN ID: `4`
- no default gateway

Static routes defined for the built image:

- `192.168.10.0/24` via `10.10.4.1`
- `10.1.1.7/32` via `10.10.4.1`

## Hyper-V Remote Deployment Assumptions

- remote Hyper-V host: `10.10.4.84`
- remote Hyper-V user: `Administrator`
- remote deployment is planned through `Terraform`
- the `Terraform` layer validates the management switch by data source

## Tooling Direction

- `Packer` remains responsible for local image creation only
- `Terraform` is being introduced for remote Hyper-V deployment
- the prior WinRM-driven remote Packer orchestration was intentionally removed
  from the first-stage design

## Current Local Changes

At the time this file was created, there were local, uncommitted changes in:

- `README.md`
- `os_base/rocky/hyper_v/host/Invoke-PackerBuild.ps1`
- removal of obsolete remote execution scripts
- addition of `os_base/rocky/hyper_v/terraform/`

