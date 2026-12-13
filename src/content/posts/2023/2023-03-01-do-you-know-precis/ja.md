---
title: PRECIS 知ってますか？
slug: do-you-know-precis
publishedAt: "2023-03-01T15:24:05+09:00"
topics: []
summary: ID 管理の仕事で学んだ PRECIS (RFC 8264) の紹介です。見た目が同じでもバイト列の異なるユニコード文字列を正規化し、ユーザー名やパスワードに使えない文字を弾くプロファイルが定められています。Go なら golang.org/x/text/secure/precis でどうぞ。
---
昨今 ID 管理系の業務をやっていて、まあ色々学びがあるんですがそのうちのひとつ、PRECIS について。

PRECIS というのは [RFC 8264](https://www.rfc-editor.org/rfc/rfc8264.html) で規定される、ユニコード文字列を適正に比較するためのフレームワークです。
**PR**eparation, **E**nforcement, and **C**omparison of **I**nternationalized **S**trings の acronym で PRECIS と呼ばれています。

ユニコードは表示上は同じように見えても UTF-8 のバイト列としては異なる表現になる文字列があったりします。
たとえば「が」は 0xE3 0x81 0x8C もしくは 0xE3 0x81 0x8B 0xE3 0x82 0x99 のどちらかで表現可能です。
当然、単純にバイト列として比較してしまうと同じ文字列なのに異なるという誤判定をしてしまいます。

ここまでは NFC とか NFD といった normalization の話なのですが、PRECIS はそれに加えてユーザー名やパスワードに使えない文字列を除外したりする規則を定めています。
具体的な規則を PRECIS profile と呼んでいて、[RFC 8265](https://www.rfc-editor.org/rfc/rfc8265.html) と[RFC 8266](https://www.rfc-editor.org/rfc/rfc8266.html)では以下の４つが規定されています。

> 編注 on 2025-08-21: [RFC 8266](https://www.rfc-editor.org/rfc/rfc8266.html) で規定される Nickname プロファイルを追記

- UsernameCaseMapped: 大文字小文字を区別しない、ユーザー名用プロファイル。空白文字などは弾かれます。
- UsernameCasePreserved: 大文字小文字を区別する（以下略）
- Nickname: 空白文字を含む一行の文字列用プロファイル。改行は含められない。
- OpaqueString: パスワード用プロファイル。大体の文字は大丈夫だが、コントロールキャラクターとかは弾かれます。

この PRECIS はシステム間でユーザー情報を同期する SCIM などのプロトコルでも採用されているため、新規に ID 管理を実装するならユーザー名やパスワードが PRECIS profile に準拠しているかチェックするようにしておくと、ちょっと相互連携しやすくなるかなと思います。そういうのがなくても、適切に正規化したり不適当な文字を弾いてくれるので使っておくのが安心です。

Go であれば [golang.org/x/text/secure/precis](https://pkg.go.dev/golang.org/x/text/secure/precis) パッケージで利用できるようになっています。
サンプルコードはこちら:  https://go.dev/play/p/rh8Txv4-Oka

以上
