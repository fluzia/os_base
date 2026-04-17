locals {
  management_network_directive = trimspace(join(" ", compact([
    "network",
    "--bootproto=static",
    "--device=${var.management_network.parent_device}",
    "--vlanid=${var.management_network.vlan_id}",
    "--interfacename=${var.management_network.device_name}",
    "--ip=${var.management_network.ip_address}",
    "--netmask=${var.management_network.netmask}",
    length(var.management_network.nameservers) > 0 ? "--nameserver=${join(",", var.management_network.nameservers)}" : "",
    var.management_network.gateway != null ? "--gateway=${var.management_network.gateway}" : "",
    var.management_network.activate ? "--activate" : "",
    var.management_network.onboot ? "--onboot=on" : "--onboot=off",
    var.management_network.nodefroute ? "--nodefroute" : "",
    "--hostname=${var.management_network.hostname}",
  ])))

  management_routes_post = length(var.management_routes) > 0 ? join("\n", [
    for route in var.management_routes :
    format(
      "nmcli connection modify %s +ipv4.routes \"%s %s%s\"",
      var.management_network.device_name,
      route.destination,
      route.gateway,
      route.metric != null ? format(" %d", route.metric) : ""
    )
  ]) : ""

  network_directive = trimspace(join(" ", compact([
    local.management_network_directive,
  ])))

  firewall_directive = var.firewall_enabled ? trimspace(join(" ", compact([
    "firewall",
    "--enabled",
    length(var.firewall_services) > 0 ? "--service=${join(",", var.firewall_services)}" : "",
  ]))) : "firewall --disabled"

  services_directive = length(var.enabled_services) > 0 ? "services --enabled=\"${join(",", var.enabled_services)}\"" : ""

  rootpw_directive = !var.root_account_locked && var.root_password_plaintext != null ? "rootpw --plaintext ${var.root_password_plaintext}" : "rootpw --lock"

  lvm_partitions = join("\n", [
    for volume in var.lvm_volumes :
    "part pv.${volume.pv_name} --fstype=lvmpv --size=${volume.size_mb} --ondisk=${var.storage_device}"
  ])

  volume_groups = join("\n", [
    for volume in var.lvm_volumes :
    "volgroup ${volume.vg_name} pv.${volume.pv_name}"
  ])

  logical_volumes = join("\n", [
    for volume in var.lvm_volumes :
    volume.mountpoint == "swap" ?
    "logvol swap --fstype=swap --name=${volume.lv_name} --vgname=${volume.vg_name} --size=${volume.size_mb}" :
    "logvol ${volume.mountpoint} --fstype=${volume.fstype} --name=${volume.lv_name} --vgname=${volume.vg_name} --size=${volume.size_mb}"
  ])

  package_lines = join("\n", var.packages)

  rendered_kickstart = templatefile(var.kickstart_template_path, {
    bootstrap_user           = var.bootstrap_user
    bootstrap_ssh_public_key = trimspace(file(var.bootstrap_ssh_public_key_file))
    bootstrap_sudo_nopasswd  = var.bootstrap_sudo_nopasswd
    boot_efi_fstype          = var.boot_efi_fstype
    boot_efi_size_mb         = var.boot_efi_size_mb
    boot_fstype              = var.boot_fstype
    boot_size_mb             = var.boot_size_mb
    bootloader_location      = var.bootloader_location
    firewall_directive       = local.firewall_directive
    install_mode             = var.install_mode
    install_source           = var.install_source
    keyboard_layout          = var.keyboard_layout
    language                 = var.language
    logical_volumes          = local.logical_volumes
    lvm_partitions           = local.lvm_partitions
    management_device_name   = var.management_network.device_name
    management_routes_post   = local.management_routes_post
    network_directive        = local.network_directive
    package_lines            = local.package_lines
    rootpw_directive         = local.rootpw_directive
    selinux_mode             = var.selinux_mode
    services_directive       = local.services_directive
    storage_device           = var.storage_device
    timezone                 = var.timezone
    volume_groups            = local.volume_groups
  })

  boot_command = var.boot_command != null ? var.boot_command : [
    "e<wait>",
    "<down><down><end>",
    " inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg",
    "<leftCtrlOn>x<leftCtrlOff><wait>"
  ]
}
