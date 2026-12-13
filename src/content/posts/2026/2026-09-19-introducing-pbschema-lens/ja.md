---
title: pbschema-lens を作った
slug: introducing-pbschema-lens
publishedAt: "2026-09-19T13:12:40+09:00"
topics: []
summary: Protocol Buffers スキーマのドキュメントツールはいくつもあります。でも、無償で使えて、カスタムオプションがきれいに表示されて、導入の手間が少なく、大規模スキーマでも相互リンクや検索ができるもの。そんな条件を満たすものが見つからなかったので作りました。それぞれの既存ツールとの違いと、AI を使った作り方の話もおまけで。
---
こんにちは。涼しくなってきましたね。

Protocol Buffers スキーマのドキュメントツールは幾つもありますが、以下を満たすものがなかったので作りました。
[pbschema-lens](https://github.com/ymmt2005/pbschema-lens) です。できたてほやほやですがお試しいただければ幸い。

[GitHub - ymmt2005/pbschema-lens: HTML site generator for protobuf schema](https://github.com/ymmt2005/pbschema-lens)

- 無償で使える
- カスタムオプションがきれいに表示される
- 導入の手間が少ない
- 大規模スキーマ向けに相互リンクや検索ができる

既存のドキュメンテーションツールやサービスとしては、[Buf Schema Registry (BSR)](https://buf.build/product/bsr) や [protoc-gen-doc](https://github.com/pseudomuto/protoc-gen-doc), [Protobuffet](https://developersblog.dmm.com/entry/2024/08/05/120000) などがあります。詳しいことは DMM さんが過去に記事にまとめているのでそちらをお読みください。

[Docusaurusを利用したProtocol Buffersのドキュメント化 - DMM Developers Blog](https://developersblog.dmm.com/entry/2024/08/05/120000)

その記事にも書いてあるのですが BSR は最も出来が良いものの、非公開の利用においてはタイプ数（≒メッセージ数）に比例した料金体系というのに加え、BSR 上で閲覧者を管理する手間が大きくかかります。
Protobuffet は一瞬使ったのですが、カスタムオプションが表示できないのと、Docusaurus ベースで使い勝手が悪かったです。なお、公開スキーマなら断然 BSR でよいと思います！

<!-- more -->

pbschema-lens は以下の機能を備えています。

- オープンソース（Apache 2.0）
- カスタムオプションの表示と定義へのリンク
    - `google.api.http`, `buf.validate`, [`cybozu.validate`](https://github.com/cybozu/protobuf#cybozuvalidate) は特別な表示
- ワンコマンドで HTML サイトを生成
- 要素間の相互リンク
- [Well-Known Types](https://protobuf.dev/reference/protobuf/google.protobuf/) を包含
- 要素検索と説明文等の全文検索

個人的には満足な出来です。試してみてよかったら[コーヒーをご馳走](https://github.com/sponsors/ymmt2005?frequency=one-time&sponsor=ymmt2005)してくれてもいいですよ。

以下は蛇足というか、AI の話です。まとまりのない散文です。興味がある人だけどうぞ。

---

このツールは以下のように作りました。

1. ChatGPT で壁打ちしながら機能と構成を仮設計
2. Cursor に仮設計を渡して本設計
3. Cursor に実装させて細かなところを調整

それぞれ 1: 3時間, 2: 30 分, 3: 4 時間くらいです。途中わき見もしながらなので全速で作ったわけじゃないです。
モデルは Grok 4.6 Fast。Fast とあるだけにすごい速いですね。業務だと Fable や Opus 使うのですが、あっちは遅い。

Grok 4.6 が作った成果物の品質についてはなにも文句ありません。4.7, 4.8 とどんどん良くなるそうですが、別に待つ必要ないなーと。
見た目についても自分でブラウザ立ち上げて幅変更とかしながら最適化を指示なしでやってくれていて、感心しかない。

ソフトウェア業界で働いているエンジニアならもう皆同じ理解をしていると思いますが、こういう単機能のソフトウェアを作るのはごく僅かなコストと時間でできてしまいます。
SaaS is dead とか言われてましたが、本当に死んだのはシンプルなソフトウェアの「商売」ですね。シンプルなソフトウェア自体はむしろ膨大に量産されますから。

一方、SaaS、特に B2B な SaaS はソフトウェア開発がビジネスの主ではないんですよね。
もちろん開発は大事ですが、それと同等以上に運用とサポート、エコシステムの整備にコストをかけています。

あと大きく影響を受ける（受けている）のは人の採用でしょう。仮に自分が新しく会社を作ってビジネスを始めるなら、人はほとんど採用しないと思います。
必要なのはAIを部下のように使える、各職能のエキスパートだけ。AIが使えず人間の部下を要求するなんて論外。冷徹にいくならこうなる。
でもそんなのをみんながやったら、今後エキスパートはどう育っていくんだろうとか、わかんないこと多いです。

いやはや。
