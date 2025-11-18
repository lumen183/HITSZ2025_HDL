# 输入端口约束
# clk：晶振输入（100MHz，引脚Y18）
set_property -dict {PACKAGE_PIN Y18 IOSTANDARD LVCMOS33} [get_ports clk]

# rst：按键开关S1（异步复位，引脚R1）
set_property -dict {PACKAGE_PIN R1 IOSTANDARD LVCMOS33} [get_ports rst]

set_property -dict { PACKAGE_PIN V18 IOSTANDARD LVCMOS33 } [get_ports  dout];
set_property -dict { PACKAGE_PIN Y19 IOSTANDARD LVCMOS33 } [get_ports  din];
