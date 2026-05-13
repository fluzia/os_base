# Next Steps

## Current State

- `Packer` stage is focused only on local Rocky Linux base image creation.
- Remote `Packer` orchestration and WinRM helper scripts were removed from the first-stage design.
- `Terraform` stage was introduced for remote Hyper-V deployment.
- `Ansible` is intentionally deferred and is not part of the current implementation.

## What Is Already Done

- Rocky base image structure exists under `os_base/rocky/hyper_v/rocky9`.
- Disk layout, VLAN, management network, and bootstrap image logic were modeled in the Packer stage.
- Remote Hyper-V deployment scaffold exists under `os_base/rocky/hyper_v/terraform`.
- Management switch lookup is validated through a Terraform data source.
- Root documentation exists in `README.md`.
- Technical chat summary exists in `CHAT_CONTEXT.md`.

## Immediate Next Work

1. Review the current Terraform layer for completeness before first real use.
2. Decide whether to keep the current Hyper-V community provider as-is or tighten constraints around it.
3. Validate the local Packer stage on a real Hyper-V build machine.
4. Validate the Terraform stage against the remote Hyper-V host `10.10.4.84`.
5. Confirm the final handoff model between:
   - local VHDX artifact generation
   - remote Hyper-V VM creation

## Likely Terraform Follow-Up

- add variable validation
- decide whether to model extra disks now or later
- decide whether to model additional NICs now or later
- add a root-level section in `README.md` that links more explicitly to the Terraform sub-README
- validate secure boot behavior on the target Hyper-V host

## Likely Packer Follow-Up

- run `packer init`
- run `packer validate`
- test actual ISO boot timing
- confirm kickstart networking works in the local build environment
- confirm the built VHDX is suitable for Terraform cloning on the remote Hyper-V host

## Important Known Constraints

- current Hyper-V remote deployment depends on a community Terraform provider
- current repository does not yet include Ansible
- current documentation assumes:
  - local Packer build
  - remote Terraform deployment

## Start Here On Another Laptop

1. Clone the repository.
2. Read `README.md`.
3. Read `CHAT_CONTEXT.md`.
4. Read this file.
5. Continue from the Terraform validation and local Packer validation steps.
