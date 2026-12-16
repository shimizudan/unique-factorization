// ============================================================
//  ヒルベルトの世界 {1, 5, 9, 13, ...} ── X 投稿用（問題・解答の 2 枚）
//  PNG 出力:  typst compile --ppi 254 hilbert-world.typ "hilbert-world-{p}.png"
//  （120mm × 150mm × 254ppi ＝ 1200 × 1500 px，4:5）
//  表の数値はすべてコンパイル時に Typst で計算している。
// ============================================================

#let accent = rgb("#1f5f7a")
#let warm   = rgb("#b5452c")
#let soft   = rgb("#f3f6f8")
#let ink    = rgb("#1d2530")

#set page(width: 120mm, height: 150mm, margin: (x: 9mm, top: 9mm, bottom: 8mm),
  fill: white,
  footer: align(right, text(6pt, luma(140))[#context { if here().page() == 1 [4 で割って 1 余る世界] else [ヒルベルトの世界] }　#context counter(page).display("1/1", both: true)]),
)
#set text(font: "Hiragino Kaku Gothic ProN", size: 8.6pt, lang: "ja", fill: ink)
#set par(justify: true, leading: 0.75em, spacing: 0.9em)
#show math.equation: set text(font: "New Computer Modern Math")
#show strong: set text(fill: warm)

// ---------- 計算 ----------
#let N = 100
#let H = range(1, N + 1).filter(n => calc.rem(n, 4) == 1)
// n が H の 1 より大きい 2 数の積に分かれるか
#let splits(n) = H.filter(d => d > 1 and d * d <= n and calc.rem(n, d) == 0
  and calc.rem(calc.quo(n, d), 4) == 1).len() > 0
#let isprime(n) = n > 1 and range(2, n).filter(d => d * d <= n and calc.rem(n, d) == 0).len() == 0
#let Hprimes = H.filter(n => n > 1 and not splits(n))

// ---------- 部品 ----------
#let header(title, sub) = block(width: 100%, fill: accent, inset: (x: 8pt, y: 7pt), radius: 4pt)[
  #text(white, size: 7pt, tracking: 1pt)[#sub] \
  #v(-2pt)
  #text(white, size: 15pt, weight: "bold")[#title]
  #h(4pt) #text(white.darken(10%), size: 10pt)[$H = {1, 5, 9, 13, 17, dots.c}$]
]
#let qnum(n) = box(fill: accent, inset: (x: 4pt, y: 2pt), radius: 2pt,
  baseline: 2pt, text(white, weight: "bold", size: 8pt)[(#n)])
#let item(n, body) = grid(columns: (auto, 1fr), column-gutter: 6pt, row-gutter: 0pt, qnum(n), body)
#let card(body) = block(width: 100%, fill: soft, inset: (x: 8pt, y: 7pt), radius: 3pt, body)

// ============================================================
//  1 枚目：問題
// ============================================================
#header[4 で割って 1 余る世界][PROBLEM ── 素因数分解は「当たり前」か？]
#v(4pt)

4 で割って 1 余る自然数だけを集めた集合
$ H = {4k + 1 mid(|) k = 0, 1, 2, dots.c} = {1, 5, 9, 13, 17, 21, dots.c} $
を考える。

#card[
  $H$ の数 $n > 1$ が，$H$ の中の 1 より大きい 2 数の積で表せないとき，
  $n$ を *$H$-素数* とよぶ。

  #text(7.5pt, luma(90))[例：$45 = 5 times 9$ は $H$-素数でない。 $13$ は $H$-素数。]
]

#v(2pt)
#item(1)[$H$ の 2 数の積は，再び $H$ に属することを示せ。]
#v(3pt)
#item(2)[100 以下の $H$-素数をすべて求めよ。\
  また，そのうち *ふつうの素数でないもの* はどれか。]
#v(3pt)
#item(3)[$H$ の数で，$H$-素数の積への分解が *2 通り以上* あるもの
  （積の順序の違いは同じとみなす）の例を 1 つ挙げよ。]

#v(1fr)
#align(center)[
  #text(7pt, luma(110))[$H$ の数（100 以下）── どれが $H$-素数だろう？]
  #v(-2pt)
  #grid(columns: 10, column-gutter: 3pt, row-gutter: 3pt,
    ..H.map(n => box(width: 8.6mm, height: 6mm, fill: soft, stroke: 0.5pt + accent.lighten(60%), radius: 2pt,
      align(center + horizon, text(8pt, fill: accent, weight: "bold", str(n))))))
]
#v(1fr)
#align(center, block(width: 100%, stroke: (top: 0.6pt + luma(200)), inset: (top: 6pt))[
  #text(7.5pt, luma(100))[
    ふつうの整数では「素因数分解はただ 1 通り」。\
    では，世界を $H$ に狭めても同じことが言えるだろうか？
  ]
])

#pagebreak()

// ============================================================
//  2 枚目：解答
// ============================================================
#header[ヒルベルトの世界][ANSWER ── 分解が 1 通りに決まらない世界]
#v(3pt)

#item(1)[
  $(4a + 1)(4b + 1) &= 16 a b + 4a + 4b + 1 \
    &= 4(4 a b + a + b) + 1$ \
  よって積も 4 で割って 1 余り，$H$ に属する。 #h(1fr) $square$
]

#v(3pt)
#item(2)[
  小さい順にふるいにかけると，100 以下の $H$-素数は次の #Hprimes.len() 個：
  #v(1pt)
  #align(center, grid(columns: 10, column-gutter: 3pt, row-gutter: 3pt,
    ..Hprimes.map(p => box(width: 8.6mm, height: 5.6mm, radius: 2pt,
      fill: if isprime(p) { soft } else { warm.lighten(85%) },
      stroke: 0.5pt + (if isprime(p) { accent.lighten(60%) } else { warm }),
      align(center + horizon, text(8.5pt, weight: "bold",
        fill: if isprime(p) { accent } else { warm }, str(p)))))))
  色付きの #Hprimes.filter(p => not isprime(p)).len() 個はふつうの素数でない：
  #v(1pt)
  #align(center)[
    #set text(8pt)
    $9 = 3 times 3, quad 21 = 3 times 7, quad 33 = 3 times 11, quad 49 = 7 times 7,$ \
    $57 = 3 times 19, quad 69 = 3 times 23, quad 77 = 7 times 11, quad 93 = 3 times 31$
  ]
  $3, 7, 11, dots.c$（4 で割って 3 余る素数）が $H$ にないので，これらはもう分けられない。
]

#v(3pt)
#item(3)[
  たとえば $441 = 3^2 dot 7^2$ は
  #align(center, block(fill: warm.lighten(90%), stroke: 0.7pt + warm, inset: (x: 10pt, y: 5pt), radius: 3pt)[
    #set text(11pt)
    $441 = 9 times 49 = 21 times 21$
  ])
  $(3 dot 3)(7 dot 7)$ と $(3 dot 7)(3 dot 7)$ ── 同じ材料の *組み方* が 2 通りある。
  #v(1pt)
  #text(7.5pt, luma(90))[ほかにも
    $693 = 9 times 77 = 21 times 33$， $1089 = 9 times 121 = 33 times 33$，\
    $1617 = 21 times 77 = 33 times 49$， $1197 = 9 times 133 = 21 times 57$ など。]
]

#v(1fr)
#card[
  #set text(7.6pt)
  この $H$ は，D. ヒルベルトが講義で用いた例として知られる。\
  *教訓* #h(3pt) 「素因数分解の一意性」は自明ではなく，
  ふつうの整数 $ZZ$ が足し算・引き算でも閉じていること
  （ユークリッドの互除法が使えること）に支えられている。
]
