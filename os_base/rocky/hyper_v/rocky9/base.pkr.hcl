# This file is intentionally kept as an entry-point marker for the Rocky 9
# image build. The actual configuration is split by responsibility:
#
# - 00-required.pkr.hcl: plugin/runtime requirements
# - 10-vm.pkr.hcl: Hyper-V build VM definition
# - 20-install.pkr.hcl: installer/kickstart rendering and boot flow
# - 30-build.pkr.hcl: build execution and finalization
# - variables.pkr.hcl: typed inputs
