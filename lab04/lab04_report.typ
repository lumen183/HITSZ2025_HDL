#import "../lib.typ": *


#let xuehao = "2024111111"
#let name = "ANONIMOUS"
#let experiment = "实验4：数码管控制器"
#let class = "计算机与电子通信"
#show: set_my_page(xuehao: xuehao,experiment: experiment)
#import "@preview/numbly:0.1.0": numbly

#info(
  name: name,
  id: xuehao,
  class: class,
  experiment: experiment
)



= 数码管控制器设计实现
==  实验模块


```bash
./lab04/src/
├── A10.v
├── A32.v
├── A54.v
├── A76.v
├── counter.v
├── led_ctrl_unit.v
└── top.v
```
其中`counter`为计数器，负责计数$2m s$并传递$"cnt_done"$信号给`led_ctrl_unit`模块，`led_ctrl_unit`模块为数码管控制器，负责数码管的轮询显示和按键消抖计数功能，`top`模块为顶层模块，连接各子模块。

A10.v, A32.v, A54.v, A76.v为数码管驱动模块，负责驱动数码管的8部分。

==  消抖的实现
消抖部分代码如下，其中
- 变量`time_diff`表示两次上升沿的时间间隔，当`time_diff`达到设定的`THROTTLE_RATE`时，认为按键按下有效，进行计数。 
- `pos_edge_flag`用于标记当前是否处于按键按下状态，防止重复计数。


该实现采用计时方法，如果两次上升沿的时间间隔大于`THROTTLE_RATE`，则认为按键按下有效，进行计数。

```verilog
reg [24:0] time_diff;
reg pos_edge_flag;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        time_diff <= 25'd0;
        pos_edge_flag <= 1'b0;
        inner_digits <= 7'd0; 
    end else begin 
        if (button_posedge && !pos_edge_flag) begin 
            pos_edge_flag <= 1'b1;
            time_diff <= 25'd0;
        end
        else if (pos_edge_flag) begin 
            if (~button_reg1)  begin 
                pos_edge_flag <= 1'b0;
                time_diff <= 25'd0;
            end else begin
                if (time_diff >= THROTTLE_RATE) begin  
                    inner_digits <= inner_digits + 1'b1;
                    pos_edge_flag <= 1'b0;
                    time_diff <= 25'd0;
                end else begin 
                    time_diff <= time_diff + 1;
                end
            end
        end
    end
end
```

==  Linter报告截图

截图如@fig:linter 所示，可以发现仅有一条`valid_button`未读取的消息，含义检测到信号valid_button存在未被读取的位，第一个未被读取的位是‘0’（规则 ID 为 ASSIGN-6）。

原来我打算使用`valid_button`变量来标记按键是否有效，但后来发现可以在`time_diff`满足条件时直接进行计数，因此该变量没有被读取的情况。
\
\
\
#align(center,[*现已修改，删除了`valid_button`这一变量。*])

#figure(
    image("assets/2025-10-30-10-40-38.png"),
    caption: "Linter报告截图"
) <fig:linter>
= 数码管控制器仿真分析
==  仿真波形截图
\
*注*：

- 仿真时，将所有的时间间隔（计数，消抖，轮询）都变为原来的*$1/1000$*，以便于观察。
- 信号图中的digits从上往下对应A76, A54, A32, A10的输入，A76稳定为学号，A54为计数（未消抖）， A32为消抖，A10为计时增加。
#figure(
    image("assets/2025-10-30-11-03-04.png"),
    caption: "轮询分析"
) <fig:poll>



#figure(
    image("assets/2025-10-30-11-14-33.png"),
    caption: "按键消抖分析"
)  <fig:debounce>

#figure(
    image("assets/2025-10-30-11-10-10.png"),
    caption: "按键计数"
)<fig:count>


==  波形分析
=== 轮询分析

 如@fig:poll 所示，由于`led_en`信号为低电平有效，这里我们展开每个`led_en`信号表示，可以看到低电平位置在逐一改变并且循环，故实现了数码管轮询。观察下方的`led_cx`信号，可知`led_cx`信号与`led_en`信号同步变化，故实现了轮询功能。

进一步分析可知，第一周期中不同时段（从*复位为0*开始）的使能数码管和对应输出为：



#figure(
    table(
        rows:3,
        columns:(1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
        [时刻],[时刻1], [时刻2], [时刻3], [时刻4], [时刻5], [时刻6], [时刻7], [时刻8],
        [使能管],[7],[6],[5],[4],[3],[2],[1],[0],
        [输出],[2],[5],[0],[0$->$ 1],[0],[0],[0],[4]  
    ),
    caption: "第一周期数码管使能与输出"
)

- 前两个数(A7,A6)为学号末尾25，符合预期。
- 在1000ns时，`cnt`被按下（时间短），故A54数码管输出变为1, 故A32数码管输出0未变化。
- A1,A0输出`04`（第四次增加），符合预期。


=== 消抖分析 
如@fig:debounce 所示，图中显示有三次cnt输入，其中前两次较短，持续时间计数如`time_diff`所示，第三次较长。

由波形图可知，A54在每次检测到`cnt`信号后就执行+1操作。

而A32在前两次`cnt`信号后未变化，第三次`cnt`信号中，等待`time_diff`达到`THROTTLE_RATE`后，将`time_diff`置0，执行+1操作。

=== 按键计数分析

如@fig:count 中的`cnt`,`time_diff`, 以及第2，3个`digits`所示。
5次`cnt`信号中，前2次由于持续时间较短，未能使`time_diff`达到`THROTTLE_RATE`，故A32未变化。只有第3,5次引起了足够的`time_diff`，使A32执行+1操作。
而A54则在每次`cnt`信号后均执行+1操作。

= 课后作业
==  对比“课后作业”中所给电路阻塞和非阻塞赋值的区别
=== RTL图

#figure(
    image("assets/2025-10-30-11-32-09.png",height: 30%),
    caption: "block实现的RTL图"
)



#figure(
    image("assets/2025-10-30-11-25-38.png"),
    caption: "nonblock实现的RTL图"
) <fig:trl_nonblock>

由上图可知，nonblock实现的RTL图中，@fig:trl_nonblock 左下角多了一个RTL_ADD（加法器）模块，寄存器的D端连接到加法器的输出。

原因为：
- block 赋值（=）：属于顺序执行的 “立即更新” 逻辑。最终等效结果为cnt = 6。这种逻辑在硬件上可直接综合为寄存器直接接收常量 “6”，因此无需加法器。
- nonblock 赋值（<=）：属于并行执行的 “延迟更新” 逻辑。是并行计算右侧表达式后再更新，实际执行的是cnt <= cnt + 1。这种逻辑需要硬件加法器来实现 “cnt + 1” 的运算，因此 RTL 图中会出现RTL_ADD模块。
=== Synthesis图


#figure(
    image("assets/2025-10-30-13-05-08.png"),
    caption: "block实现的Synthesis图"
)


#figure(
    image("assets/2025-10-30-11-26-03.png"),
    caption: "nonblock实现的Synthesis图"
)

主要区别为:
1. block实现的电路中，寄存器D端连接固定逻辑
2. block实现的电路中，仅有一个FDCE寄存器，而nonblock实现的电路中，有多个FDCE寄存器和查找表。

原因是nonblock实现的电路中，需要考虑到时序，因此需要多个寄存器来存储中间结果，以便于后续的计算。这种逻辑需要组合逻辑（LUT 实现加法）和寄存器反馈（将当前输出送回下一周期的输入）。因此综合后会出现多个 LUT 和寄存器的复杂结构，以实现 “计数器递增” 的功能。

=== 仿真波形截图

#figure(
    image("assets/2025-10-30-11-30-45.png"),
    caption: "block实现的仿真波形"
)



#figure(
    image("image.png"),
    caption: "nonblock实现的仿真波形"
)


分析见下部分内容。

== 回答以下问题：
#question([
    对于ex1_block和ex1_nonblock两种实现， 一个时钟后cnt是多少，是1还是6还是5？2个时钟后的cnt是多少？
])

#answer(
    [   这里默认从rst置0后开始计时，则有：
        #table(
            rows:3,
            columns: (1fr, 2fr, 2fr),
            [实现], [1个时钟后cnt], [2个时钟后cnt],
            [ex1_block], [6], [6],
            [ex1_nonblock], [1], [2]
        )
        分析如下：
        - 对于block实现，每次计算完成后立即计算，所有每次进行`cnt = 5`后，`cnt`立即变为5，紧接着进行`cnt = cnt + 1`，故最终结果为6。
        - 对于nonblock实现，由于每次全部计算完成后再赋值，后面的`cnt+1`会覆盖掉5，所以最终结果为上一秒的结果加1，溢出后归零，再次循环。
    ]

)