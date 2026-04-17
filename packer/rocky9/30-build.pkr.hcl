locals {
  build_name = var.build_name
}

build {
  name    = local.build_name
  sources = ["source.hyperv-iso.rocky9"]

  provisioner "shell" {
    execute_command = "chmod +x {{ .Path }}; sudo -E {{ .Vars }} {{ .Path }}"
    script          = var.finalize_script_path
  }
}
