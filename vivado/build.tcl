# 합성 → 구현 → 비트스트림 → hw/design_1_wrapper.xsa (bitstream 포함) export
#   vivado -mode batch -source vivado/build.tcl
set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set xpr [file join $repo_root build vivado axi_spi_fnd.xpr]

if {[llength [get_projects -quiet]] == 0} {
    if {[file isfile $xpr]} { open_project $xpr } else { source [file join $script_dir create_project.tcl] }
}

reset_run synth_1
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "BUILD_FAILED: [get_property STATUS [get_runs impl_1]]"
}

write_hw_platform -fixed -include_bit -force -file [file join $repo_root hw design_1_wrapper.xsa]
puts "BUILD_DONE: hw/design_1_wrapper.xsa"
