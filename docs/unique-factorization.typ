// ============================================================
//  素因数分解が一意なのは「当たり前」ではない
//  ── 一意分解整域とネーター環への入門プリント
//  コンパイル:  typst compile unique-factorization.typ
//  このプリントの例・表・数値は，すべてコンパイル時に Typst で計算している。
// ============================================================

#let accent = rgb("#1f5f7a")
#let warm   = rgb("#b5452c")
#let soft   = rgb("#f3f6f8")
#let good   = rgb("#2a7a3a")

#set page(
  paper: "a4",
  margin: (x: 17mm, top: 15mm, bottom: 15mm),
  footer: context align(center, text(8pt, luma(120))[
    素因数分解が一意なのは当たり前ではない ── #counter(page).display("1 / 1", both: true)
  ]),
)
#set text(font: "Hiragino Kaku Gothic ProN", size: 9.6pt, lang: "ja")
#set par(justify: true, leading: 0.78em, spacing: 1.0em)
#show raw: set text(font: ("Menlo", "Hiragino Kaku Gothic ProN"), size: 8.3pt)
#set heading(numbering: "1")
#show heading.where(level: 1): it => block(above: 1.4em, below: 0.75em, breakable: false)[
  #box(fill: accent, inset: (x: 5pt, y: 3pt), radius: 2pt,
    text(white, weight: "bold", size: 10.5pt, counter(heading).display()))
  #h(4pt) #text(accent, weight: "bold", size: 12pt, it.body)
]
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.6em, breakable: false,
  text(accent, weight: "bold", size: 10.5pt)[#sym.square.filled.small #it.body])
#show strong: set text(fill: warm)

// ---------- 枠 ----------
#let defbox(title, body) = block(width: 100%, fill: soft, stroke: (left: 2.5pt + accent),
  inset: (x: 9pt, y: 7pt), radius: (right: 3pt), breakable: false,
)[#text(accent, weight: "bold", title) #h(6pt) #body]
#let thmbox(title, body) = block(width: 100%, stroke: 0.8pt + accent,
  inset: (x: 9pt, y: 7pt), radius: 3pt, breakable: false,
)[#text(accent, weight: "bold", title) #h(6pt) #body]
#let calcnote(body) = text(7.6pt, luma(110))[#sym.triangle.r.filled #body]

// ============================================================
//  計算部分（ここで求めた値を本文・表に流し込む）
// ============================================================
#let is-prime(n) = n >= 2 and range(2, n).all(d => d * d > n or calc.rem(n, d) != 0)

// 「世界」の中で n を既約な数（atoms）の積に分ける方法をすべて求める
// inw: その世界の数かどうか， lo: 因数を小さい順に並べるための下限
#let factorizations(n, atoms, inw, lo: 0) = {
  let res = ()
  if atoms.contains(n) and n >= lo { res.push((n,)) }
  for a in atoms {
    if a * a > n { break }
    if a >= lo and calc.rem(n, a) == 0 and inw(calc.quo(n, a)) {
      for rest in factorizations(calc.quo(n, a), atoms, inw, lo: a) { res.push((a,) + rest) }
    }
  }
  res
}
#let show-fact(f) = f.map(str).join(" × ")
// 「441 = 9 × 49 = 21 × 21」の形の 1 行
#let fact-line(x) = box(text(font: "New Computer Modern Math", ((str(x.n),) + x.fs.map(show-fact)).join(" = ")))

// --- 偶数の世界 2Z ---
#let E-max = 120
#let in-E(n) = calc.even(n) and n > 0
#let E-atoms = range(2, E-max + 1).filter(n => calc.rem(n, 4) == 2)
#let E-multi = (range(2, E-max + 1, step: 2)
  .map(n => (n: n, fs: factorizations(n, E-atoms, in-E)))
  .filter(x => x.fs.len() >= 2))

// --- ヒルベルトの世界 {1, 5, 9, 13, ...} ---
#let H-max = 1700
#let in-H(n) = calc.rem(n, 4) == 1
#let H-atoms = range(5, H-max + 1, step: 4).filter(n =>
  range(5, n, step: 4).all(d => d * d > n or calc.rem(n, d) != 0 or not in-H(calc.quo(n, d))))
#let H-multi = (range(5, H-max + 1, step: 4)
  .map(n => (n: n, fs: factorizations(n, H-atoms, in-H)))
  .filter(x => x.fs.len() >= 2))

// --- 二次の整数環のノルム ---
// Z[√-5] の a + b√-5 のノルム a² + 5b² がとる値（limit 以下）
#let norm-values(D, limit) = {
  let vals = ()
  for b in range(0, limit + 1) {
    if D * b * b > limit { break }
    for a in range(0, limit + 1) {
      let v = a * a + D * b * b
      if v > limit { break }
      if not vals.contains(v) { vals.push(v) }
    }
  }
  vals.sorted()
}
#let N5 = norm-values(5, 400)
// ノルム N の元が既約であることの判定（十分条件）：
// N = d · (N/d), 1 < d < N で，d と N/d がどちらもノルムの値になる分け方がない
#let irreducible-by-norm(N, vals) = range(2, N).all(d =>
  calc.rem(N, d) != 0 or not (vals.contains(d) and vals.contains(calc.quo(N, d))))
// n ≤ 50 で「有理素数への分解」と「a ± b√-5 への分解」が両方ある数を探す
#let Z5-examples = (range(2, 51).map(n => {
  let ps = ()
  let m = n
  for p in range(2, n + 1) {
    while calc.rem(m, p) == 0 { ps.push(p); m = calc.quo(m, p) }
  }
  let pairs = ()
  for b in range(1, 4) {
    for a in range(0, 8) {
      if a * a + 5 * b * b == n { pairs.push((a, b)) }
    }
  }
  (n: n, ps: ps, pairs: pairs)
}).filter(x =>
  x.ps.len() >= 2 and x.pairs.len() >= 1
  and x.ps.all(p => irreducible-by-norm(p * p, N5))
  and x.pairs.all(_ => irreducible-by-norm(x.n, N5))))
#let elt(a, b) = if a == 0 { $#b sqrt(-5)$ } else if b == 1 { $#a plus.minus sqrt(-5)$ } else { $#a plus.minus #b sqrt(-5)$ }

// --- Z[(1+√-23)/2]：ノルム (a² + 23b²)/4 ---
#let N23 = {
  let vals = ()
  for b in range(0, 6) {
    for a in range(0, 30) {
      if calc.rem(a - b, 2) == 0 {
        let v = calc.quo(a * a + 23 * b * b, 4)
        if v <= 60 and not vals.contains(v) { vals.push(v) }
      }
    }
  }
  vals.sorted()
}

// --- 類数（被約二次形式を数える） ---
#let class-number(D) = {
  let h = 0
  let a = 1
  while 3 * a * a <= -D {
    for b in range(-a + 1, a + 1) {
      if calc.rem(b * b - D, 4 * a) == 0 {
        let c = calc.quo(b * b - D, 4 * a)
        if c >= a and not (a == c and b < 0) and calc.gcd(calc.gcd(a, calc.abs(b)), c) == 1 { h += 1 }
      }
    }
    a += 1
  }
  h
}
#let squarefree(d) = range(2, d + 1).all(p => p * p > d or calc.rem(d, p * p) != 0)
#let disc(d) = if calc.rem(d, 4) == 3 { -d } else { -4 * d }
#let d-max = 400
#let h-table = range(1, d-max + 1).filter(squarefree).map(d => (d: d, h: class-number(disc(d))))
#let h-one = h-table.filter(x => x.h == 1).map(x => x.d)

// --- オイラーの素数生成式 n² + n + q ---
#let euler-q = range(2, 200).filter(q => is-prime(q) and range(0, q - 1).all(n => is-prime(n * n + n + q)))

// ============================================================
//  タイトル
// ============================================================
#block(width: 100%, inset: (bottom: 7pt), stroke: (bottom: 1.3pt + accent))[
  #text(8.5pt, luma(100))[環論への入り口 ── 一意分解整域とネーター環]
  #v(-3pt)
  #text(18pt, weight: "bold")[素因数分解が一意なのは，当たり前ではない]
]
#v(3pt)
$60 = 2^2 times 3 times 5$ のように，2 以上の整数は素数の積に分解でき，その分け方は（順番を除いて）*ただ 1 通り*です。
小学校以来ずっと使ってきたので当たり前に感じますが，実はこれは*整数という世界の特別な性質*です。
少し世界を変えるだけで，「分け方が 2 通り以上ある」「分解が終わらない」ということが普通に起こります。
このプリントでは，そのような世界を実際に見て回り，「一意に分解できる世界」と「分解が必ず終わる世界」に名前を付けます。

= 素因数分解の定理は 2 つの主張でできている

#thmbox[算術の基本定理][
  2 以上の整数は，(i) 素数の積で表せる（*存在*）。 (ii) その表し方は，積の順序を除いてただ 1 通り（*一意性*）。
]

(i) は「分けられるだけ分ける」と，数がどんどん小さくなるので必ず終わる，という理由で成り立ちます。
本当に深いのは (ii) です。一意性は次の鎖でつながって証明されます。

#align(center, block(inset: (y: 3pt))[
  #set text(9pt)
  #let st(t) = box(fill: soft, stroke: 0.6pt + accent, inset: (x: 6pt, y: 4pt), radius: 3pt, t)
  #let ar = text(accent, weight: "bold")[ #sym.arrow.r ]
  #st[余りのある割り算] #ar #st[ユークリッドの互除法] #ar #st[$a x + b y = gcd(a, b)$] #ar #st[*$p | a b ==> p | a$ または $p | b$*] #ar #st[一意性]
])

太字の性質（*ユークリッドの補題*，『原論』第 7 巻命題 30）が一意性の心臓部です。
2 通りの分解 $p_1 p_2 dots.c = q_1 q_2 dots.c$ があったとすると，$p_1$ は右辺を割り切るので，補題を繰り返し使えば $p_1$ はどれかの $q_j$ を割り切り，$p_1 = q_j$ と分かります。両辺から消して同じことを繰り返せば，2 つの分解は一致します。
つまり，*一意性は「割り算がうまくできる」ことのおかげ*なのです。

= おもちゃの世界で，一意性が崩れるのを見る

== 偶数だけの世界
#v(2pt)
偶数 $2, 4, 6, 8, dots$ だけが存在する世界を考えます。この世界で「これ以上偶数の積に分けられない数」は，4 で割って 2 余る数 $2, 6, 10, 14, dots$ です。
これを素数の代わりにして分解すると：

#block(inset: (left: 1em))[
  #for x in E-multi.slice(0, 5) [
    #fact-line(x) #h(1.6em)
  ]
]
#calcnote[#E-max 以下で 2 通り以上に分解できる偶数は #E-multi.len() 個（Typst で全探索）。]

== ヒルベルトの世界 $\{1, 5, 9, 13, 17, dots\}$
#v(2pt)
4 で割って 1 余る数だけの世界です（D. ヒルベルトが講義で使った例）。この世界の数どうしを掛けても，やはり 4 で割って 1 余ります。
この世界での「素数」（それより小さいこの世界の数の積に分けられない数）は

#block(inset: (left: 1em))[$#H-atoms.filter(n => n < 100).map(str).join(", "), dots$]

です。ふつうの素数でない $9 = 3 times 3$ や $21 = 3 times 7$ も，3 や 7 がこの世界にないので「素数」になります。すると：

#block(inset: (left: 1em))[
  #for x in H-multi.slice(0, 6) [
    #fact-line(x) #h(1.6em)
  ]
]
#calcnote[#H-max 以下で 2 通り以上に分解できる数は #H-multi.len() 個。$441 = 3^2 times 7^2$ を「3 と 7 の組」で分ける方法が 2 通りあるのが原因です。]

どちらの世界でも，分解そのものはできます（存在は成り立つ）が，一意性が壊れています。
原因は，世界が「割り算で閉じていない」ためにユークリッドの補題が成り立たないことです。
たとえばヒルベルトの世界で，$21$ は $9 times 49 = 441$ を割り切るのに，$9$ も $49$ も割り切りません。

= 言葉の準備：環・単元・既約元・素元

#defbox[環][足し算・引き算・掛け算ができ，ふつうの計算法則（結合・分配法則など）が成り立つ数の集まり。$ZZ$，$QQ$，多項式全体 $QQ[x]$ など。
この先は掛け算が可換で 1 を持ち，$a b = 0 ==> a = 0$ または $b = 0$ となる環（*整域*）だけを考えます。]
#v(-2pt)
#grid(columns: (1fr, 1fr, 1fr), gutter: 6pt,
  defbox[単元][逆数を持つ元。$ZZ$ では $plus.minus 1$ だけ。分解では「単元倍の違い」は同じとみなす（$6 = 2 times 3 = (-2) times (-3)$ は同じ分解）。],
  defbox[既約元][単元でない $p$ で，$p = a b$ と書くと必ず $a$ か $b$ が単元になるもの。「これ以上分けられない」元。],
  defbox[素元][単元でない $p$ で，$p | a b$ ならば $p | a$ または $p | b$ となるもの。「ユークリッドの補題」を満たす元。],
)

どんな整域でも「素元 $==>$ 既約元」は成り立ちます。逆の「*既約元 $==>$ 素元*」が成り立つかどうかが，一意性の分かれ目です。
$ZZ$ ではこれが成り立つ（ユークリッドの補題）ので，「素数」という 1 つの言葉で両方を指しても困りませんでした。

#thmbox[一意分解整域（UFD）][
  整域であって，0 でも単元でもない元が，既約元の積に単元倍と順序を除いてただ 1 通りに表せるもの。
  *既約元の積に分けられ（存在），しかも既約元がすべて素元*であることと同じです。
]

== ヒルベルトの世界を，この言葉で見直す
#v(2pt)
$H = {1, 5, 9, 13, dots}$ は足し算で閉じていないので環ではなく，掛け算だけの世界（*乗法的半群*，モノイド）です。
それでも単元・既約元・素元は同じ言葉で定義できます（割り切る $a | b$ は「$b = a c$ となる $c$ が $H$ の中にある」と読む）。$H$ の単元は $1$ だけです。
4 で割って $r$ 余る素数全体を $PP_(4, r)$ と書くと（$PP_(4,1) = {5, 13, 17, dots}$，$PP_(4,3) = {3, 7, 11, dots}$），

#align(center, block(fill: soft, stroke: 0.6pt + accent, inset: (x: 14pt, y: 7pt), radius: 3pt)[
  $ "Prime"(H) = PP_(4, 1), wide "Irr"(H) = PP_(4, 1) union (PP_(4, 3) dot PP_(4, 3)) $
])

となります（$"Irr"$ は既約元，$"Prime"$ は素元の全体，$PP_(4,3) dot PP_(4,3) = {9, 21, 33, 49, dots}$ は $PP_(4,3)$ の 2 つの積）。

- *既約元。* $H$ の数をふつうに素因数分解すると，$PP_(4,3)$ の素数は偶数個現れます。素因数が $PP_(4,1)$ の 1 個だけ，または $PP_(4,3)$ の 2 個だけなら分けようがなく，それ以上あれば「$PP_(4,1)$ の 1 個」か「$PP_(4,3)$ の 2 個」をくくり出して $H$ の中で分けられます。
- *$PP_(4,1)$ は素元。* $p in PP_(4,1)$ が $H$ の中で $a b$ を割り切れば，$ZZ$ のユークリッドの補題で $p | a$（としてよい）。$a slash p$ は 4 で割って 1 余るので $H$ に入り，$H$ の中でも $p | a$ です。
- *$PP_(4,3) dot PP_(4,3)$ は素元でない。* $p != q$ なら $p q | p^2 dot q^2$ なのに，$p q$ は $p^2$ も $q^2$ も割り切りません。$p^2$ も，別の $r in PP_(4,3)$ で $p^2 | (p r)(p r)$ なのに $p^2 divides.not p r$。例：$21 | 9 times 49$，$9 | 21 times 21$。

つまりさきほど「素数」とよんだ $5, 9, 13, 17, 21, dots$ は*既約元*のことで，そのうち $9, 21, 33, dots$ は*既約元だが素元ではない*のです。
「既約元 $==>$ 素元」が崩れたので，一意性も崩れました。

#thmbox[一意性が崩れる最小の数][
  分解が 2 通り以上あるには，$PP_(4,3)$ の素因数を（重複込みで）4 個以上含み，その「2 個ずつの組み方」が 2 通り以上必要です。
  $81 = 9 times 9$，$189 = 9 times 21$，$297 = 9 times 33$，$405 = 5 times 9 times 9$ は組み方が 1 通りなので，
  *最小は $#H-multi.first().n = 3^2 times 7^2 = 9 times 49 = 21 times 21$* です。
]
#calcnote[最小性は Typst で全探索して確認。なお分解に現れる既約元の個数は「$PP_(4,1)$ の個数 $+ PP_(4,3)$ の個数 $slash 2$」でいつも同じ（*長さは一意*：半分解的）。長さまで変わる例は後で見ます。]

= 本物の数の世界での反例：$ZZ[sqrt(-5)]$

$a + b sqrt(-5)$（$a, b$ は整数）の形の数全体 $ZZ[sqrt(-5)]$ は環になります。
分解を調べる道具は*ノルム* $N(a + b sqrt(-5)) = a^2 + 5 b^2$ です。$N(alpha beta) = N(alpha) N(beta)$ が成り立ち，ノルムが 1 になるのは単元 $plus.minus 1$ だけです。
ノルムがとる値を小さい順に並べると

#block(inset: (left: 1em))[$#N5.filter(v => v <= 50).map(str).join(", "), dots$]

#calcnote[$a^2 + 5b^2 lt.eq 50$ となる $(a, b)$ をすべて調べた結果。*2 と 3 が現れない*ことが鍵です。]

ノルム 2 や 3 の元がないので，ノルム 4 の $2$，ノルム 9 の $3$，ノルム 6 の $1 plus.minus sqrt(-5)$ はどれも既約元です（もし分けられたら，ノルム 2 か 3 の因数が必要になる）。ところが

$ 6 = 2 times 3 = (1 + sqrt(-5)) times (1 - sqrt(-5)) $

と，既約元への分解が 2 通りあります。$2$ は $(1 + sqrt(-5))(1 - sqrt(-5))$ を割り切るのに，どちらの因数も割り切らない（$(1 plus.minus sqrt(-5)) slash 2$ は $ZZ[sqrt(-5)]$ に入らない）ので，*2 は既約元だが素元ではありません*。同じ現象は次々に見つかります。

#block(breakable: false, width: 100%, align(center, text(9pt, table(
  columns: 3,
  align: (right, left, left),
  stroke: (x, y) => (bottom: if y == 0 { 0.8pt + accent } else { 0.4pt + luma(210) }),
  inset: (x: 9pt, y: 4pt),
  table.header([*数*], [*整数の素数での分解*], [*$a plus.minus b sqrt(-5)$ による分解*]),
  ..Z5-examples.map(x => (
    $#x.n$,
    $#x.ps.map(str).join($times$)$,
    x.pairs.map(((a, b)) => $(#elt(a, b))$).join([ #h(0.3em) / #h(0.3em) ]),
  )).flatten(),
))))
#calcnote[50 以下の数を全探索。表の因数はすべて，ノルムによる判定で既約元であることを確認済み。$(a plus.minus b sqrt(-5))$ は $(a + b sqrt(-5))(a - b sqrt(-5))$ の略。]

= 分解の「長さ」まで変わる世界

$ZZ[sqrt(-5)]$ では，分解が何通りあっても*因数の個数*は同じでした。もっと崩れた世界もあります。
$alpha = (a + b sqrt(-23)) slash 2$（$a, b$ はともに偶数かともに奇数）全体の環では，ノルムは $(a^2 + 23 b^2) slash 4$ で，その値は

#block(inset: (left: 1em))[$#N23.filter(v => v <= 30).map(str).join(", "), dots$]

と *2 が現れません*。だから $2$（ノルム 4）も $(3 plus.minus sqrt(-23)) slash 2$（ノルム 8 $= 2 times 4$）も既約元で，

$ 8 = 2 times 2 times 2 = (3 + sqrt(-23)) / 2 times (3 - sqrt(-23)) / 2 $

と，*3 個の積にも 2 個の積にも*分かれます。
（カーリッツの定理（1960）：この種の環で因数の個数が常にそろうのは，後で出てくる「類数」が 2 以下のときに限る。この環の類数は #class-number(-23) です。）

= 救いの手：理想数とイデアル

1847 年，ラメは「フェルマーの最終定理を証明した」と発表しました。その証明は，1 の $p$ 乗根 $zeta$ を使った $ZZ[zeta]$ で一意分解ができることを*暗黙に仮定*していました。
ところがクンマーは，$p = 23$ のときに一意性が崩れることをすでに見つけていました。
クンマーは，壊れた一意性を取り戻すため「*理想数*」という仮想的な数を導入し，デデキントがそれを*イデアル*（元の倍数全体を一般化した集合）として整備しました。

$ZZ[sqrt(-5)]$ のイデアル $frak(p) = (2, 1 + sqrt(-5))$，$frak(q) = (3, 1 + sqrt(-5))$，$overline(frak(q)) = (3, 1 - sqrt(-5))$ を使うと

$ (2) = frak(p)^2, quad (3) = frak(q) overline(frak(q)), quad (1 + sqrt(-5)) = frak(p) frak(q), quad (1 - sqrt(-5)) = frak(p) overline(frak(q)) $

となり，2 通りに見えた $6$ の分解は，どちらも同じ $(6) = frak(p)^2 frak(q) overline(frak(q))$ の*組み合わせ方の違い*にすぎないと分かります。
数のレベルでは崩れた一意性が，*イデアルのレベルでは完全に回復*するのです（このような環を*デデキント環*といいます）。
「イデアルの世界」と「数の世界」のずれの大きさを測る数が*類数* $h$ で，$h = 1$ のときに限り数のレベルでも一意分解ができます。

= 類数を計算してみる

$QQ(sqrt(-d))$（$d$ は平方因子をもたない正の整数）の整数環の類数は，判別式 $D$ の「被約二次形式」$a x^2 + b x y + c y^2$ の個数として計算できます。
$d lt.eq 40$ の結果：

#let h-small = h-table.filter(x => x.d <= 40)
#align(center, text(8.6pt, table(
  columns: h-small.len() + 1,
  align: center,
  stroke: (x, y) => (left: if x == 1 { 0.8pt + accent }, bottom: if y == 0 { 0.4pt + luma(200) }),
  inset: (x: 3.2pt, y: 4pt),
  [$d$], ..h-small.map(x => [#x.d]),
  [$h$], ..h-small.map(x => if x.h == 1 { text(good, weight: "bold", str(x.h)) } else { text(warm, str(x.h)) }),
)))
#calcnote[$d lt.eq #d-max$ の範囲で類数を計算すると，$h = 1$ になるのは $d = #h-one.map(str).join(", ")$ の #h-one.len() 個だけでした。]

#thmbox[ヘーグナー–ベイカー–スタークの定理（1952, 1966–67）][
  $QQ(sqrt(-d))$ の整数環が一意分解整域になるのは，$d = 1, 2, 3, 7, 11, 19, 43, 67, 163$ の *9 個だけ*。
]
虚二次の世界では，一意分解できるのはこの 9 つだけで，*残りの無数の世界ではすべて一意性が崩れている*のです。
（ガウスは『整数論』（1801）で，これで全部だろうと予想していました。一方，実二次体 $QQ(sqrt(d))$ で類数 1 のものが無限にあるかは，今も未解決です。）

*おまけ：オイラーの素数生成式。*
$n^2 + n + 41$ は $n = 0, 1, dots, 39$ ですべて素数になります（$41, 43, 47, 53, dots$）。
$n^2 + n + q$ が $n = 0, dots, q - 2$ ですべて素数になる素数 $q$ を探すと $q = #euler-q.map(str).join(", ")$ で，
$4 q - 1 = #euler-q.map(q => str(4 * q - 1)).join(", ")$ は*上の 9 個のリストにぴったり入っています*（ラビノヴィッチの定理，1913）。
#calcnote[$q < 200$ の素数をすべて調べた結果。]

= ネーター環：「分解が必ず終わる」世界

ここまでは「一意性」の話でした。もう一方の「*存在*」，つまり分解が有限回で終わることも，当たり前ではありません。

#thmbox[ネーター環][
  イデアルの増大列 $I_1 subset.eq I_2 subset.eq I_3 subset.eq dots.c$ が必ずどこかで止まる（以後ずっと等号になる）環。E. ネーターが 1921 年の論文で本格的に使った条件です。
]

$a = b c$ と分けると，倍数の集合（単項イデアル）は $(a) subset.neq (b)$ と真に大きくなります。分解を続けることはイデアルの増大列を作ることなので，
*ネーター整域では，0 でも単元でもない元は必ず既約元の有限個の積に分けられます*（存在）。$ZZ$，$ZZ[sqrt(-5)]$，多項式環 $QQ[x, y]$ などはネーター環です。

ネーター環でない世界では，分解が終わらないことがあります。

- *$ZZ + x QQ[x]$*（定数項が整数で，ほかの係数は有理数の多項式全体）：単元は $plus.minus 1$ だけなので $2$ は単元でなく，
  $ x = 2 dot x / 2 = 2 dot 2 dot x / 4 = 2 dot 2 dot 2 dot x / 8 = dots.c $
  と*永遠に分け続けられます*。イデアルの列 $(x) subset.neq (x slash 2) subset.neq (x slash 4) subset.neq dots.c$ が止まりません。
- *代数的整数全体の環*：$alpha = sqrt(alpha) dot sqrt(alpha)$ と必ず分けられるので，*既約元が 1 つも存在しません*。

逆に，一意分解整域でもネーター環とは限りません。無限個の変数の多項式環 $QQ[x_1, x_2, x_3, dots]$ は一意分解整域ですが，
$(x_1) subset.neq (x_1, x_2) subset.neq (x_1, x_2, x_3) subset.neq dots.c$ が止まらないのでネーター環ではありません。
（UFD では元の分解が終わるので，単項イデアルの列だけは必ず止まります。）

= 環の地図

#let layer(name, ex, body, fill: white) = block(width: 100%, fill: fill, stroke: 0.7pt + accent, radius: 4pt,
  inset: (x: 7pt, top: 5pt, bottom: 7pt), breakable: false)[
  #text(accent, weight: "bold", name) \
  #text(8pt, luma(80), ex)
  #v(-3pt)
  #body
]
#grid(columns: (1fr, 1.25fr), gutter: 10pt,
  layer([整域], [例：$ZZ[sqrt(-5)]$，$ZZ + x QQ[x]$], fill: rgb("#ffffff"),
    layer([一意分解整域（UFD）], [例：$ZZ[x]$，$QQ[x, y]$], fill: rgb("#f3f7fa"),
      layer([単項イデアル整域（PID）], [例：$ZZ[(1 + sqrt(-19)) slash 2]$], fill: rgb("#e6eff5"),
        layer([ユークリッド整域], [例：$ZZ$，$ZZ[i]$，$QQ[x]$], fill: rgb("#d6e5ef"),
          layer([体], [例：$QQ$，$RR$，$CC$], fill: rgb("#c4d9e8"), [])
        )
      )
    )
  ),
  {
    set text(8.2pt)
    let y = text(good, weight: "bold")[○]
    let n = text(warm)[×]
    table(
      columns: (auto, auto, auto, auto, 1fr),
      align: (left + horizon, center + horizon, center + horizon, center + horizon, left + horizon),
      stroke: (x, y) => (bottom: if y == 0 { 0.8pt + accent } else { 0.4pt + luma(210) }),
      inset: (x: 4pt, y: 3.6pt),
      table.header([*環*], [*PID*], [*UFD*], [*ネーター*], [*ひとこと*]),
      $ZZ$, y, y, y, [割り算ができる（ユークリッド整域）],
      $ZZ[i]$, y, y, y, [ガウス整数。$5 = (2 + i)(2 - i)$],
      $ZZ[(1 + sqrt(-19)) / 2]$, y, y, y, [PID だがユークリッド整域でない],
      $ZZ[x]$, n, y, y, [$(2, x)$ は単項イデアルでない],
      $QQ[x_1, x_2, dots]$, n, y, n, [UFD だがネーターでない],
      $ZZ[sqrt(-5)]$, n, n, y, [分解はできるが一意でない],
      $ZZ + x QQ[x]$, n, n, n, [分解が終わらない],
      [代数的整数全体], n, n, n, [既約元が存在しない],
    )
  },
)

#v(4pt)
#let events = (
  ([前 300 年頃], [ユークリッド『原論』：補題 $p | a b ==> p | a$ または $p | b$]),
  ([1801], [ガウス『整数論』：素因数分解の一意性をはっきり証明]),
  ([1847], [ラメのフェルマー予想「証明」と，クンマーの理想数]),
  ([1871], [デデキント：イデアルを導入し，一意性を回復]),
  ([1921], [ネーター：イデアルの増大列の条件で環論を整理]),
  ([1952–67], [ヘーグナー，ベイカー，スターク：類数 1 の虚二次体は 9 個]),
)
#block(breakable: false)[
  #text(accent, weight: "bold")[歴史の流れ]
  #v(-2pt)
  #grid(columns: (1fr,) * events.len(), column-gutter: 0pt,
    ..events.map(((y, t)) => block(width: 100%, inset: (x: 5pt, top: 6pt, bottom: 2pt),
      stroke: (top: 2pt + accent))[
      #text(weight: "bold", fill: accent, size: 9.5pt, y) \
      #text(8pt, t)
    ]),
  )
]

#v(2pt)
*まとめ。* 素因数分解は「(i) 分解が終わる」と「(ii) 分け方が 1 通り」の 2 つでできています。
(i) を保証するのが*ネーター性*，(ii) を保証するのが*既約元がすべて素元であること*（その源は割り算）です。
整数はこの 2 つを両方満たす，とても恵まれた世界なのです。

#defbox[考えてみよう][
  #set enum(numbering: "(1)")
  + ヒルベルトの世界で，3 通り以上に分解できる数を探してみよう。（ヒント：4 で割って 3 余る異なる素数を 4 つ使う。）
  + $ZZ[sqrt(-6)]$ では $6 = 2 times 3 = sqrt(-6) times (-sqrt(-6))$ となる。ノルム $a^2 + 6 b^2$ を使って，4 つの因数がどれも既約元であることを確かめよう。
  + $ZZ[sqrt(-3)]$ でも $4 = 2 times 2 = (1 + sqrt(-3))(1 - sqrt(-3))$ と一意性が崩れる。ところが類数の表では $d = 3$ は $h = 1$ だった。何が違うのだろう？（ヒント：$(1 + sqrt(-3)) slash 2$ を仲間に入れる。）
]
