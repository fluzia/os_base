locals {
  vm_path        = replace("${var.vm_root_path}\\${var.vm_name}", "/", "\\")
  vm_vhdx_path   = replace("${local.vm_path}\\${var.vm_name}.vhdx", "/", "\\")
  vm_power_state = var.start_vm ? "Running" : "Off"
}

data "hyperv_network_switch" "management" {
  name = var.management_switch_name
}

resource "hyperv_vhd" "os_base_clone" {
  path   = local.vm_vhdx_path
  source = var.base_vhd_path
}

resource "hyperv_machine_instance" "vm" {
  name                   = var.vm_name
  path                   = local.vm_path
  generation             = var.generation
  processor_count        = var.processor_count
  static_memory          = true
  memory_startup_bytes   = var.memory_startup_bytes
  state                  = local.vm_power_state
  wait_for_ips_timeout   = var.wait_for_ips_timeout
  wait_for_ips_poll_period = var.wait_for_ips_poll_period

  vm_firmware {
    enable_secure_boot              = var.enable_secure_boot ? "On" : "Off"
    secure_boot_template            = var.secure_boot_template
    preferred_network_boot_protocol = "IPv4"
    pause_after_boot_failure        = "Off"

    boot_order {
      boot_type           = "HardDiskDrive"
      controller_number   = 0
      controller_location = 0
    }
  }

  network_adaptors {
    name                = var.management_adapter_name
    switch_name         = data.hyperv_network_switch.management.name
    dynamic_mac_address = true
    vlan_access         = true
    vlan_id             = var.management_vlan_id
    wait_for_ips        = false
  }

  hard_disk_drives {
    controller_type     = "Scsi"
    controller_number   = 0
    controller_location = 0
    path                = hyperv_vhd.os_base_clone.path
  }
}
