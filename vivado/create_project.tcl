# Vivado 2020.2: build/vivado/axi_spi_fnd 프로젝트 생성 + Block Design 복원
#   vivado -mode batch -source vivado/create_project.tcl   (GUI: Tools > Run Tcl Script)
set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]

set project_name axi_spi_fnd
set project_dir  [file join $repo_root build vivado]

if {[llength [get_projects -quiet]] > 0} { close_project }
create_project -force $project_name $project_dir -part xc7a35tcpg236-1
set_property board_part digilentinc.com:basys3:part0:1.2 [current_project]
set_property target_language Verilog [current_project]

# RTL (Block Design의 module reference가 참조) / XDC / TB
add_files -norecurse [glob [file join $repo_root src *.v]]
add_files -fileset constrs_1 -norecurse [file join $repo_root constraints Basys-3-Master.xdc]
add_files -fileset sim_1 -norecurse [file join $repo_root tb tb_spi_master.sv]
set_property top tb_spi_axi_master_slave [get_filesets sim_1]
update_compile_order -fileset sources_1

# Block Design
source [file join $repo_root bd design_1.tcl]
set bd_file [get_files design_1.bd]
generate_target all $bd_file
make_wrapper -files $bd_file -top -import
set_property top design_1_wrapper [current_fileset]
update_compile_order -fileset sources_1

puts "CREATE_PROJECT_DONE: [file join $project_dir ${project_name}.xpr]"
