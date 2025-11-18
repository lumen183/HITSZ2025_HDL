# 输入端口约束
# clk：晶振输入（100MHz，引脚Y18）
set_property -dict {PACKAGE_PIN Y18 IOSTANDARD LVCMOS33} [get_ports clk]

# rst：按键开关S1（异步复位，引脚R1）
set_property -dict {PACKAGE_PIN R1 IOSTANDARD LVCMOS33} [get_ports rst]

# button：按键开关S2（控制计数启停，引脚P1）
set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports button]

# cnt：按键开关S3（计数+1输入，引脚P5）
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports cnt]

# en：拨码开关SW0（数码管使能控制，引脚W4）
set_property -dict {PACKAGE_PIN W4 IOSTANDARD LVCMOS33} [get_ports en]


# 输出端口：位选信号led_en[7:0]（数码管0-7使能）
# led_en[0]：数码管0使能（A0，引脚C19）
set_property -dict {PACKAGE_PIN C19 IOSTANDARD LVCMOS33} [get_ports {led_en[0]}]

# led_en[1]：数码管1使能（A1，引脚E19）
set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports {led_en[1]}]

# led_en[2]：数码管2使能（A2，引脚D19）
set_property -dict {PACKAGE_PIN D19 IOSTANDARD LVCMOS33} [get_ports {led_en[2]}]

# led_en[3]：数码管3使能（A3，引脚F18）
set_property -dict {PACKAGE_PIN F18 IOSTANDARD LVCMOS33} [get_ports {led_en[3]}]

# led_en[4]：数码管4使能（A4，引脚E18）
set_property -dict {PACKAGE_PIN E18 IOSTANDARD LVCMOS33} [get_ports {led_en[4]}]

# led_en[5]：数码管5使能（A5，引脚B20）
set_property -dict {PACKAGE_PIN B20 IOSTANDARD LVCMOS33} [get_ports {led_en[5]}]

# led_en[6]：数码管6使能（A6，引脚A20）
set_property -dict {PACKAGE_PIN A20 IOSTANDARD LVCMOS33} [get_ports {led_en[6]}]

# led_en[7]：数码管7使能（A7，引脚A18）
set_property -dict {PACKAGE_PIN A18 IOSTANDARD LVCMOS33} [get_ports {led_en[7]}]


# 输出端口：段选信号led_cx[7:0]（数码管段信号）
# led_cx[0]：A段（CA，引脚F15）
set_property -dict {PACKAGE_PIN F15 IOSTANDARD LVCMOS33} [get_ports {led_cx[0]}]

# led_cx[1]：B段（CB，引脚F13）
set_property -dict {PACKAGE_PIN F13 IOSTANDARD LVCMOS33} [get_ports {led_cx[1]}]

# led_cx[2]：C段（CC，引脚F14）
set_property -dict {PACKAGE_PIN F14 IOSTANDARD LVCMOS33} [get_ports {led_cx[2]}]

# led_cx[3]：D段（CD，引脚F16）
set_property -dict {PACKAGE_PIN F16 IOSTANDARD LVCMOS33} [get_ports {led_cx[3]}]

# led_cx[4]：E段（CE，引脚E17）
set_property -dict {PACKAGE_PIN E17 IOSTANDARD LVCMOS33} [get_ports {led_cx[4]}]

# led_cx[5]：F段（CF，引脚C14）
set_property -dict {PACKAGE_PIN C14 IOSTANDARD LVCMOS33} [get_ports {led_cx[5]}]

# led_cx[6]：G段（CG，引脚C15）
set_property -dict {PACKAGE_PIN C15 IOSTANDARD LVCMOS33} [get_ports {led_cx[6]}]

# led_cx[7]：小数点（DP，引脚E13）
set_property -dict {PACKAGE_PIN E13 IOSTANDARD LVCMOS33} [get_ports {led_cx[7]}]