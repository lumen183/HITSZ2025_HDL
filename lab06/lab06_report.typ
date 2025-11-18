#import "../lib_lab06.typ": *

#show: set_my_page()





#align(center)[
  #image("assets/2025-11-11-16-08-32.png", width: 70%)
  #v(1em)
]

#v(2em)


#align(center)[
  #text(36pt)[#strong("实验报告")]
]
#v(50pt)
#align(center)[
    #grid(

      columns: (100pt, 200pt),
      rows: (35pt),
      info_key("开课学期"),
      info_value("2025秋季"),
      info_key("课程名称"),
      info_value("数字逻辑设计（实验）"),
      info_key("实验性质"),
      info_value("综合设计型"),
      // --- 修改开始 ---
      // 使用一个横跨两列的单元格，并在内部创建一个四列的 grid
      grid.cell(colspan: 2)[
        #grid(
          columns: (100pt, 60pt, 60pt, 80pt),
          info_key("实验学时"),
          info_value(6),
          info_key("地点"),
          info_value("T5507"),
        )
      ],
      // --- 修改结束 ---
      info_key("学生班级"), info_value("计算机与电子通信"),
      info_key("学生学号"), info_value("2024111111"),
      info_key("学生姓名"), info_value("ANONYMOUS"),
      info_key("评阅教师"), info_value(""),
      info_key("报告成绩"), info_value("")
)
]
// 底部信息
#v(40pt)
#align(center)[
  #text(16pt)[实验与创新实践教育中心制]

  #text(16pt)[2025 年 10 月]
]




#stack(
my_chapter("概述基本功能", [

== 实验六功能\
 以9600的波特率，实现如下的收发功能：
 - 接收: 1. 只测试ASCII字符0-F，之外的可以任意显示或者不显示。\
  #h(3.5em)2. 接收到数据后，显示接收到的字符，使用STR模式显示。\
  #h(3.5em)3. 显示最近接收的6个字符，不足6个高位对应数码管完全关闭。\
  #h(3.5em)4. 数码管剩余2位显示接收到的字符个数，超过2位数显示后2位。\
 - 发送: 1. 按S3，发送个人学号2024111111。 \
  #h(3.5em)2.  按键需要消抖，按一次发送一次。

- 复位时数码管全灭（包括两个显示字符个数的），等待接收数据。

== 附加题功能

以9600的波特率，实现如下的收发功能：

- 以";"为字符串终止符，若字符串中匹配到start回复“1”，匹配到stop回复“2”，匹配到hitsz回复“3”，其他情况回复0，支持连续测试。
- 同时包含多个可匹配字符时，只回复第一个，如输入为`startstop`，则只回复`1`，忽略后续匹配到的值。


]),
my_chapter("系统设计", [
== 模块分析图\

实验六，附加题的模块设计如@fig:lab6_fenxi 和 @fig:extra_fenxi 所示。\

#figure(
 image("assets/2025-11-17-10-05-08.png"),
  caption: "top模块分析图"
) <fig:lab6_fenxi>
#figure(
  image("assets/2025-11-17-10-03-57.png"),
  caption: "附加题top模块分析图"
)<fig:extra_fenxi>
*注：* `uart_recv`,`led_unit_ctrl`, `uart_send`, 模块内部使用了`counter`模块，限于图片篇幅，图中未展示。\
#h(2em)`my_string`为内部定义的长度为10，字符宽度为8的数组。\
#h(2em)模块中未封装为子模块的部分，使用颜色不同的"中间逻辑"块表示。


]),



my_chapter("模块设计与实现",[



== 顶层模块RTL分析图

实验六与附加题的RTL分析图分别如@fig:lab6_rtl 和 @fig:extra_rtl 所示。\
#figure(
  image("assets/2025-11-17-09-53-29.png"),
  caption: "实验六顶层模块RTL分析图"
) <fig:lab6_rtl>
#figure(
  image("assets/2025-11-17-08-49-47.png"),
  caption: "附加题顶层模块RTL"
) <fig:extra_rtl>


== 实验六设计与实现


*设计思路* \
#h(2em) 本实验需要实现两个功能，因此可以把`top`拆分为两个模块，一者驱动发送功能，一者驱动接收功能。分别为`send_driver`和`recv_driver`模块。 \
#h(2em)在`send_driver`模块中，主要负责按键检测与消抖、发送数据的选择与发送控制。 因此还需要`uart_send`模块和`debounce_button`模块来分别实现串口发送和按键消抖功能。 \
#h(2em)在`send_driver`模块中，主要负责串口数据接收与显示控制。因此还需要`uart_recv`模块和`led_ctrl_unit`模块来分别实现串口接收和数码管显示控制功能。 \
#h(2em)此外还需要一个基础计数器模块`counter`。



=== `recv_driver`模块

*模块功能与关键逻辑:*\
#h(2em)本模块负责数据接收与显示控制。故内部有`uart_recv`模块接收数据和`led_ctrl_unit`实现数码管显示控制。此外还需形成`display_chars`供给`led_ctrl_unit`显示。 \
实现思路：\
1. 将接收到的数据存入个长6个字符的`recent_chars`中，作为显示数据源。
2. 根据`data_valid`信号数获取字符总数`recv_nums。`
3. 根据终结符`;(0x59)`实现字符的清零。


*代码实现*
```verilog
always @(posedge clk or posedge rst) begin
    if (rst) begin
        recv_nums <= 0;
    end else if (data_valid) begin
        if (data_recv == 8'd59) begin
            recv_nums <= 0;  // 收到;时清空显示
        end else begin
            recv_nums <= recv_nums + 1;
        end
    end
    else if (recv_nums == 100) begin
        recv_nums <= 0;
    end
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        recent_chars <= 48'd0;
    end else if (data_valid) begin
        if (data_recv == 8'd59) begin // 收到;时清空显示
            recent_chars <= 48'd0;
        end else begin
            recent_chars <= {recent_chars[39:0], data_recv}; // 左移并追加最新字符
        end
    end
end
```




=== `uart_recv`模块

*模块功能与关键逻辑:*\
#h(2em)功能：接收UART数据并将其存入`data_recv`寄存器。\
#h(2em)实现逻辑：使用`active`激活计时器，获取`frame_mid`信号，通过`frame_mid`判断状态转移逻辑。通过`valid`指定`data`输出是否有效\
*代码实现:*\
#h(2em)@fig:recv_fsm 给出`uart_recv`模块的状态机逻辑，下面给出状态机输出部分的代码。
#figure(
  image("assets/2025-11-16-20-45-48.png"),
  caption:"uart_recv状态机" 
)<fig:recv_fsm>

```verilog
always @(posedge clk or posedge rst)begin
    if (rst) begin
        data_stage <= 3'b000;
        data_reg <= 8'd0;
        active <= 1'b0;
        data <= 8'd0;
        valid <= 1'b0;
    end else begin // 先定义转移时输出，后定义状态输出
        if (valid) valid <= 1'b0;
        if (next_state == START &&current_state == IDLE) begin
            active <= 1'b1; // 开始计时
        end
        else if (next_state==IDLE &&current_state==STOP) begin 
            active <= 1'b0; // 停止计时
            valid <= 1'b1;
        end

        case (current_state)
            IDLE: begin
                data_stage <= 3'b000;
                data_reg <= 8'd0;
            end
            START: begin
                data_stage <= 3'b000;
                data_reg <= 8'd0;
            end
            DATA: begin
                if (frame_mid) begin
                    data_reg[data_stage]<= din;
                    data_stage <=data_stage + 1;
                end
            end
            STOP: begin
                if (frame_mid) begin
                    data <= data_reg;
                end
            end
            default: begin //同IDLE
                data_stage <= 3'b000;
                data_reg <= 8'd0;
            end
        endcase
    end
end
```
=== `led_ctrl_unit`模块

*模块功能与关键逻辑:*\
#h(2em)功能：实现数码管的轮询显示，根据接收到的数据显示。\
#h(2em)实现逻辑：通过计数器的计数来更新`idx`，实现数码管的显示。\
```verilog
// idx_plus 由计时模块驱动，表示数据，数码管的序数需要变化
always @(posedge clk or posedge rst) begin
    if (rst) begin
        now_idx <= 4'b0000;
        led_en  <= 8'h00;       // 复位时全灭
        cur_data <= 8'h00;
    end else begin
        if (idx_plus) begin
            if (now_idx == MAX_IDX) now_idx <= 4'b0000;
            else now_idx <= now_idx + 1'b1;
        end
        led_en <= ~(8'b1000_0000 >> now_idx);
        cur_data <= display[(7 - now_idx) * 8 +: 8];
    end
end
```
=== `send_driver`模块
*模块功能与关键逻辑:*\
#h(2em)功能：整合消抖和串口发送功能，实现按键发送功能。\
#h(2em)实现逻辑：通过状态机实现接收`button`信号，发送`my_String`内容，停顿`delay_cnt`个时钟周期，发送下一个字符。\

#h(2em)@fig:send_driver_fsm 给出`send_driver`模块的状态机逻辑，下面给出状态机输出的代码。
#figure(
  image("assets/2025-11-17-11-46-19.png"),
  caption: "send_driver状态机实现"
)<fig:send_driver_fsm>
*代码实现:*\
下面给出`send_driver`状态机输出部分的代码。\
```verilog
always @(posedge clk or negedge rst)begin
    if(rst) begin
        idx <= 4'd0;
        time_cnt <= 32'd0;
        uart_valid <= 1'b0;
        outnum <= 8'd0;
        delay_cnt <= 4'd0;
    end else begin
        case(current_state)
            S_IDLE: begin
                time_cnt <= 32'd0;
                uart_valid <= 1'b0;
                outnum <= 8'd0;
                delay_cnt <= 4'd0;
                if (button_valid)begin // 状态转移时的输出 
                    uart_valid <= 1'b1;
                    outnum <= my_strin[0];
                    idx <= 4'd0;
                end else begin
                    idx <= 4'd0;
                end
            end
            S_SEND: begin
                uart_valid <= 1'b0;
                if(time_cnt <FRAME_CYCLES - 1) begin
                    time_cnt <= time_cnt+ 1'b1;
                end else begin
                    time_cnt <= 32'd0;
                end
            end
            S_DELAY: begin
                if (delay_cnt < 10) begin
                    delay_cnt <=delay_cnt + 1;
                end else begin
                    delay_cnt <= 0; 
                    if (idx < STR_LEN -1) begin // 状态转移时的输出 
                        idx <= idx + 1;
                        uart_valid <=1'b1;
                        outnum <=my_string[idx +1];
                    end
                end
            end
            default: begin
                idx <= 4'd0;
                time_cnt <= 32'd0;
                uart_valid <= 1'b0;
                outnum <= 8'd0;
                delay_cnt <= 4'd0;
            end
        endcase
    end
end
```
=== `uart_send`模块
*模块功能与关键逻辑:*\
#h(2em)功能：实现UART发送功能。\
#h(2em)具体逻辑同实验五相同，下面给出状态机输出部分的代码。\
*代码实现:*\

```verilog
always @(posedge clk or posedge rst) begin
    if (rst) begin
        dout <= 1'b1;
        active <= 1'b0;
        data_stage <= 3'd0;
        data_reg <= 8'd0;
    end else begin // 先特判一些边界情况
        if (next_state == START && current_state == IDLE) begin 
            active <= 1'b1;
            data_reg <= data;
        end else if (next_state == IDLE && current_state == STOP) begin 
            active <= 1'b0;
        end
        if (current_state == DATA && frame_end) begin
            if (data_stage < 3'd7) begin
                data_stage <= data_stage + 1'b1;
            end else begin
                data_stage <= 3'd0;
            end
        end

        case (current_state)
            IDLE: begin
                dout <= 1'b1;
            end
            START: begin
                dout <= 1'b0;
            end
            DATA: begin
                dout <= data_reg[data_stage];
            end
            STOP: begin
                dout <= 1'b1;
            end
            default: begin
                dout <= 1'b1;
            end
        endcase
    end
end
```
=== `debounce_button`模块
*模块功能与关键逻辑:*\
#h(2em)功能：实现按键消抖功能。\
#h(2em)实现逻辑：计数按键处于高电平状态，若持续时间超过`DEBOUNCE_TIME`，则认为是有效按键。\

*代码实现:*\

```verilog
reg [31:0] time_cnt;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        time_cnt <= 32'd0;
    end else begin 
        if (pos_edge_flag) begin
            if (time_cnt >= THROTTLE_RATE) begin  
                time_cnt <= 32'd0;
            end else begin
                time_cnt <= time_cnt + 1;
            end
        end else begin
            time_cnt <= 32'd0;
        end
    end
end
```
=== `counter`模块

*模块功能与关键逻辑*\
#h(2em)功能：实现能够在多种情况下复用的计数器。如是否需要根据信号`en`启动，是否需要在半周期输出。\
#h(2em)实现逻辑：通过参数化设计，能够适应不同的计数需求。如计数范围`DIV`，是否需要`en`信号等。\
*代码实现:*\
```verilog
always @(posedge clk or posedge rst) begin
    if (rst) begin
        outer <= 1'b0;  // 复位时输出0
        half_done <= 1'b0;
    end else begin
        if (en) begin
            outer <= (cnt_single == DIV) ? 1'b1 : 1'b0;
            half_done <= (cnt_single == DIV/2) ? 1'b1 : 1'b0;
        end else begin
            outer <= 1'b0;
            half_done <= 1'b0;
        end
    end
end
```

== 附加题设计与实现

*设计思路* \
#h(2em)在`top`中我分做了`recv_driver`、`send_driver`子模块，分别负责串口数据接收，显示驱动、串口数据发送。*其中`uart_send`和`uart_recv`的逻辑与前者相同，这里不重复解释。*下面分别介绍`send_driver`的实现思路。

=== `send_driver`模块
#h(2em)功能：获取需要输出的数字`out_data`和`valid`信号，并将其发送至串口。\
#h(2em)实现逻辑：通过循环移位获取最近五位数据，匹配`start`、`stop`、`hitsz`三种字符，并将匹配的字符转换为对应的数字，作为输出数据。\
*代码实现*\
#h(2em)下面给出`send_driver`模块中匹配子字符串的代码。\
```verilog
always @(posedge clk or posedge rst) begin
    if (rst) begin
        data_buffer <= 40'd0;
        recv_done <= 0;
    end else if (recv_done) begin 
            recv_done <= 0;
            data_buffer <= 0;
    end else if (valid) begin
        if (data_recv == 8'd59) begin
            recv_done <= 1;
        end else begin
            data_buffer <= {data_buffer[31:0], data_recv};
            recv_done <= 0;
        end
    end else begin
        recv_done <= 0;
    end
end

always @(posedge clk or posedge rst) begin
    if (rst || send_valid) begin
        out_num <= 2'd0;
    end else begin
        if (out_num == 2'd0) begin
        casez (data_buffer)
            40'h7374617274: out_num <= 2'd1; // start（5字符完全匹配）
            40'h73746F70zz: out_num <= 2'd2; // stop（前4字符匹配，第5任意）
            40'hzz73746F70: out_num <= 2'd2; // stop
            40'h686974737A: out_num <= 2'd3; // hitsz（5字符完全匹配）
            default: out_num <= 2'd0;
        endcase
        end
    end
end
always @(posedge clk or posedge rst) begin
    if (rst) begin
        out_data <= 8'd48; 
    end else if (recv_done) begin 
        case (out_num)
            2'd1: out_data <= 8'd49; 
            2'd2: out_data <= 8'd50;
            2'd3: out_data <= 8'd51;
            default: out_data <= 8'd48;
        endcase
    end
end
```


]
)
,

my_chapter("仿真调试", [

== `uart_recv`模块仿真调试

#figure(
  image("assets/2025-11-13-16-40-40.png"),
  caption: "uart_recv模块仿真波形图"
) <fig:recv_whole>

#figure(
  image("assets/2025-11-13-16-42-26.png"),
  caption: "uart_recv单帧分析"
) <fig:recv_single>

=== 整体功能分析

#h(2em) 如@fig:recv_whole `data`，寄存器输出按周期变化，符合预期。
=== 单帧分析

#h(2em) 观察@fig:recv_single，分析单帧数据接收过程。 \
#h(2em)1. `START` -> `DATA`: 接收到起始位`0`后，`active`拉高，计时器开始计数，收到`frame_mid`信号后，进入`DATA`状态。\

#h(2em)2. `DATA` -> `STOP`: 在`DATA`状态下，共经历7次`frame_mid`，每次`frame_mid`到来时，采样`din`信号，并存入寄存器中。采样完8位数据后，进入`STOP`状态。\

#h(2em)3. `STOP` -> `IDLE`: 在`STOP`状态下，`frame_mid`到来，寄存器数据即为一个完整帧数据，`valid`信号置1，输出数据`0x55`，`active`信号置0，进入`IDLE`状态。\

#h(2em)4. `IDLE` -> `START`: 等待下一个起始位`0`到来时，立即跳变为`START`

== 学号发送模块仿真调试

#figure(
  image("assets/2025-11-18-17-14-39.png"),
  caption: "学号发送功能概览"
) <fig:send_whole>


#figure(
  image("assets/2025-11-18-11-41-39.png"),
  caption: "学号发送功能单帧分析"
) <fig:send_single>
*注：上方的`current_state`为`send_driver`的状态，下方的为`uart_send`的状态*
=== 整体功能分析
#h(2em)
如@fig:send_whole，由图可知发送的数据为`2024111111`，符合预期。\
#h(2em)此外`button`存在抖动，而`button_valid`仅有效一次，说明*消抖功能正常*。
=== 单帧分析
#h(2em)以@fig:send_single 图中发送`2`的数据帧为例，分析一个数据帧的发送过程：

- `IDLE`->`START`：\
  #h(2em)首先`uart_valid`信号置为1，随后`current_state`从0(`IDLE`)跳转到1(`START`)，开始发送数据帧。同时`active`信号也为1，计数器开始计数。
- `START`->`DATA`：\
  #h(2em) `START`状态下，经过一次`frame_end`信号，`current_state`从1(`START`)变为2(`DATA`)，开始发送数据。
- `DATA`->`STOP`：\
  #h(2em) 发送过程中，`current_state`始终为2(`DATA`)。`frame_end`周期性拉起，拉起后`dout`改变，发送功能正常。拉起七次后，`current_state`变为3(`STOP`)，进入停止位。
- `STOP`->`IDLE`：\
  #h(2em)在`STOP`状态下，经过一个`frame_end`信号之后，该数据帧结束。\
  #h(2.3em)`active`置为0，`current_state`变为0(`IDLE`)。\
综上分析可知，该模块可以实现预期的串口发送功能，仿真波形符合预期。

== 附加题仿真调试\ 
#figure(
  image("assets/2025-11-17-09-44-55.png"),
  caption: "附加题仿真分析"
)<fig:extra_whole>

#h(2em)@fig:extra_whole 展示了附加题的仿真波形图，`din`中输入的仿真输入为`1hitsz1;`。\
#h(2em)1.接收到`1hitsz`(图中data变为122时刻)后，`outnum`变为3，说明成功匹配到`hitsz`字符。\
#h(2em)2.接收到`;`(data变为59)后，`recv_done`和`send_valid`信号接连拉高，`dout`输出51（图中体现为`rx_byte`变化为1->3->19->51)，符合预期输出`3`的ASCII码。

]),

my_chapter("设计过程中遇到的问题及解决方法、Lint分析",
[
== 实验六Linter分析\

#h(2em)实验六与附加题的Linter分析结果分别如@fig:lab6_linter 和 @fig:extra_linter 所示，可见无`violation`消息。\

#figure(
  image("assets/2025-11-17-10-28-36.png"),
  caption: "实验六Linter分析"
)<fig:lab6_linter>

#figure(
  image("assets/2025-11-17-10-30-40.png"),
  caption: "附加题Linter分析"
)<fig:extra_linter>
== 错误及解决

=== 问题1：字符间隔发送错误

*问题描述：*\
#h(2em)在实现`send_driver`时，发现出现了这样的错误，预期发送`2024111111`，但实际发送`22111`（如@fig:send_error ），即每次跳过一个字符发送。
#figure(
  image("assets/2025-11-13-17-10-50.png"),
  caption: "字符隔一个发送一个"
)<fig:send_error>

*问题排查*\
#h(2em)通过仿真分析，发现:\
#h(2em)1.`valid`信号正常亮起\
#h(2em)2.每个失去的字符变成了`1111111111`，且此时发送状态机为`IDLE`状态\
*问题原因*\
#h(2em)后续发现，`send_driver`的发送速度比子模块`uart_send`快，导致下一个`valid`信号拉起时，`uart_send`模块仍处于`STOP`状态，这时会直接忽略`valid`信号，导致跳过一个字符。\
*问题解决*\
#h(2em)将`send_driver`模块中，在原有基础上引入`DELAY`状态，共10420个周期，这样就可以保证`uart_send`的发送时间够长，保证间隔发送（修改后的`valid`信号见@fig:send_whole 和@fig:send_single）。相关代码如下：
```verilog
...existing code...
    S_DELAY: begin
        if (delay_cnt < 10420) begin
            delay_cnt <= delay_cnt + 1;
        end else begin
            delay_cnt <= 0;
            if (idx < STR_LEN - 1) begin
                idx <= idx + 1;
                uart_valid <= 1'b1;
                outnum <= my_string[idx + 1];
            end
        end
    end
```
=== 问题2：差一错误
*问题描述：*\

#h(2em)如@fig:recv_error 观察到的仿真打印显示“收到的数据总是上一个期望值而不是当前值。
#figure(
  image("assets/2025-11-13-17-06-18.png", width: 90%),
  caption: "差一错误"
) <fig:recv_error> 



*问题排查*\
#h(2em)原始实现中，用于更新`data_reg`的`always`块在 STOP 时把`valid <= 1'b1`，另一处`always`把`data <= data_reg`。 两个块的时序导致：\
#h(2em)`STOP`状态检测到`frame_mid`时，时序块A把`valid<=1`，但 data 的更新在下一个时钟才完成；因此仿真中`wait valid==1`时读到的是旧的`data`。

*问题解决*\
#h(2em)把`data`的采样和输出以及`valid`的生成放到同一个时序块。

```verilog
if (valid) valid <= 1'b0;
if (next_state == START && current_state ==IDLE) begin
    active <= 1'b1; // 开始计时
end
else if (next_state == IDLE &&current_state == STOP) begin 
    active <= 1'b0; // 停止计时
    valid <= 1'b1;
    data <= data_reg;
end

```
\
#h(2em)在附加题中，也出现过类似情况，原来的实现中，仅有`recv_done`信号来标志接收完成，而没有`send_valid`信号来标志发送完成，导致给`out_data`赋值时，慢于向串口软件发送数据，因此输出总是`0`。\

#h(2em)解决方法同上，增加`send_valid`信号，在同一时序块中更新`out_data`和`send_valid`信号。
```verilog
always @(posedge clk or posedge rst) begin
    if (rst) begin
        send_valid <= 1'b0;
    end else begin
        send_valid <= recv_done;
    end
end
uart_send u_uart_send(
    .clk(clk),
    .rst(rst),
    .valid(send_valid), // 单周期触发发送
    .data(out_data),
    .dout(dout)
);
```

=== 问题3：接收中断问题
*问题描述：*\
#h(2em)在实现接收功能时，曾出现这样的bug，在接收数据过程中，若有时接收功能会卡住，且此后再发送数据也不会有任何响应，必须复位。以附加题为例，会出现如下所示问题:
```
SEND>>>>>>>>>>1hitsz1;
3
SEND>>>>>>>>>>1hitsz1;
3
SEND>>>>>>>>>>1hitsz1;
SEND>>>>>>>>>>1hitsz1;
SEND>>>>>>>>>>1hitsz1;
```
*问题排查*\
#h(2em)首先测试是否为状态机问题，分别向`uart_recv`和`uart_send`模块加入超时重置功能，若停留在某一状态超过`20000000`个时钟周期，强制归为`IDLE`状态，此时再发送数据，发现可以正常发送。\
#h(2em)使用AI，在某次修改后发现可以正常运行。

*问题分析*\
#h(2em)在设计泛用性强的`counter`模块时，由于加入了`en`信号，但是*少判断了en为0的情况*,导致在某些情况下，计数器没有启动，进而导致状态机无法跳转，从而卡住。具体来说，当`uart_recv`模块处于`IDLE`状态时，`active`信号为0，导致计数器没有启动，从而无法产生`frame_mid`信号，进而无法跳转到`START`状态，从而卡住。
修改代码如下：
```verilog
always @(posedge clk or posedge rst) begin
    if (rst) begin
        outer <= 1'b0;  // 复位时输出0
        half_done <= 1'b0;
    end else begin
        if (en) begin
            outer <= (cnt_single == DIV) ? 1'b1 : 1'b0;
            half_done <= (cnt_single == DIV/2) ? 1'b1 : 1'b0;

        /* 新增分支判断 */
        end else begin
            outer <= 1'b0;
            half_done <= 1'b0;
        end
        /* 新增分支判断 */

    end
end
```

]
),
my_chapter("AI工具使用总结",[

== 问题回答

（1）实验课程中是否有用HiAgent的实验助手？有哪些体会和建议？
#answer([
  无，因为我认为现在的基础模型已经足够强大，同时支持大量的上下文理解和代码生成能力，使用专门的实验助手意义不大。
])

（2）其他还用了哪些AI工具？
#answer([
  使用的聊天助手有*豆包*, *Gemini2.5*，使用的AIagent工具主要是`github copilot`
])

（3）所有AI工具使用的频率怎么样？比如每天对话20次以上、每天偶尔用等。

#answer([
  每天的对话频率基本在20次以上。AI工具对我来说就像是增强版搜索引擎，只要需要搜索代码相关的问题，都会优先使用AI工具进行搜索和解决。
])

（4）是如何使用的？比如以下的情况，也可另行说明。

#answer([
  主要情况有：\
  1.构思整体框架后，给定输入输出，大致逻辑，让AI跑一个demo。\
  2.用AI帮助debug，找到错误原因与修改
])
== 总结
  
#answer([

  1. AI 的能力基本取决于使用者的能力，如果你有了正确的代码框架，*能够讲明白每一步的逻辑*，AI是一个帮你把想法变成现实的助手。\ 2. AI在`debug`方面确实强于人类，在bug一头雾水的时候，喂给AI可能真就可以解决（*仅限于bug存在于代码逻辑错误的情况下*）\ 3. AI时代更重要的是设计架构，避免错误能力，而不是单纯地写代码。
])
]),

my_chapter("课程设计总结", [

== 收获与总结

=== 关于时序的理解 

在消抖，寄存器级联时，经寄存器缓存（同步时钟），会比输入信号延后 1/2 个时钟周期，流水灯移位依赖寄存器级联，若移位信号与寄存器输出不同步，会出现灯效延后卡顿，这让我明确时序设计需优先匹配模块间的信号延迟。
=== 关于调试的理解

对于程序员来说，最烦的就是写测试和调试代码，尤其是在复杂的系统中。但是调试能力是一个程序员必备的技能。通过本次实验，我深刻体会到调试的重要性。调试不仅仅是找出代码中的错误，更重要的是理解代码的运行机制和逻辑，才能更好的解决问题。

=== 关于代码规范的理解

规范代码能降低复杂度，更重要的是，当代码出现问题时，可以快速定位错误，提高效率。三段式状态机拆分 “下一状态 - 寄存 - 输出”，改 UART 波特率仅需调计数参数；“数码管 / 按键消抖” 拆成独立模块，整合时不用改内部，让逻辑更加清晰，易于理解，易于维护。

== 课程建议

=== 关于指导书

1. 接口是最好的代码说明，可以把每部分（如`uart_send`, `uart_recv`）的接口先贴出来，然后开始解释原理，解释实现思路。

2. 希望指导书可以多给一些关于调试，代码排错方面的内容，或者介绍一些好用的调试工具，`debug`真的太折磨了。 

=== 关于AI时代下的实验课要如何开展

1. 实验课的重点应该放在*理解原理*和*设计思路*上，语法，代码实现可以适当放宽要求。毕竟AI已经可以很大程度上帮我们完成代码实现了。

2. 但是*代码规范*的教育与训练仍然需要加强的，甚至可以在完成一个简单的实验后，专门拿一个案例来分析代码规范。

])

)