---
title: goint の紹介
slug: goint
publishedAt: "2026-12-29T21:48:02+09:00"
topics: [go]
lead: >-
  仕様書を自然言語で書くのは楽です。でも状態遷移の話になると途端にきな臭くなってくる。そこで型付き TLA+ こと Quint
  を使い始めたのですが、TypeScript に npm、バックエンドには Java と TLC……もっぱら Go
  で暮らす身にはちょっと辛いものがあります。そこで Quint を直接解釈する Go 実装、goint
  を作りました。なぜ作ったのか、どこを工夫して速くしたのか、そして処理系として信頼できるのかまで、順に書いていきます。
---
goint は [Quint](https://github.com/quint-co/quint) の Go 実装です。Quint は簡単に言えば型付きの [TLA+](https://github.com/tlaplus/) で、プロトコルの状態遷移やプロセスの競合などを表現し、不変条件や Temporal property という条件を満たすことを証明できる形式言語です。

Quint の実態は TypeScript で Quint 言語を TLA+ にコンパイルするもので、バックエンドは TLA+ のモデル検査機である TLC や [Apalache](https://apalache-mc.org/) に渡して証明します。goint は v0.3 で Quint + TLC でできることはほぼ完全にできます。

以下もうちょっと詳しいことやなぜ作ったかを書いていきますが、goint を試したいだけの方は <https://github.com/ymmt2005/goint> へどうぞ。

## 仕様書の悩ましいところ

ソフトウェアエンジニアの方は RFC 等、各種の仕様書を読む機会が多いでしょう。あるいは自分で仕様書を書くことも多いでしょう。その際必要に応じて自然言語ではなく ABNF や OpenAPI などの形式で文法やRPCインタフェースが記述されていたり、記述したりしますよね。

もしこれらを使わず文法やRPCインタフェースが全部自然言語で書かれていたら、不便ですし解釈の違いで不具合が多発するだろうことはすぐ理解できると思います。

例えば以下の OpenAPI で書かれたエンドポイントが

```yaml
paths:
  /pets:
    get:
      summary: List all pets
      operationId: listPets
      tags:
        - pets
      parameters:
        - name: limit
          in: query
          description: How many items to return at one time (max 100)
          required: false
          schema:
            type: integer
            format: int32
      responses:
        '200':
          description: A paged array of pets
          headers:
            x-next:
              description: A link to the next page of responses
              schema:
                type: string
          content:
            application/json:    
              schema:
                $ref: "#/components/schemas/Pets"
```

日本語で以下のように書かれていたら困ってしまいます。

> GET で /pets にアクセスすると Pets 型の JSON が 200 ステータスで返る。リクエストは "limit" をクエリパラメーターでつけることができ、int32 型で取得する数を制限できる。limit の最大値は 100。応答ヘッダには "x-next" があり、次のページへの URL が値である。

え、困らない？　そうかもですが、便利なので一度慣れるとやめられません。

閑話休題。まあこの辺りはいいんですよ。手で書くのも読むのも簡単です。ところが、システムやプロトコルの状態遷移を記述しようとすると途端にきな臭くなります。実例として [MySQL オペレーター moco のクラスタ管理の仕様書](https://github.com/cybozu-go/moco/blob/main/docs/clustering.md#possible-states)を見てみましょう。

> MySQLCluster can be one of the following states.
>
> The initial state is *Cloning* if `spec.replicationSourceSecretName` is set, or *Restoring* if `spec.restore` is set. Otherwise, the initial state is *Incomplete*.
>
> Note that, if the primary Pod is **ready**, the `mysqld` is assured writable. Likewise, if a replica Pod is ready, the `mysqld` is assured read-only and running replication threads w/o too much delay.
>
> 1. Healthy
>    1. All Pods are ready.
>
>    2. All replicas have no errant transactions.
>
>    3. All replicas are read-only and connected to the primary.
>
>    4. For intermediate primary instance, the primary works as a replica for an external `mysqld` and is read-only.
> 2. Cloning
>    * `spec.replicationSourceSecretName` is set.
>    * `status.cloned` is false.
>    * The cloning result exists and is not "Completed" *or* there is no cloning result and the instance has no data.
>    * (note: if the primary has some data and has no cloning result, the instance was used to be a replica and then promoted to the primary.)

こんな文章が長々と続きます。状態の定義だけでも大変そうですし、どの状態から別の状態にどういうときに遷移するのか、不変状態はちゃんと維持できるのか、心許ありません。ぶっちゃけこれで良く作れたな、動いてるな、なんて我が事ながら感心してしまうほど。

## Quint を使い始めた

TLA+ や Quint はまさにこういう記述を曖昧さがない形式で書くための道具です。不変条件や、いずれ収束する状態の証明も可能で仕様の確からしさに自信を持たせてくれます。

TLA+ は 27 年前に登場したようで長らく使える状態ですし、AWS 等の現場で使われていることも知っていましたが、恥を承知で書きますとまともに向き合ってきませんでした。効率を言い訳に、自信があまり無くてもなんとかしてきた負の成功体験が習得を妨げてきました。... 実際とっつきにくいんですよ。

なのですが、ついに重い腰を上げて Quint を業務で使い始めました。理由は、はい、AIです。と言ってもAIが書いてくれるから学習しなくていいことが最大の理由ではありません。**仕様書（正確にはデザインドック）をAIに書かせ始めたら、自然言語で詳細を根掘り葉掘り書いてくるのに辟易したから**です。

AIの特徴は疲れ知らずなところです。人間なら面倒くさくて端折る場面でもさぼらず仕事をする。レビューをさせても、細かな問題を延々追求したりする。かといって、詳細を書くなというのもためらわれます。間違っているわけではないし、むしろプログラムで表現できない仕様のためには書くべき。

そう、問題は自然言語でやらせていることです。システムがどんな状態を取り、どのような条件を満たすべきなのかを形式言語で記述すると良いことがたくさんあります。

* 自然言語で書かれた状態遷移仕様を前に悩まなくて済む
* 不変条件が正しいかどうかはモデルチェッカーが検証してくれる
* AIにとって読みやすいし書きやすい
* 結果として不具合を事前に潰せ、品質が上がる

そんなわけで**合理的にやらない理由がなくなった**というわけです。ちなみに形式言語には他にも Lean や Alloy 等色々あります。Quint を選んだのは集合論と時相論理が私が良く書く仕様に適しているのと、TLA+ より使いやすそうという理由です。

## goint の開発理由と工夫

Quint を使い始めてすぐに以下のような点が気になってしまったからです。

* TypeScript 製で npm/pnpm でインストール
* tar 7 npm の脆弱性を警告されるが [tar 8 に上げると不具合](https://github.com/quint-co/quint/issues/2110)
* バックエンドの TLC の実行に Java が必要
* 不変条件の検証毎に TLA+ へのコンパイルと TLC を実行
* TLC の検証が遅い

もっぱら Go で開発していて他の言語の依存はなるべくなくしたいです。私個人の好みでは済まなくて、チーム全体で導入が必要になりますので。また Go はコンパイル速度が速くAIで開発していてビルドで待つということはあまりないのですが、Quint は検証に分単位でかかることがざらにあります。

まあ速さは重視されてなかったとは理解します。形式化は一度したらその後はそうそう変わらないので。でも遅いのを我慢する理由も、ないよね？

goint は Quint を直接解釈してモデルの検証を行います。この時点で TLA+ へのコンパイル時間 + JVM 起動時間を省けて３秒速い（手元）。それは序の口で、本丸は以下の工夫です。

* 状態列挙はCPU並列でフル稼働
* Level-Order Unary Degree Sequence (LOUDS) でメモリを圧縮＆検索
* Temporal 検証は状態の増加を極力なくす

結果は以下のグラフをご覧ください。詳細は GitHub で。

![](./assets/89397b02-aafc-4f0f-9f3c-78effd37c53c-image.png)

## goint は信頼できるの？

形式言語を使う理由は、それで不変条件等が満たされることを保証したいためです。その処理系に不具合がもしあったら台無しですね。

goint は本家 Quint と同等かより正確な結果を出せることを確認しています。Quint + TLC を Oracle として、fuzzing や実際に存在するモデルに対する検証結果が同じであることを確かめています。詳しくは GitHub をご確認ください。

実際問題、処理系が複数あることは良いことです。処理系が一つしかないと、Quint 自体の形式化がされていない箇所で不具合が残りやすいためです。例えば [Lean は他の言語による実装を歓迎しています](https://lean-lang.org/doc/reference/latest//Elaboration-and-Compilation/#The-Lean-Language-Reference--Elaboration-and-Compilation--The-Kernel)。

> Lean's kernel is written in C++. There are independent re-implementations in [Rust](https://github.com/ammkrn/nanoda_lib) and [Lean](https://github.com/digama0/lean4lean), and the Lean project is interested in having as many implementations as possible so that they can be cross-checked against each other.

## 今後のこと

goint を作る過程で、[Quint の様々な不具合](https://github.com/ymmt2005/goint/blob/main/docs/quint-issues.md)を発見してしまいどうしようとなっているところです。処理系は作れても形式言語の在り方や意味論には素人なので、どう連絡するのが良いか分からない。

Discussions で連絡するとかかなぁ。

goint は我々が使う間はメンテします。利用者が万が一増えてしまったらどうするべきか再検討します。
