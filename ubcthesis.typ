// UBC Okanagan Thesis Template for Typst
// Based on ubcthesis.cls and ubcostyle.sty

// Font definitions
#let ubc-serif = ("Libertinus Serif", "Linux Libertine")
#let ubc-sans = ("Libertinus Sans", "Helvetica", "Arial", "sans-serif")
#let ubc-mono = ("Inconsolata", "DejaVu Sans Mono", "Courier New", "monospace")

// Text size helpers
#let large = 12pt
#let Large = 14.4pt
#let LARGE = 17.28pt
#let huge = 20.74pt
#let Huge = 24.88pt

#let page_box = 1.75em

#let copyright = box(
  baseline: 30%, 
  align(center + horizon)[#text(size: Huge, sym.copyright)],
)

#let in-appendix = state("in-appendix", false)
#let begin-appendix() = { in-appendix.update(true) }
#let end-appendix()   = { in-appendix.update(false) }

// Title page function
#let title-page(
  title: none,
  subtitle: none,
  author: none,
  previous-degrees: (),
  degree-title: "Master of Science",
  faculty: "The College of Graduate Studies",
  program: "Computer Science",
  institution: "The University Of British Columbia",
  institution-address: "Okanagan",
  submit-date: datetime.today().display("[month repr:long] [year]"),
  copyright-year: datetime.today().year(),
) = {
  set page(
    paper: "us-letter",
    margin: (left: 1.5in, right: 1.5in, top: 1.5in, bottom: 1.5in),
    numbering: none,
    footer: none,
  )
  
  set align(center)
  set text(font: ubc-serif, size: large)
  set par(justify: false, leading: 0.5em)
  
  v(1fr)
    
  text(size: huge, weight: "bold", tracking: 0.03em, hyphenate: false, title)
    
  if subtitle != none {
    v(1em)
    Large(text(weight: "bold")[#upper(subtitle)])
  }
    
  v(-0.75em)
  "by"
  v(0.0em)
    
  author
    
  if previous-degrees.len() > 0 {
    v(0.75em)
    for degree in previous-degrees {
      degree
      linebreak()
    }
  }
    
  v(0.75em)
    
  "A THESIS SUBMITTED IN PARTIAL FULFILLMENT OF
  THE REQUIREMENTS FOR THE DEGREE OF"
    
  v(0.25em)
    
  upper(degree-title)
    
  v(0.25em)
    
  "in"
    
  v(0.25em)
    
  faculty
    
  v(0.25em)
    
  [(#program)]
    
  v(1.5em)
    
  upper(institution)
  v(-0.25em)
  [(#institution-address)]
  v(2em)
  submit-date
  v(2em)
  [#copyright #h(0.25em) #author, #copyright-year]
    
  v(1fr)
  
  pagebreak()
}

// Committee page function
#let committee-page(
  title: none,
  author: none,
  degree-title: "Master of Science",
  committee: (),
) = {
  set page(numbering: "i")
  set text(font: ubc-serif, size: large)

  line(length: 100%)
  
  par(first-line-indent: (amount: 1.5em, all: true))[
    The following individuals certify that they have read, and recommend to the College of Graduate Studies for acceptance, a thesis/dissertation entitled:
  ]
  
  underline(offset: 0.3em)[#smallcaps(title)]

  v(-0.25em)
  
  par(first-line-indent: 0em, [
    submitted by #underline(smallcaps(author)) in partial fulfilment of the requirements of the degree of #underline(degree-title)
  ])
  
  v(3em)
  
  let line-space = 2.0em
  
  for member in committee {
    par(first-line-indent: 0em)[
      #underline(member.name + ", " + member.affiliation)
      #linebreak()
      #text(weight: "bold")[#member.role]
    ]
    v(line-space)
  }
  
  pagebreak()
}

// Frontmatter
#let frontmatter(name: "", content) = {
  set page(numbering: "i", footer: context {
    set align(right)
    counter(page).display("i")
  })
  
  show heading.where(level: 1): it => text(size: Huge, it.body)

  heading(par(justify: true, first-line-indent: (amount: 1.5em, all: false), leading: 0.65em, name))

  v(1em)
  
  content
  
  pagebreak()
}

// Abstract function
#let abstract(content) = frontmatter(name: "Abstract", content)

// lay-summary function
#let lay-summary(content) = frontmatter(name: "Lay Summary", content)

// Preface function
#let preface(content) = frontmatter(name: "Preface", content)

// Table of contents function
#let table-of-contents() = {
  set page(numbering: "i", footer: context {
    set align(right)
    counter(page).display("i")
  })
  
  show heading.where(level: 1): it => text(size: Huge, it.body)

  set par(justify: true, first-line-indent: (amount: 1.5em, all: false), leading: 0.65em)
  heading(level: 1, "Table of Contents")
  
  v(3.0em)

  show link: set text(black)
  
  show outline.entry: it => {
    let indent = box(width: 1em * (it.level - 1))
    
    let leaders = box(width: 1fr, repeat([.], gap: 0.525em, justify: false))

    let title = [#it.prefix() #h(0.75em) #it.body()]

    let page = box(width: page_box, align(right, link(it.element.location(), it.page())))
    
    table(
      columns: (auto, auto, 1fr, page_box),
      align: (left, left, right, right),
      column-gutter: 0pt,
      stroke: none,
      inset: 0pt,
      indent,
      title,
      leaders,
      page
    )
  }

  show outline.entry.where(level: 1): it => {
    set text(weight: "bold")

    let indent = box(width: 1em * (it.level - 1))

    let leaders = box(width: 1fr, repeat([.], gap: 0.5em, justify: false))

    let title = it.body()

    let page = box(width: page_box, align(right, link(it.element.location(), it.page())))

    let spacing = 0.6em

    if it.prefix() != none {
      if not it.page().text.contains(regex("\D")) and not it.prefix().text.contains(regex("\D")) {
        // Chapter formatting
        title = [Chapter #it.prefix(): #it.body()]
      } else if it.prefix().text.contains(regex("[A-Z]")) {
        // Appendix formatting
        indent = box(width: 1em * it.level)
        title = text(weight: "regular")[Appendix #it.prefix(): #it.body()]
        spacing = 0em
      }
    }
    
    block(above: spacing)
    
    table(
      columns: (auto, auto, 1fr, page_box),
      align: (left, left, right, right),
      column-gutter: 0pt,
      stroke: none,
      inset: 0pt,
      indent,
      title,
      leaders,
      page
    )
  }

  outline(
    title: none,
    depth: 2,
    indent: auto,
  )
  
  pagebreak()
}

// List of
#let list-of(kind) = {
  show link: set text(black)
  
  let name = if kind == table {
    "Tables"
  } else if kind == image {
    "Figures"
  } else { panic("Only accept table or image for kind") }
  
  set page(numbering: "i", footer: context {
    set align(right)
    counter(page).display("i")
  })

  show heading.where(level: 1): it => text(size: Huge, it.body)

  set par(justify: true, first-line-indent: (amount: 1.5em, all: false), leading: 0.65em)
  heading[List of #name]

  v(3.5em)

  show outline.entry: it => {
    let indent = box(width: 1em * (it.level))
    
    let leaders = box(width: 1fr, repeat([.], gap: 0.525em, justify: false))

    let loc = it.element.location()
    let chap = counter(heading).at(loc).first()
    if in-appendix.at(loc) {
      chap = numbering("A", chap)
    }
    let num = counter(figure.where(kind: kind)).at(loc).first()
    let title = [
      #name #chap.#num #h(1em) #it.body()
    ]

    let page = box(width: page_box, align(right, link(it.element.location(), it.page())))

    let spacing =  {
      let figs = query(figure.where(kind: kind))
      let idx = figs.position(fig => fig.location() == it.element.location())

      if idx != none and idx > 0 {
        let curr = counter(heading).at(loc).first()
        curr = if in-appendix.at(loc) { 
          numbering("A", curr) 
        } else { 
          numbering("1", curr) 
        }

        let prev = counter(heading).at(figs.at(idx - 1).location()).first()
        prev = if in-appendix.at(figs.at(idx - 1).location()) {
          numbering("A", prev)
        } else {
          numbering("1", prev)
        }
          
        if curr != prev { block(above: 1em) }
      }
    }

    spacing
    
    table(
      columns: (auto, auto, 1fr, page_box),
      align: (left, left, right, right),
      column-gutter: 0pt,
      stroke: none,
      inset: 0pt,
      indent,
      title,
      leaders,
      page
    )
  }
  
  outline(
    title: none,
    target: figure.where(kind: kind)
  )

  pagebreak()
}

#let list-of-tables() = list-of(table)
#let list-of-figures() = list-of(image)

// Acknowledgements function
#let acknowledgements(content) = frontmatter(name: "Acknowledgements", content)

// Dedication function
#let dedication(content) = frontmatter(name: "Dedication", content)

#let reset() = {
  set page(numbering: "1")
  counter(page).update(1)
  counter(heading).update(0)
}

// Main document template
#let ubc-thesis(
  // Metadata
  title: "Thesis Title",
  subtitle: none,
  author: "Author Name",
  previous-degrees: (),
  degree-title: "Master of Science",
  faculty: "The College of Graduate Studies",
  program: "Computer Science",
  institution: "The University Of British Columbia",
  institution-address: "Okanagan",
  submit-date: datetime.today().display("[month repr:long] [year]"),
  copyright-year: datetime.today().year(),
  
  // Committee
  committee: (),
  
  // Front matter content
  abstract: [],
  lay-summary: none,
  preface: none,
  acknowledgements: none,
  dedication: none,
  
  // Options
  show-lof: true,
  show-lot: true,
  
  // Main content
  body,
) = {
  // Document setup
  set document(title: title, author: author)

  set page(
    paper: "us-letter",
    margin: (left: 1.75in, right: 1.75in, top: 1.5in, bottom: 1.5in),
    numbering: "i",
    footer: context [
      #set align(right)
      #counter(page).display("i")
    ]
  )
  
  // Text and paragraph settings
  set text(font: ubc-serif, size: large)
  set par(spacing: 0.65em, justify: true, first-line-indent: (amount: 1.5em, all: true), leading: 0.65em)
  set underline(offset: 0.3em)
  
  // Heading settings
  set heading(numbering: "1.1")
  
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set par(first-line-indent: 0pt)
    block(spacing: 1.5em, {
      if it.numbering != none {
        text(size: huge)[Chapter #counter(heading).display()]
        linebreak()
        v(0em)
      }
      text(size:Huge, it.body)
      v(1em)
    })

    counter(figure.where(kind: table)).update(0)
  }
  
  show heading.where(level: 2): it => {
    set text(size: Large, weight: "bold")
    block(above: 1.75em, below: 1em, {
      if it.numbering != none {
        counter(heading).display()
        h(0.5em)
      }
      it.body
    })
  }
  
  show heading.where(level: 3): it => {
    set text(size: 11pt, weight: "bold")
    set par(first-line-indent: 0pt)
    block(above: 1.2em, below: 0.8em)[
      #if it.numbering != none {
        counter(heading).display()
        h(0.5em)
      }
      #it.body
    ]
  }
  
  // Figure and table captions
  show figure.caption: set text(size: 10pt)
  show figure.caption: set align(left)
  set figure.caption(separator: ": ")
  
  // Table formatting
  show figure.where(kind: table): set figure.caption(position: top)
  
  // Equation numbering
  set math.equation(numbering: "(1)")
  
  // List formatting
  set list(marker: [--], indent: 1.5em)
  set enum(indent: 1.5em)
  
  // Link formatting
  show link: set text(fill: rgb("0000EE"))
  
  // Footnote formatting
  show footnote.entry: set text(size: 9pt)
  
  // Bibliography settings
  set bibliography(title: "Bibliography", style: "ieee")
  
  // Title page
  title-page(
    title: title,
    subtitle: subtitle,
    author: author,
    previous-degrees: previous-degrees,
    degree-title: degree-title,
    faculty: faculty,
    program: program,
    institution: institution,
    institution-address: institution-address,
    submit-date: submit-date,
    copyright-year: copyright-year,
  )
  
  // Committee page
  if committee.len() > 0 {
    committee-page(
      title: title,
      author: author,
      degree-title: degree-title,
      committee: committee,
    )
  }
  
  // Main matter
  set page(
    numbering: "1",
    footer: context [
     #set align(right)
      #counter(page).display("1")
    ]
  )
  
  // Body content
  body
}

// Appendix function
#let appendix(body) = {
  set heading(numbering: none)

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set par(first-line-indent: 0pt)
    block(spacing: 1.5em, {
      text(size:Huge, it.body)
      v(1em)
    })
  }
  
  pagebreak()

  align(center + horizon,
    heading[Appendix]
  )
  
  pagebreak()

  begin-appendix()
  
  set heading(numbering: "A.1", supplement: "Appendix")
  counter(heading).update(0)
  
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set par(first-line-indent: 0pt)
    block(spacing: 1.5em, {
      if it.numbering != none {
        text(size: huge)[Appendix #counter(heading).display()]
        linebreak()
        v(0em)
      }
      text(size:Huge, it.body)
      v(1em)
    })
  }

  body

  end-appendix()
}
