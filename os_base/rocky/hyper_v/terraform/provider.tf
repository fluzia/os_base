provider "hyperv" {
  user            = var.hyperv_user
  password        = var.hyperv_password
  host            = var.hyperv_host
  port            = var.hyperv_port
  https           = var.hyperv_https
  insecure        = var.hyperv_insecure
  use_ntlm        = var.hyperv_use_ntlm
  tls_server_name = var.hyperv_tls_server_name
  script_path     = var.hyperv_script_path
  timeout         = var.hyperv_timeout
}
