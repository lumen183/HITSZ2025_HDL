#import "../lib.typ": *
#let xuehao = "2024111111"
#let name = "ANONIMOUS"
#let experiment = "实验5：状态机"
#let class = "计算机与电子通信"
#show: set_my_page(xuehao: xuehao,experiment: experiment)
#import "@preview/numbly:0.1.0": numbly

#info(
  class:class,
  id:xuehao,
  name:name,
  experiment:experiment
)


= 串口软件数据截图

该模块可以正常输出预期字符`hitsz2024111111`，如@uart_fig 所示。

#figure(
  image("assets/2025-11-18-17-08-31.png"),
  caption: "串口软件发送数据截图"
)<uart_fig>

= 状态转移图

#figure(
  image("assets/2025-11-10-09-02-44.png", width:85%),
  caption: "uart_send的状态机图"
)

其中涉及的信号有：\

- `rst`:复位信号，输入后进入`IDLE`状态。
- `valid`:表示接下来一周期的数据帧有效。
- `frame_end`:表示一个数据帧结束。
- `data`：要发送的数据
- `data_stage`:表示当前发送的数据位位置，在`DATA`状态下每经过一次`frame_end`就加一。
- `dout`: 该状态下输出的数据

状态机逻辑说明如下：

- 一个`clk`信号过去后，如果没有满足相应条件，则保持原状态不变（即default路径）
- 在`IDLE`状态下，如果`valid`信号为1，则进入`START`状态，开始发送数据帧。
- 在`START`状态下，经过一个数据帧结束信号`frame_end`后，进入`DATA`状态，开始发送数据位。
- 在`DATA`状态下，`data_stage`信号表示当前发送的数据位位置，每收到一个`frame_end`信号就加一，从0到7。
- 在`DATA`状态下，如果`data_stage`等于7且收到一个数据帧结束信号`frame_end`，则进入`STOP`状态，开始发送停止位。
- 在`STOP`状态下，`dout`输出停止位，接收到`frame_end`后进入`IDLE`状态。


= 仿真分析
==  仿真波形截图
*信号说明：*
#table(
  column-gutter: 5,
  columns: (1fr, 3fr),
  align: (center, left),
  stroke: none,
  table.hline(),
  [信号名称],[说明],
  table.hline(),
  [clk], [时钟周期],
  [rst], [复位信号],
  [dout], [输出信号],
  [expected_bits], [预期发送的数据],
  [active], [是否正在发送数据],
  [current_state],[状态机当前状态],
  [next_state],[状态机下一个状态],
  [valid], [表示接下来一周期的数据帧有效],
  [frame_end], [表示一个数据帧结束],
  [data_stage], [表示当前发送的数据位位置],
  table.hline(),

)


#figure(
  image("assets/2025-11-10-15-33-16.png"),
  caption: "整体波形图"
)<fig:overall_waveform>

#figure(
  image("assets/2025-11-10-15-39-39.png"),
  caption: "一个数据帧波形图"
)<fig:waveform_per_frame>



==  波形分析

=== 完整波形分析

从整体波形@fig:overall_waveform 中可以看出：
- 本次仿真在复位后，发送了5个数据帧，每个数据帧的`expected_bits`分别可以和`dout`对应

整体波形符合预期。

=== 单数据帧分析
以@fig:waveform_per_frame 图中发送`0x3c`的数据帧为例，分析一个数据帧的发送过程：

- `IDLE->START`：\
  - 首先`valid`信号置为1，`next_state`变为1，随后`current_state`从0(`IDLE`)跳转到1(`START`)，开始发送数据帧。
  - 此时`active`信号也为1，表示正在发送数据。
  - 此时`dout=1`，符合预期。
- `START->DATA`：\
  - 经过一个`frame_end`信号，`current_state`从1(`START`)变为2(`DATA`)，开始发送数据位。
- `DATA->STOP`：\
  - 可见下方的`frame_end`有周期亮起，每次亮起时，`data_stage`加一，`dout`输出对应的数据位。
  - 在`DATA`状态下，经过7个`frame_end`信号之后，`current_state`从2变为3(`STOP`)，进入停止位.
  - 此时的`dout=1`，同时下方的`data_stage`归零，表示发送完毕。
- `STOP->IDLE`：\
  - 在`STOP`状态下，经过一个`frame_end`信号之后，该数据帧结束。
  - `active`置为0，`current_state`变为0(`IDLE`)。
- 待下次`valid`信号到来，进入下一个数据帧。

综上分析可知，该模块可以实现预期的串口发送功能，仿真波形符合预期。

= RTL分析
==  RTL Analysis截图

该模块的整体RTL分析和子模块`uaer_send`如@fig:all 和@fig:uart_send 所示。`uart_send`内部的状态寄存器，次态转移逻辑，输出逻辑如@fig:detail_uart_send 所示。
#figure(
  image("assets/2025-11-06-14-03-01.png"),
  caption: "状态机RTL分析图"
)<fig:all>

#figure(
  image("assets/2025-11-06-14-03-10.png"),
  caption: "uart_send模块RTL分析图"
)<fig:uart_send>

关于`uart_send`的状态寄存，次态转移逻辑，输出逻辑的RTL局部图如@fig:detail_uart_send 所示：
#figure(
  grid(
  rows:3,
  row-gutter:1em,
  subfigure(
  image("assets/2025-11-08-22-11-03.png", width: 95%),
  kind:"subfigure",
  caption: "uart_send模块左侧",
),

  subfigure(
    image("assets/2025-11-08-22-12-15.png", width: 95%),
    kind:"subfigure",
    caption: "uart_send模块中部",
  ),

  subfigure(
    image("assets/2025-11-08-22-12-53.png", width: 95%),
    kind:"subfigure",
    caption: "uart_send模块右侧",
  ),
),
caption: "uart_send模块RTL局部图"
)<fig:detail_uart_send>

== Linter报告截图

经过适当调整后，使得整个项目没有任何Linter警告和错误，截图如@fig:linter_report ：

#figure(
  image("assets/2025-11-06-14-02-05.png"),
  caption: "项目linter报告截图"
) <fig:linter_report>


= 查看指导书回答问题
#question([
   如果仿真波形图中，非复位阶段，信号出现了X或Z，出现的原因可能有哪些？请简要说明。
])

#answer([
  X为不定态，原因可能是：\
  - RTL里声明为reg型的变量，从未被赋值或被错误赋值。
  - RTL里写成了多驱动的代码，即2个及2个以上电路单元驱动同一信号。\
Z为高阻态，原因可能是：\
  - RTL里声明为wire型的变量从未被赋值；
  - 模块例化接口信号未连接
])

#line(length:100%)

#question([
  功能仿真在默认时间内结束，发现仿真时间不够，要继续运行指定时间，要怎么操作？可以文字或截图说明。
])

#answer([
  具体按键如@fig:more_time 所示，
   - 左边箭头指向的是`Run All`，可以运行到`testbench.v`中`$finish`的位置.
   - 中间箭头指向的是是运行指定时间，具体的时间及时间单位可以在右侧的框中设置
   - 右边箭头指向的是`Relaunch`，用来在不重新编译的情况下执行仿真。
  #figure(
    image("image-3.png"),
    caption: "增加运行时间"
  )<fig:more_time>
])


#line(length:100%)
#question([
  功能仿真窗口默认只打开被仿真顶层模块定义的信号，如果要查看子模块内部信号的波形要怎么操作？可以文字或截图简要说明。
])
#answer([
  具体画面如@fig:add_signal ，调出左侧边栏的`Scope`和`Object`选项卡，然后可以点击相应的模块，右栏`object`就会变为相应模块的信号，这时候右击想要的信号，点击`Add to Wave Window`即可添加。
  
  这时候默认新信号是没有记录的，需要点击`Relaunch`重新仿真，获取新增信号波形。
  #figure(
    image("image-2.png"),
    caption:"增加子模块信号" 
  )<fig:add_signal>
])