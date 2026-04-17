source "hyperv-iso" "rocky9" {
  vm_name          = var.vm_name
  output_directory = var.output_directory
  switch_name      = var.switch_name
  vlan_id          = tostring(var.management_network.vlan_id)

  generation                 = var.vm_generation
  enable_secure_boot         = var.enable_secure_boot
  secure_boot_template       = var.secure_boot_template
  use_legacy_network_adapter = var.use_legacy_network_adapter
  disk_size                  = var.disk_size_mb
  disk_block_size            = var.disk_block_size_mb
  cpus                       = var.cpus
  memory                     = var.memory_mb
  enable_dynamic_memory      = var.enable_dynamic_memory

  iso_url      = var.iso_url
  iso_checksum = var.iso_checksum

  communicator         = "ssh"
  ssh_username         = var.bootstrap_user
  ssh_private_key_file = var.bootstrap_ssh_private_key_file
  ssh_timeout          = var.ssh_timeout

  http_content = {
    "/ks.cfg" = local.rendered_kickstart
  }

  boot_wait         = var.boot_wait
  boot_key_interval = var.boot_key_interval
  boot_command      = local.boot_command

  shutdown_command = var.shutdown_command
  shutdown_timeout = var.shutdown_timeout
}
