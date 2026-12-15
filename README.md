# 素因数分解が一意なのは、当たり前ではない

一意分解整域とネーター環への入門プリント（A4・4 ページ）と、その解説サイトです。
プリントの例・表・数値は、すべて Typst のコードでコンパイル時に計算しています。

- 解説サイト: https://shimizudan.github.io/unique-factorization/
- PDF: [unique-factorization.pdf](unique-factorization.pdf)
- ソース: [unique-factorization.typ](unique-factorization.typ)

## 内容

1. 素因数分解の定理は 2 つの主張（存在と一意性）でできている
2. おもちゃの世界（偶数の世界、ヒルベルトの世界）
3. 単元・既約元・素元・一意分解整域
4. ℤ[√−5] での反例
5. 分解の「長さ」まで変わる世界
6. 理想数とイデアル
7. 類数の計算とヘーグナー–ベイカー–スタークの定理
8. ネーター環
9. 環の地図と歴史

## 使い方

```sh
typst compile unique-factorization.typ   # PDF を作る
python3 site/build.py                    # PDF とサイト（docs/）をまとめて作り直す
```

フォント（Hiragino Kaku Gothic ProN）は macOS 用です。他の環境では `typst fonts` で確認して書き換えてください。
