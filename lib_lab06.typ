#import "@preview/numbly:0.1.0": numbly

#let set_my_page() =  (content) => {
  set page(
    margin: (top: 2.54cm, bottom: 2.54cm, left: 3.17cm, right: 3.17cm),
    // 设置页眉
    header: align(center,  rect(
      width: 98%,
      stroke: (
        bottom: 0.3pt + black
      ),
      align(right, text(
        size: 10pt)[
        《数字逻辑设计》实验报告
        ]
    ))),
    // 设置页脚，显示页码
    footer: context align(center, counter(page).display())
    )


  show raw: (it) => {
    let newline = it.text.contains("\n")
    if newline {
        it
    } else {
      box(fill:rgb(140,140,140,80),
        outset:(x:0.5pt, y:2pt),
        it
    )
    }
  }
  show raw.where(block:true): it => {
    set text(size:8pt)
    align(center,block(
      breakable: true,
      width: 95%,
      it
      )
    )
  }

  set text(lang: "zh", region: "cn", size: 12pt)
  set text(font: ("Calibri", "FangSong_GB2312"))
  show emph: set text(font: ("Calibri", "FZKai-Z03S"))
  show strong: set text(font: ("Calibri", "FZHei-B01S"))
  show text.where(weight: "bold"): set text(font: ("Times New Roman",   "FZHei-B01S"))

 show list: li => {
    for (i, it) in li.children.enumerate() {
      let nesting = state("list-nesting", 0)
      let indent = context h((nesting.get() + 1) * li.indent)
      let marker = context {
        let n = nesting.get()
        if type(li.marker) == array {
          li.marker.at(calc.rem-euclid(n, li.marker.len()))
        } else if type(li.marker) == it {
          li.marker
        } else {
          li.marker(n)
        }
      }
      let body = {
        nesting.update(x => x + 1)
        it.body + parbreak()
        nesting.update(x => x - 1)
      }
      let it = {
        marker
        h(li.body-indent)
        body
      }
      context pad(left: int(nesting.get() != 0) * li.indent, it)
    }
  }

  show enum: en => {
    let start = if en.start == auto {
      if en.children.first().has("number") {
        if en.reversed { en.children.first().number } else { 1 }
      } else {
        if en.reversed { en.children.len() } else { 1 }
      }
    } else {
      en.start
    }
    let number = start
    for (i, it) in en.children.enumerate() {
      number = if it.has("number") { it.number } else { number }
      if en.reversed { number = start - i }
      let parents = state("enum-parents", ())
      let indent = context h((parents.get().len() + 1) * en.indent)
      let num = if en.full {
        context numbering(en.numbering, ..parents.get(), number)
      } else {
        numbering(en.numbering, number)
      }
      let max-num = if en.full {
        context numbering(en.numbering, ..parents.get(), en.children.len())
      } else {
        numbering(en.numbering, en.children.len())
      }
      num = context box(
        width: measure(max-num).width,
        align(right, text(overhang: false, num)),
      )
      let body = {
        parents.update(arr => arr + (number,))
        it.body + parbreak()
        parents.update(arr => arr.slice(0, -1))
      }
      if not en.reversed { number += 1 }
      let it = {
        num
        h(en.body-indent)
        body
      }
      context pad(left: int(parents.get().len() != 0) * en.indent, it)
    }
  }

  show heading.where(level: 1): it => {
    align(center, text(size:14pt)[#it.body])
  }

  set heading(numbering: numbly(
    "{1:一}、",
    "{1}.{2}",
    "({3:1})",
  ))

  show heading.where(level: 2): it => {
    let heading_number = counter(heading.where(level: 2)).display("一")
    let num_chars = heading_number.len()
    heading_number.slice(num_chars - 3) + "、" + it.body
  }
  import "@preview/codly:1.3.0": *
  import "@preview/codly-languages:0.1.1": *
  show: codly-init.with()

  show figure: it => {
    
    stack(box(
      stroke:0.5pt,
      it.body
    ),
    v(0.3em),
    it.caption
    )
  }

  content
}

#let info_value(body) = {
  rect(
    width: 100%,
    stroke: (
      bottom: black
    ),
    text(
      size: 18pt,
      font: ("Calibri","Simsun")
    )[
      #body
    ]
  )
}

#let info_key(body) = {
  rect(width: 100%,
    stroke: none,
    text(
    size: 18pt,
    font:("Calibri","Simsun"),
    body+"："
  ))
}

#let answer(content) = {
  grid(
    columns: (auto, 1fr), // 第一列自适应标签宽度，第二列占满剩余空间
    " " + [*答：*]+" ",              // 固定标签（带强调效果）
    block(
      width: 100%,
      outset: 1pt,
      content
      ),              // 用户传入的答案内容
  )
  align(center, line(length: 102%, stroke: 0.3pt))
}


#let my_chapter(title, content) = {
  // 重置二级标题计数器
  counter(heading.where(level: 2)).update(0)

  block(
    breakable: true,
    width: 100%,
    
    inset: (top: 0.4em, x: 5pt, bottom: 0.5em),

    stroke: (bottom: 0.3pt, top:0.3pt, x:0.3pt),
    [
      #align(center, 
        box(
          text(14pt)[#title],
          inset: (top: 0.15em, bottom: 0.65em, x: 0.5em),
          width: 102%,
          stroke: (bottom: 0.3pt, top:0pt)
        )
      )
      #v(0.2em) // 标题和内容之间的垂直间距
      #content
    ]
  )
}
