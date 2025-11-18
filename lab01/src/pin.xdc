
// 输出放在最右侧
set_property -dict {PACKAGE_PIN A21 IOSTANDARD LVCMOS33} [get_ports output_c[3]]
set_property -dict {PACKAGE_PIN E22 IOSTANDARD LVCMOS33} [get_ports output_c[2]]
set_property -dict {PACKAGE_PIN D22 IOSTANDARD LVCMOS33} [get_ports output_c[1]]
set_property -dict {PACKAGE_PIN E21 IOSTANDARD LVCMOS33} [get_ports output_c[0]]



// 输入在最左侧
set_property -dict {PACKAGE_PIN Y9  IOSTANDARD LVCMOS33} [get_ports en]
set_property -dict {PACKAGE_PIN W9  IOSTANDARD LVCMOS33} [get_ports mux_sel]




set_property -dict {PACKAGE_PIN Y7  IOSTANDARD LVCMOS33} [get_ports input_a[3]]
set_property -dict {PACKAGE_PIN Y8  IOSTANDARD LVCMOS33} [get_ports input_a[2]]
set_property -dict {PACKAGE_PIN AB8  IOSTANDARD LVCMOS33} [get_ports input_a[1]]
set_property -dict {PACKAGE_PIN AA8  IOSTANDARD LVCMOS33} [get_ports input_a[0]]


set_property -dict {PACKAGE_PIN V8 IOSTANDARD LVCMOS33} [get_ports input_b[3]]
set_property -dict {PACKAGE_PIN V9 IOSTANDARD LVCMOS33} [get_ports input_b[2]]
set_property -dict {PACKAGE_PIN AB6 IOSTANDARD LVCMOS33} [get_ports input_b[1]]
set_property -dict {PACKAGE_PIN AB7 IOSTANDARD LVCMOS33} [get_ports input_b[0]]

