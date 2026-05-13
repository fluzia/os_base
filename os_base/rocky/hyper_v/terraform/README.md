# Terraform

Remote Hyper-V deployment layer for the `os_base/rocky/hyper_v` image.

This stage assumes:

- the Rocky base `VHDX` was already built by the local `Packer` stage
- the Hyper-V host is managed remotely through the community `taliesins/hyperv` provider
- only the management interface is created at this stage

## What It Does

- connects to the remote Hyper-V host
- validates the management switch by name through a data source
- clones the base `VHDX`
- creates a Generation 2 VM
- attaches one management NIC
- applies the management VLAN
- starts the VM if requested

## Files

- `00-required.tf`: Terraform and provider requirements
- `provider.tf`: remote Hyper-V provider configuration
- `variables.tf`: input variables
- `main.tf`: switch lookup, VHD clone, and VM creation
- `outputs.tf`: resulting VM and storage outputs
- `terraform.tfvars.example`: example values

## Usage

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set the remote Hyper-V connection values:
   - `hyperv_host`
   - `hyperv_user`
   - `hyperv_password`
3. Set the deployment inputs:
   - `base_vhd_path`
   - `management_switch_name`
   - `vm_name`
4. From this directory, run:

```bash
terraform init
terraform plan
terraform apply
```

## Important Inputs

- `base_vhd_path`: absolute path of the VHDX built by Packer and accessible from the Hyper-V host
- `management_switch_name`: existing Hyper-V switch name on the remote host
- `management_vlan_id`: VLAN for the management NIC
- `vm_root_path`: root folder where the VM files will be created on the Hyper-V host

## Notes

- This provider is community-maintained, not official HashiCorp support.
- The switch is looked up through `data "hyperv_network_switch"` so a bad switch name should fail early during planning/apply.
- This stage does not yet manage additional NICs, extra disks, or post-boot OS configuration.
