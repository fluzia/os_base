variable "hyperv_host" {
  type    = string
  default = "10.10.4.84"
}

variable "hyperv_user" {
  type    = string
  default = "Administrator"
}

variable "hyperv_password" {
  type      = string
  sensitive = true
}

variable "hyperv_port" {
  type    = number
  default = 5985
}

variable "hyperv_https" {
  type    = bool
  default = false
}

variable "hyperv_insecure" {
  type    = bool
  default = true
}

variable "hyperv_use_ntlm" {
  type    = bool
  default = true
}

variable "hyperv_tls_server_name" {
  type    = string
  default = ""
}

variable "hyperv_script_path" {
  type    = string
  default = "C:/Temp/terraform_%RAND%.cmd"
}

variable "hyperv_timeout" {
  type    = string
  default = "2m"
}

variable "vm_name" {
  type    = string
  default = "rocky-os-base"
}

variable "vm_root_path" {
  type    = string
  default = "C:/VMs"
}

variable "base_vhd_path" {
  type = string
}

variable "management_switch_name" {
  type = string
}

variable "management_adapter_name" {
  type    = string
  default = "OAM"
}

variable "management_vlan_id" {
  type    = number
  default = 4
}

variable "generation" {
  type    = number
  default = 2
}

variable "processor_count" {
  type    = number
  default = 2
}

variable "memory_startup_bytes" {
  type    = number
  default = 4294967296
}

variable "start_vm" {
  type    = bool
  default = true
}

variable "enable_secure_boot" {
  type    = bool
  default = false
}

variable "secure_boot_template" {
  type    = string
  default = "MicrosoftUEFICertificateAuthority"
}

variable "wait_for_ips_timeout" {
  type    = number
  default = 30
}

variable "wait_for_ips_poll_period" {
  type    = number
  default = 5
}
