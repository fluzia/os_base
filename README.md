# os_base

Base image build repository. The current implementation is:

- `os_base/rocky/hyper_v`

Current scope:

- stage 1: build the Rocky Linux base image locally with `Packer`
- stage 2: install/deploy on remote Hyper-V with `Terraform`
- stage 3: operating system configuration later, outside this repository scope for now

This scaffold keeps Packer focused on image construction and is split by responsibility:

- build VM definition on Hyper-V
- Rocky Linux installation from ISO
- bootstrap SSH access for first-touch automation
- final template cleanup before sealing the image

The scaffold also avoids hardcoding where it matters operationally. VM shape,
timeouts, boot flow, installer template path, and finalization script path are
all exposed as variables instead of being buried in a single template file.

At this stage, the repository is focused only on local image construction with
`Packer`. Remote Hyper-V deployment is intentionally deferred to the future
`Terraform` stage.

## Layout

- `os_base/rocky/hyper_v/host/Invoke-PackerBuild.ps1`: runs the Rocky build locally
- `os_base/rocky/hyper_v/rocky9/00-required.pkr.hcl`: Packer runtime and plugin requirements
- `os_base/rocky/hyper_v/rocky9/10-vm.pkr.hcl`: Hyper-V build VM definition
- `os_base/rocky/hyper_v/rocky9/20-install.pkr.hcl`: installer rendering and boot flow
- `os_base/rocky/hyper_v/rocky9/30-build.pkr.hcl`: build execution and finalization
- `os_base/rocky/hyper_v/rocky9/base.pkr.hcl`: entry-point marker that documents the split
- `os_base/rocky/hyper_v/rocky9/variables.pkr.hcl`: typed inputs
- `os_base/rocky/hyper_v/rocky9/rocky9-base.auto.pkrvars.hcl.example`: sample variables file
- `os_base/rocky/hyper_v/rocky9/http/ks.cfg.pkrtpl`: Rocky kickstart template
- `os_base/rocky/hyper_v/rocky9/scripts/finalize.sh`: final template cleanup
- `os_base/rocky/hyper_v/terraform`: remote Hyper-V deployment scaffold for the built VHDX

## Build Assumptions

- The local build machine must have Hyper-V working, because the current image build uses the `hyperv-iso` builder.
- The build VM must be attached to a working Hyper-V virtual switch through `switch_name`.
- The current scaffold models a single management interface with static IPv4 and a Hyper-V VLAN tag.
- The management interface is the only NIC expected during the image build. Additional interfaces are intentionally left out of the base image and can be added later during the deployment stage.
- The build VM must be able to fetch the rendered kickstart from Packer's temporary HTTP server and then accept `SSH` from the same local build environment.

## Usage

1. Place the repository on the local build machine under a root such as `C:\Build\os_base`.
2. Copy `os_base/rocky/hyper_v/rocky9/rocky9-base.auto.pkrvars.hcl.example` to `os_base/rocky/hyper_v/rocky9/rocky9-base.auto.pkrvars.hcl`.
3. Edit that `.auto.pkrvars.hcl` file with your real `switch_name`, `iso_url`, `iso_checksum`, and SSH key paths.
4. Run the local wrapper from the repository root:

```powershell
.\os_base\rocky\hyper_v\host\Invoke-PackerBuild.ps1 `
  -RunInit `
  -RunFmt `
  -RunValidate
```

5. Or run `Packer` manually inside `os_base/rocky/hyper_v/rocky9`:

```powershell
packer init .
packer fmt .
packer validate -var-file=rocky9-base.auto.pkrvars.hcl .
packer build -var-file=rocky9-base.auto.pkrvars.hcl .
```

## Notes

- The template uses the Hyper-V `hyperv-iso` builder and a rendered kickstart served by Packer's HTTP server.
- The Hyper-V builder itself still has to exist as a single `source` block, which is why VM creation settings stay together in `10-vm.pkr.hcl`.
- A first Terraform scaffold now exists under `os_base/rocky/hyper_v/terraform` for remote Hyper-V deployment from the VHDX built by Packer.
- The boot command is written for Rocky 9 on a Generation 2 VM and may need small timing adjustments for a specific ISO revision or host console latency.
- The sample vars file uses the Rocky `latest` ISO path on purpose. That means the build is expected to track the newest published Rocky 9 minimal ISO over time rather than stay strictly reproducible.
- If you want controlled and reproducible image builds, replace `latest` with a version-pinned ISO URL and checksum.
- `packer` is not installed in this workspace, so local validation was not run here.
