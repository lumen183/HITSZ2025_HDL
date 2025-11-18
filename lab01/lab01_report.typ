#let xuehao = "2024111111"
#let name = "ANONYMOUS"
#let experiment = "实验1：Vivado使用与组合电路"
#let class = "计算机与电子通信"

#import "../lib.typ": *
#show: set_my_page(xuehao: xuehao,experiment: experiment)
#import "@preview/cuti:0.2.1": show-cn-fakebold
#show: show-cn-fakebold
#set par(first-line-indent: 2em)

#import "@preview/numbly:0.1.0": numbly




#info(
  name: name,
  id: xuehao,
  class: class,
  experiment: experiment
)


= 多路复用器仿真波形分析
==  仿真波形截图
\

截图见下@fig:simu，从上至下分别为`en`,`mux_sel`,`input_a`,`input_b`, `switch`,其中`switch`的表示为16进制。

#figure(
  image("assets/2025-10-13-12-14-23.png"),
    caption: "仿真波形截图" 
  ) <fig:simu>



== 波形分析



#figure(
  table(
  columns: (1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  align: center,
  [时刻], [en], [mux_sel], [input_a], [input_b], [output_c],
  [0-5ns], [0], [1], [0010], [0001], [1111],
  [5-10ns], [0], [0], [0010], [0001], [1111],
  [10-15ns], [1], [0], [0001], [0001], [0001],
  [15-20ns], [1], [0], [0001], [0001], [0000],
  [20-25ns], [1], [0], [1000], [0100], [0100],
  [25-30ns], [1], [0], [0100], [0001], [0011],
  [30-35ns], [1], [1], [0001], [0000], [0001],
  [35-40ns], [1], [1], [0001], [0001], [0010],
  [40-45ns], [1], [0], [1000], [0100], [1100],
  [45-50ns], [1], [1], [0100], [0001], [0101],

),
  caption: "output_c与其他变量的对应关系"
  )<tab:output_c>

由图表可知

- 其中0-10ns时，`en`信号为0，输出`output_c`为`1111`，符合预期

- 10-30ns,`en`信号为1，`mux_sel`为0，输出`output_c = input_a - input_b`，带入数据可知均符合预期。

- 30-50ns,`en`信号为1，`mux_sel`为1，输出`output_c = input_a + input_b`，也符合预期。

= 多路复用器电路图
== RTL Analysis（RTL分析图）截图
项目的RTL分析图如下：
#image("assets/2025-10-13-14-02-34.png")

==  Synthesis schematic（综合后电路图）截图
项目的Synthesis图如下：
#image("assets/2025-10-13-14-03-00.png")
= 回答问题
    

#question([比特流文件（.bit文件）默认在Vivado工程的哪个子目录下？])
#answer([位于`{project_name}.runs/impl_{n}`目录下，其中`{project_name}`为Vivado工程名，`{n}`为实现次数，从0开始计数。如`mux.runs/impl_1/mux.bit`。])

#question([以指导书所给的3-8译码器工程为例，若芯片型号选xa7a12tcpg238-2I是否可以？如果不可以，会在什么阶段出现什么样的错误？请修改测试，给出“出错的截图”，并说明怎么修改已有的Vivado工程芯片型号。])


#answer([不可以，\
(1)会在执行(*Implementation*)阶段出现错误，错误截图见下@fig:error。如@fig:error 所示，左侧*Synthesis*显示`Complete`，但是*Implementation*和产生比特流阶段显示`Failed`\
观察`Messages`可知，错误的原因是端口不匹配。\
(2)修改方法为：查看左侧`Flow Navigator`，选择`Project Manager`，点击`Settings`，可以弹出`Project Settings`窗口。在其中可以找到`Project Device`，更改芯片架构。

#figure(
  image("assets/2025-10-13-14-45-50.png", width: 100%),
    caption: "出错截图" ,
    placement: bottom
  ) <fig:error>

])