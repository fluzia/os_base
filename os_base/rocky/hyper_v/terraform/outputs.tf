output "vm_name" {
  value = hyperv_machine_instance.vm.name
}

output "vm_path" {
  value = hyperv_machine_instance.vm.path
}

output "vhd_path" {
  value = hyperv_vhd.os_base_clone.path
}

output "management_switch_name" {
  value = data.hyperv_network_switch.management.name
}
