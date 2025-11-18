// lib.typ — 公共排版配置与宏

#import "@preview/cuti:0.2.1": show-cn-fakebold
#show: show-cn-fakebold
// 全局段落首行缩进
#set par(first-line-indent: 2em)

// 默认文本大小
#set text(size:14pt)

// 定义章节计数器（一级标题），初始值为0
#let chap = counter("chap")

// 定义小节计数器（二级标题）
#let sec = counter("sec")

// 配置一级标题：中文数字+“、”
#set heading(
  level: 1,
  numbering: (i) => {
    chap.step() // 每次一级标题，计数器+1
    num2cn(chap.get()) + "、" // 转换为中文数字（如1→“一”）并加“、”
  },
)

// 配置二级标题：“章节号.小节号”
#set heading(
  level: 2,
  numbering: (i) => {
    let chapterNum = chap.get()
    let sectionNum = sec.step()
    `#chapterNum.#sectionNum` // 格式为“章节号.小节号”
  },
)



// page / background / header / footer 设置的默认封装
#set page(
  margin: (x:1cm,y:1.5cm),
  background: repeat(
    rotate(60deg, text("2024311525", size:135pt, fill: rgb(0,0,0,30)))
  )
)

// 字体设置（可由主文档覆盖）
#set text(font: (
    (name: "Consolas", covers: "latin-in-cjk"),
    "Microsoft YaHei"
), lang: "zh")

// 通用缩进与尺寸
#let indent = h(2em)
#set text(size:14pt)

// 信息框（info）和答题框（answer）以及题目(question)的通用实现
#let info(
  name: "张三",
  id: "2023001",
  class: "计算机科学1班",
  experiment: "实验一"
) = {
  rect(
    fill: rgb(200,200,200,100),
    stroke: silver,
    radius: 8pt,
    inset: 14pt,
    stack(
      align(center, text(20pt, weight: "bold", experiment)),
      v(6pt),
      line(length: 100%, stroke: silver),
      v(4pt),
      text(weight: "bold", "姓名：", size: 15pt) + text(name, size: 15pt),
      v(6pt),
      text(weight: "bold", "学号：", size: 15pt) + text(id, size: 15pt),
      v(6pt),
      text(weight: "bold", "班级：", size: 15pt) + text(class, size: 15pt)
    )
  )
}

#let answer(content) = {
  rect(
    width: 100%,
    stroke: black,
    inset: 10pt,
    radius: 4pt,
    stack(
      grid(columns: (auto, 1fr), text(weight: "bold", "答："), content)
    )
  )
}

#let question-counter = counter("question")

#let question(content, title: none, numbering: true) = {
  let heading = if title != none {
    title
  } else if numbering {
    question-counter.step()
    context "问题" + question-counter.display()
  } else { "问题" }
  rect(width: 100%, radius: 6pt, inset: 12pt, stack(
    text(14pt, weight: "bold", heading + "："),
    v(6pt),
    indent + content
  ))
}

// show raw helper with line numbers
#show raw.where(block: true): it => {
  set par(justify: false);
  grid(
    columns: (100%, 100%),
    column-gutter: -100%,
    block(width: 100%, inset: 1em, for (i,line) in it.text.split("\n").enumerate() {
      box(width: 0pt, align(right, str(i+1) + h(2em)))
      hide(line)
      linebreak()
    }),
    block(fill: rgb(10,10,10,30), width: 100%, inset: 1em, it)
  )
}
