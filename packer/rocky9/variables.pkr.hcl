variable "build_name" {
  type    = string
  default = "rocky9-hyperv-base"
}

variable "vm_name" {
  type    = string
  default = "rocky9-base"
}

variable "output_directory" {
  type    = string
  default = "output-rocky9-base"
}

variable "switch_name" {
  type = string
}

variable "vm_generation" {
  type    = number
  default = 2
}

variable "enable_secure_boot" {
  type    = bool
  default = false
}

variable "secure_boot_template" {
  type    = string
  default = "MicrosoftUEFICertificateAuthority"
}

variable "use_legacy_network_adapter" {
  type    = bool
  default = false
}

variable "cpus" {
  type    = number
  default = 2
}

variable "memory_mb" {
  type    = number
  default = 4096
}

variable "disk_size_mb" {
  type    = number
  default = 51200
}

variable "disk_block_size_mb" {
  type    = number
  default = 1
}

variable "enable_dynamic_memory" {
  type    = bool
  default = false
}

variable "iso_url" {
  type = string
}

variable "iso_checksum" {
  type = string
}

variable "install_mode" {
  type    = string
  default = "text"
}

variable "install_source" {
  type    = string
  default = "cdrom"
}

variable "language" {
  type    = string
  default = "en_US.UTF-8"
}

variable "keyboard_layout" {
  type    = string
  default = "br-abnt2"
}

variable "timezone" {
  type    = string
  default = "America/Cuiaba"
}

variable "management_network" {
  type = object({
    device_name    = string
    ip_address     = string
    netmask        = string
    nameservers    = list(string)
    hostname       = string
    vlan_id        = number
    gateway        = optional(string)
    activate       = optional(bool, true)
    onboot         = optional(bool, true)
    nodefroute     = optional(bool, true)
    parent_device  = optional(string, "link")
  })
  default = {
    device_name   = "OAM"
    ip_address    = "10.10.4.92"
    netmask       = "255.255.255.0"
    nameservers   = ["10.1.1.7"]
    hostname      = "OS_BASE_TEMP"
    vlan_id       = 4
    activate      = true
    onboot        = true
    nodefroute    = true
    parent_device = "link"
  }
}

variable "management_routes" {
  type = list(object({
    destination = string
    gateway     = string
    metric      = optional(number)
  }))
  default = [
    {
      destination = "192.168.10.0/24"
      gateway     = "10.10.4.1"
    },
    {
      destination = "10.1.1.7/32"
      gateway     = "10.10.4.1"
    }
  ]
}

variable "firewall_enabled" {
  type    = bool
  default = true
}

variable "firewall_services" {
  type    = list(string)
  default = ["ssh"]
}

variable "selinux_mode" {
  type    = string
  default = "enforcing"
}

variable "enabled_services" {
  type    = list(string)
  default = ["sshd"]
}

variable "root_account_locked" {
  type    = bool
  default = true
}

variable "root_password_plaintext" {
  type    = string
  default = null
}

variable "bootstrap_user" {
  type    = string
  default = "svc_packer"
}

variable "bootstrap_ssh_public_key_file" {
  type = string
}

variable "bootstrap_ssh_private_key_file" {
  type = string
}

variable "bootstrap_sudo_nopasswd" {
  type    = bool
  default = true
}

variable "storage_device" {
  type    = string
  default = "sda"
}

variable "bootloader_location" {
  type    = string
  default = "boot"
}

variable "boot_efi_fstype" {
  type    = string
  default = "efi"
}

variable "boot_efi_size_mb" {
  type    = number
  default = 512
}

variable "boot_fstype" {
  type    = string
  default = "ext4"
}

variable "boot_size_mb" {
  type    = number
  default = 1024
}

variable "lvm_volumes" {
  type = list(object({
    pv_name     = string
    vg_name     = string
    lv_name     = string
    mountpoint  = string
    fstype      = string
    size_mb     = number
  }))
  default = [
    {
      pv_name    = "swap"
      vg_name    = "vg_swap"
      lv_name    = "lv_swap"
      mountpoint = "swap"
      fstype     = "swap"
      size_mb    = 2048
    },
    {
      pv_name    = "root"
      vg_name    = "vg_root"
      lv_name    = "lv_root"
      mountpoint = "/"
      fstype     = "xfs"
      size_mb    = 11264
    },
    {
      pv_name    = "var"
      vg_name    = "vg_var"
      lv_name    = "lv_var"
      mountpoint = "/var"
      fstype     = "xfs"
      size_mb    = 10240
    },
    {
      pv_name    = "log"
      vg_name    = "vg_log"
      lv_name    = "lv_log"
      mountpoint = "/var/log"
      fstype     = "xfs"
      size_mb    = 5120
    },
    {
      pv_name    = "audit"
      vg_name    = "vg_audit"
      lv_name    = "lv_audit"
      mountpoint = "/var/log/audit"
      fstype     = "xfs"
      size_mb    = 4096
    },
    {
      pv_name    = "tmp"
      vg_name    = "vg_tmp"
      lv_name    = "lv_tmp"
      mountpoint = "/tmp"
      fstype     = "xfs"
      size_mb    = 3072
    },
    {
      pv_name    = "opt"
      vg_name    = "vg_opt"
      lv_name    = "lv_opt"
      mountpoint = "/opt"
      fstype     = "xfs"
      size_mb    = 8192
    },
    {
      pv_name    = "home"
      vg_name    = "vg_home"
      lv_name    = "lv_home"
      mountpoint = "/home"
      fstype     = "xfs"
      size_mb    = 5632
    },
  ]
}

variable "packages" {
  type = list(string)
  default = [
    "@core",
    "lvm2",
    "openssh-server",
    "python3",
    "sudo",
  ]
}

variable "kickstart_template_path" {
  type    = string
  default = "${path.root}/http/ks.cfg.pkrtpl"
}

variable "boot_wait" {
  type    = string
  default = "5s"
}

variable "boot_key_interval" {
  type    = string
  default = "10ms"
}

variable "boot_command" {
  type    = list(string)
  default = null
}

variable "ssh_timeout" {
  type    = string
  default = "45m"
}

variable "shutdown_command" {
  type    = string
  default = "sudo systemctl poweroff"
}

variable "shutdown_timeout" {
  type    = string
  default = "15m"
}

variable "finalize_script_path" {
  type    = string
  default = "${path.root}/scripts/finalize.sh"
}
