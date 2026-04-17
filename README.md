# os_base

Base image build repository. The current implementation is:

- `os_base/rocky/hyper_v`

This scaffold keeps Packer focused on image construction and is split by responsibility:

- build VM definition on Hyper-V
- Rocky Linux installation from ISO
- bootstrap SSH access for first-touch automation
- final template cleanup before sealing the image

The scaffold also avoids hardcoding where it matters operationally. VM shape,
timeouts, boot flow, installer template path, and finalization script path are
all exposed as variables instead of being buried in a single template file.

This project assumes `Packer` runs on the Hyper-V host itself. Control from an
external machine is done through `WinRM`, but the actual `packer build` process
still executes locally on the Windows host that owns Hyper-V.

## Layout

- `os_base/rocky/hyper_v/host/winrm/Configure-WinRM.ps1`: prepares WinRM on the Hyper-V host
- `os_base/rocky/hyper_v/host/Invoke-PackerBuild.ps1`: runs the Rocky build locally on the Hyper-V host
- `os_base/rocky/hyper_v/host/Invoke-RemotePackerBuild.ps1`: triggers the build remotely over WinRM HTTP
- `os_base/rocky/hyper_v/rocky9/00-required.pkr.hcl`: Packer runtime and plugin requirements
- `os_base/rocky/hyper_v/rocky9/10-vm.pkr.hcl`: Hyper-V build VM definition
- `os_base/rocky/hyper_v/rocky9/20-install.pkr.hcl`: installer rendering and boot flow
- `os_base/rocky/hyper_v/rocky9/30-build.pkr.hcl`: build execution and finalization
- `os_base/rocky/hyper_v/rocky9/base.pkr.hcl`: entry-point marker that documents the split
- `os_base/rocky/hyper_v/rocky9/variables.pkr.hcl`: typed inputs
- `os_base/rocky/hyper_v/rocky9/rocky9-base.auto.pkrvars.hcl.example`: sample variables file
- `os_base/rocky/hyper_v/rocky9/http/ks.cfg.pkrtpl`: Rocky kickstart template
- `os_base/rocky/hyper_v/rocky9/scripts/finalize.sh`: final template cleanup

## Network

- The build VM must be attached to a working Hyper-V virtual switch through `switch_name`.
- The current scaffold models a single management interface with static IPv4 and a Hyper-V VLAN tag.
- The management interface is the only NIC expected during the build. Additional interfaces are intentionally left out of the base image and can be added later.
- Packer needs that management network to be reachable for two things: the installer must fetch the rendered kickstart from Packer's temporary HTTP server, and Packer must later connect over `SSH` with the bootstrap user.
- If you do not define a default gateway, the Hyper-V host running Packer must still be reachable from the management subnet during build time. Optional static routes can be injected into the installed system, but they are applied in `%post`, after the kickstart has already been fetched.

## Execution Model

1. An external operator or pipeline connects to the Hyper-V host over `WinRM`.
2. The repository is made available on that host.
3. `packer build` is executed on the Hyper-V host, not from the external controller.
4. The build VM is created locally by Hyper-V and the resulting artifact stays on the host unless you copy it elsewhere afterward.

## Host Prerequisites

- Windows host with the Hyper-V role installed and working.
- `packer` installed on the Hyper-V host and available in `PATH`.
- Rocky ISO reachable from the Hyper-V host.
- The project files copied or checked out on the Hyper-V host.
- A private/public SSH keypair available on the Hyper-V host for guest bootstrap access.
- `WinRM` enabled on the Hyper-V host if you intend to trigger builds remotely.

## WinRM Preparation

Use [Configure-WinRM.ps1](/Users/fluzia/Personal/os_base/rocky/hyper_v/host/winrm/Configure-WinRM.ps1) on the Hyper-V host.

Example for HTTPS:

```powershell
.\os_base\rocky\hyper_v\host\winrm\Configure-WinRM.ps1 `
  -Transport HTTPS `
  -CertificateThumbprint '<thumbprint>'
```

Example for HTTP in a lab:

```powershell
.\os_base\rocky\hyper_v\host\winrm\Configure-WinRM.ps1 `
  -Transport HTTP `
  -EnableBasicAuth `
  -AllowUnencrypted
```

The current lab target is Hyper-V host `10.10.4.84` over WinRM HTTP.
Prefer `HTTPS` unless you have a short-lived lab environment.

## Usage

1. Copy `os_base/rocky/hyper_v/rocky9/rocky9-base.auto.pkrvars.hcl.example` to `os_base/rocky/hyper_v/rocky9/rocky9-base.auto.pkrvars.hcl`.
2. Set the Hyper-V switch, Rocky ISO URL/checksum, and your bootstrap SSH key paths.
3. Adjust locale defaults if needed. The scaffold currently defaults to `America/Cuiaba` and `br-abnt2`.
4. On the Hyper-V host, from `os_base/rocky/hyper_v/rocky9`, run:

```bash
packer init .
packer fmt .
packer validate .
packer build .
```

Or run the wrapper on the Hyper-V host:

```powershell
.\os_base\rocky\hyper_v\host\Invoke-PackerBuild.ps1 `
  -ProjectRoot 'C:\Build\os_base' `
  -RunInit `
  -RunFmt `
  -RunValidate
```

And trigger it remotely from an external machine with `WinRM`, for example:

```powershell
.\os_base\rocky\hyper_v\host\Invoke-RemotePackerBuild.ps1 `
  -HyperVHost '10.10.4.84' `
  -Username 'Administrator' `
  -Password 'SET_ME' `
  -ProjectRoot 'C:\Build\os_base' `
  -RunInit `
  -RunFmt `
  -RunValidate
```

## Notes

- The template uses the Hyper-V `hyperv-iso` builder and a rendered kickstart served by Packer's HTTP server.
- The Hyper-V builder itself still has to exist as a single `source` block, which is why VM creation settings stay together in `10-vm.pkr.hcl`.
- The Hyper-V builder does not solve remote Hyper-V administration by itself. The supported approach here is remote control via `WinRM`, with `Packer` still running locally on the Hyper-V host.
- The boot command is written for Rocky 9 on a Generation 2 VM and may need small timing adjustments for a specific ISO revision or host console latency.
- The sample vars file uses the Rocky `latest` ISO path on purpose. That means the build is expected to track the newest published Rocky 9 minimal ISO over time rather than stay strictly reproducible.
- If you want controlled and reproducible image builds, replace `latest` with a version-pinned ISO URL and checksum.
- `packer` is not installed in this workspace, so local validation was not run here.
