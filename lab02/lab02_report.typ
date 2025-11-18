#import "../lib.typ": *


#let xuehao = "2024111111"
#let name = "ANONYMOUS"
#let experiment = "实验2：寄存器"
#let class = "计算机与电子通信"
#show: set_my_page(xuehao: xuehao,experiment: experiment)
#import "@preview/numbly:0.1.0": numbly



// 定义 answer 函数
#let answer(content) = {
  rect(
    width: 100%,      // 宽度占满整行
    stroke: black,    // 边框颜色
    inset: 10pt,      // 内边距
    radius: 4pt,      // 边框圆角
    stack(
      grid(
        columns: (auto, 1fr),
        text(weight: "bold", "答："), content
      )
    )
  )
}



#let question-counter = counter("question")

// 定义 question 函数
#let question(
  content,
  title: none,
  numbering: true
) = {
  let heading = if title != none {
    title
  } else if numbering {
    question-counter.step()
    context"问题" + question-counter.display()
  } else {
    "问题"
  }
  rect(
    width: 100%,
    radius: 6pt,
    inset: 12pt,
    stack(
      text(14pt, weight: "bold", heading + "："),
      v(6pt),
      indent + content
    )
  )
}

#show raw.where(block: true): it => { set par(justify: false); grid(
  columns: (100%, 100%),
  column-gutter: -100%,
  block(width: 100%, inset: 1em, for (i,line) in it.text.split("\n").enumerate() {
    box(width: 0pt, align(right, str(i + 1) + h(2em)))
    hide(line)
    linebreak()
  }),
  block(fill: rgb(10, 10, 10, 30), width: 100%, inset: 1em, it),
)}


#info(
  name: name,
  id: xuehao,
  class: class,
  experiment: experiment
)


= 寄存器文件仿真分析
==  仿真波形截图


寄存器文件的仿真波形图如@fig:wave01 所示

#figure(
  image("assets/2025-10-20-09-43-21.png", width:95%),
  caption: "D触发器的仿真波形",
)<fig:wave01>

==  波形分析
=== 功能和信号说明

该模块实现8个8位寄存器的读写功能。主要输入信号有：

#table(
  stroke: none,
  align: (center, left),
  columns: (1fr, 3fr),
  table.hline(),
  [信号名], [说明],
  table.hline(),
  [clk], [时钟信号，上沿时可进行写操作],
  [clr], [异步清零信号，高电平有效],
  [en], [写使能信号，高电平有效],
  [wsel], [写寄存器选择信号，3位二进制编码],
  [rsel1], [读寄存器1选择信号，3位二进制编码],
  [d], [写数据输入，8位],
  [q], [读数据输出1，8位],
  table.hline()
)
=== 波形分析说明

测试涵盖了这些部分：\
#h(2em)1. 初始复位，验证clr信号功能\
#h(2em)2. 读写测试，验证寄存器的读写功能\
#h(2em)3. 清零测试，再次验证clr信号功能\
#h(2em)4. 异步读，验证写操作只在时钟上沿发生

波形分为这几个阶段
- 0-10ns 初始复位：clr信号置1，所有寄存器清零。

  #h(2em)可见此时输出全为0，符合预期

- 10-80ns 读写测试
  
    #h(2em)*10-30ns*中，使能en为1，分别向0,1号寄存器写入aa和bb数据，读出7号寄存器（已清零）的数据为00,0号寄存器的数据为aa，符合预期。\

    #h(2em)*30-40ns*中，使能en为0，进行读操作，读出1号寄存器的数据为aa，符合预期。同时向2号写入cc(不生效) \
    
    #h(2em)*40-60ns*中，使能en为1，向7号,2号寄存器写入dd和01数据。正确读出1号，2号寄存器数据为bb,00，注意到2号寄存器数据在55ns处从00变为01，这是因为*写操作只在时钟上沿发生*，符合预期\

    #h(2em)*60-80ns*中，测试了使能en为0,1的情况，均符合预期。


- 80-100ns 清零测试：clr信号再次置1，寄存器清零。

  #h(2em)80ns后clr置1，验证发现0,2,5号寄存器均变为00，符合预期

- 100-120ns 读写测试

  #h(2em)100ns时再次测试写数据，同样在5号寄存器发生时钟上沿跳变，符合预期。

= 电路图
==  D触发器的RTL Analysis和Synthesis schematic截图

#h(2em)D触发器的RTL分析图如@fig:dff-rtl 所示，Synthesis分析图如@fig:dff-syn 所示
#figure(
  image("assets/2025-10-20-09-51-17.png", width:90%),
  caption: "D触发器的RTL分析图",
) <fig:dff-rtl>


#figure(
  image("assets/2025-10-20-09-50-39.png", width:90%),
  caption: "D触发器的Synthesis分析图",
)<fig:dff-syn>

==  寄存器文件的RTL Analysis和Synthesis schematic截图

#h(2em)寄存器文件的RTL分析图如@fig:regfile-rtl 所示，Synthesis分析图如@fig:regfile-syn 所示
#figure(
  image("image.png", width:90%),
  caption: "寄存器文件的RTL分析图",
)<fig:regfile-rtl>


#figure(
  image("assets/2025-10-20-09-43-42.png", width:85%),
  caption: "寄存器文件的Synthesis分析图",
)<fig:regfile-syn>
= 作业

== 二者的RTL分析图

#h(2em)如@fig:block-rtl 展示了阻塞情况的RTL分析图，@fig:nonblock-rtl 展示了非阻塞情况的RTL分析图

#figure(
  image("image-1.png", width:90%),
  caption: "阻塞情况的RTL分析图",
)<fig:block-rtl>

#figure(
  image("image-2.png", width:90%),
  caption: "非阻塞情况的RTL分析图",
)<fig:nonblock-rtl>

#h(2em)可见二者一致
== 二者的Synthesis分析图

#h(2em)@fig:block-syn 展示了阻塞情况的Synthesis分析图，@fig:nonblock-syn 展示了非阻塞情况的Synthesis分析图

#figure(
  image("image-4.png", width:90%),
  caption: "阻塞情况的Synthesis分析图",
) <fig:block-syn>

#figure(
  image("image-3.png", width:90%),
  caption: "非阻塞情况的Synthesis分析图",
)<fig:nonblock-syn>

#h(2em)可见二者一致

== 二者的仿真波形截图


#figure(
  image("image-6.png", width:90%),
  caption: "阻塞情况的仿真波形截图",
)<fig:block-wave>

#figure(
  image("image-5.png", width:90%),
  caption: "非阻塞情况的仿真波形截图",
)<fig:nonblock-wave>

#h(2em)波形图也一致

== 分析

#h(2em)由上图可见，在无数据依赖的情况下，阻塞赋值和非阻塞赋值的行为是一致的，RTL分析图和Synthesis分析图均相同，仿真波形也一致。

#h(2em)这是因为C,D的取值只依赖A,B的取值，而不会相互影响，如果`D = C | B`，那么C的取值会影响D的取值，非阻塞情况下C会先更新，阻塞情况下C,D会一起更新，二者的行为就会不同。