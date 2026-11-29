# Vitis 2020.2: hw/design_1_wrapper.xsa로 platform + fnd_control 앱 생성 → build/vitis
#   xsct vitis/create_workspace.tcl
# 앱 소스는 sw/fnd_control/src를 링크로 가져오므로 Vitis에서 고친 내용이 레포에 바로 반영됨
set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ..]]
set ws  [file join $repo_root build vitis]
set xsa [file join $repo_root hw design_1_wrapper.xsa]

file mkdir $ws
setws $ws

platform create -name design_1_wrapper -hw $xsa -out $ws
domain create -name standalone_microblaze_0 -os standalone -proc microblaze_0
platform generate

app create -name fnd_control -platform design_1_wrapper -domain standalone_microblaze_0 -template {Empty Application}
importsources -name fnd_control -path [file join $repo_root sw fnd_control src] -soft-link
app build -name fnd_control

puts "CREATE_WORKSPACE_DONE: $ws"
