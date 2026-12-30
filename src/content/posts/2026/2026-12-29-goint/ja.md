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
goint は [Quint](https://github.com/quint-co/quint) の Go 実装です。Quint は簡単に言えば型付きの [TLA+](https://github.com/tlaplus/) で、プロトコルの状態遷移やプロセスの競合などを表現し、不変条件や Temporal property という条件を満たすことを検証できる形式言語です。

Quint 本体は TypeScript 製で、構文解析や型検査、シミュレーションを担います。モデル検査では、解析結果を [Apalache](https://apalache-mc.org/) に渡して直接検査するか、Apalache で TLA+ に変換して TLC というモデル検査器で検査します。

```mermaid
flowchart TD
    spec["仕様 (.qnt)"] --> quint["Quint (TypeScript)<br/>構文解析・名前解決・型検査"]
    quint -->|"解析結果の JSON"| apalache["Apalache (Java)<br/>TLA+ に変換"]
    apalache -->|"--backend=apalache"| symbolic["Apalache が直接検査"]
    apalache -->|"--backend=tlc"| tlc["TLC (Java)<br/>全状態を列挙して検査"]
    spec --> goint["goint (Go)<br/>解析から全状態の検査まで 1 プロセス"]
```

goint は v0.3 で Quint + TLC でできることはほぼ完全にできます。TLC と同じく、定数を具体的な値に決めた有限のモデルについて、到達できる状態をすべて調べる方式です。ただし全状態をメモリに載せるので、ディスクも使える TLC でないと扱えない巨大なモデルはあります。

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

こんな文章が長々と続きます。状態の定義だけでも大変そうですし、どの状態から別の状態にどういうときに遷移するのか、不変条件はちゃんと維持できるのか、心許ありません。ぶっちゃけこれで良く作れたな、動いてるな、なんて我が事ながら感心してしまうほど。

## Quint を使い始めた

TLA+ や Quint はまさにこういう記述を曖昧さがない形式で書くための道具です。不変条件や、いずれ収束する状態の証明も可能で仕様の確からしさに自信を持たせてくれます。

TLA+ は 1999 年に登場したようで長らく使える状態ですし、AWS 等の現場で使われていることも知っていましたが、恥を承知で書きますとまともに向き合ってきませんでした。効率を言い訳に、自信があまり無くてもなんとかしてきた負の成功体験が習得を妨げてきました。... 実際とっつきにくいんですよ。

なのですが、ついに重い腰を上げて Quint を業務で使い始めました。理由は、はい、AIです。と言ってもAIが書いてくれるから学習しなくていいことが最大の理由ではありません。**仕様書（正確にはデザインドック）をAIに書かせ始めたら、自然言語で詳細を根掘り葉掘り書いてくるのに辟易したから**です。

AIの特徴は疲れ知らずなところです。人間なら面倒くさくて端折る場面でもさぼらず仕事をする。レビューをさせても、細かな問題を延々追及したりする。かといって、詳細を書くなというのもためらわれます。間違っているわけではないし、むしろプログラムで表現できない仕様のためには書くべき。

そう、問題は自然言語でやらせていることです。システムがどんな状態を取り、どのような条件を満たすべきなのかを形式言語で記述すると良いことがたくさんあります。

* 自然言語で書かれた状態遷移仕様を前に悩まなくて済む
* 不変条件が正しいかどうかはモデルチェッカーが検証してくれる
* AIにとって読みやすいし書きやすい
* 結果として不具合を事前に潰せ、品質が上がる

そんなわけで**合理的にやらない理由がなくなった**というわけです。ちなみに形式言語には他にも Lean や Alloy 等色々あります。Quint を選んだのは集合論と時相論理が私が良く書く仕様に適しているのと、TLA+ より使いやすそうという理由です。

## goint の開発理由と工夫

Quint を使い始めてすぐに以下のような点が気になってしまったからです。

* TypeScript 製で、公式の第一候補は npm でのインストール
* tar 7 npm の脆弱性を警告されるが [tar 8 に上げると不具合](https://github.com/quint-co/quint/issues/2110)
* バックエンドの TLC の実行に Java が必要
* 検証を実行する毎に TLA+ へのコンパイルと TLC の起動が必要
* TLC の検証が遅い

もっぱら Go で開発していて他の言語の依存はなるべくなくしたいです。私個人の好みでは済まなくて、チーム全体で導入が必要になりますので。また Go はコンパイル速度が速くAIで開発していてビルドで待つということはあまりないのですが、Quint は検証に分単位でかかることがざらにあります。

まあ速さは重視されてなかったとは理解します。形式化は一度したらその後はそうそう変わらないので。でも遅いのを我慢する理由も、ないよね？

goint は Quint を直接解釈してモデルの検証を行います。この時点で TLA+ へのコンパイル時間 + JVM 起動時間を省けて３秒速い（手元）。それは序の口で、本丸は以下の工夫です。

* 仕様を Go のクロージャに変換して実行し、一度計算した結果は使い回す
* 状態列挙はCPU並列で、ワーカー同士が待たない
* Level-Order Unary Degree Sequence (LOUDS) で状態を圧縮し、新しい状態はソートしてまとめて照合
* Temporal 検証は状態の増加を極力なくす

結果は以下のグラフをご覧ください。詳細は GitHub で。

```mermaid
xychart-beta
    title "検証時間"
    x-axis "モデルの状態数" ["5,208", "50,816", "296,448", "1,745,408"]
    y-axis "秒" 0 --> 20
    line "goint" [0.02, 0.05, 0.2, 1.6]
    line "Quint + TLC" [3.7, 3.7, 4.3, 8.6]
    line "Quint + TLC (ヒープ 512 MB)" [3.6, 3.8, 5.5, 19]
```

```mermaid
xychart-beta
    title "ピークメモリ"
    x-axis "モデルの状態数" ["5,208", "50,816", "296,448", "1,745,408"]
    y-axis "MB" 0 --> 4000
    line "goint" [21, 41, 85, 186]
    line "Quint + TLC" [792, 915, 2584, 3763]
    line "Quint + TLC (ヒープ 512 MB)" [735, 857, 900, 967]
```

## 速いだけじゃない

### 不変条件をテストするミュータント

不変条件が成り立ったと言われても、安心するのはまだ早いです。書き間違いで常に真になっているだけかもしれません。

そこで goint では、仕様にわざと間違いを入れる「ミュータント」を `goint.yaml` に書けます。

```yaml
models:
  - module: tickets
    mutants:
      - name: a payment does not look for a seat
        breaks: neverOversold
        old: if (sold < SEATS) sold + 1 else sold
        new: sold + 1
```

`goint check` は元の仕様が正しいことに加え、ミュータントが不変条件を破ることも確認します。

```console
$ goint check
[ok] tickets: holds (9 states)
[ok] tickets: mutant "a payment does not look for a seat" breaks neverOversold (9 states)
2 of 2 checks came out as they must
```

どのミュータントにも[バリアント](https://ymmt2005.github.io/goint/project.html#variants)にも破られない不変条件があれば、エラーになります。1 回の検査が速いので、こういう検査をたくさん書いても苦になりません。[OAuth 2.1 / OpenID Connect の例](https://github.com/ymmt2005/goint/tree/main/examples/oauth)では、62 個の検査が手元では 0.5 秒ほどで終わります。

### 仕様どおりか Go のコードをテスト

仕様が正しくても、実装が仕様どおりとは限りません。[mbt パッケージ](https://pkg.go.dev/github.com/ymmt2005/goint/mbt)を使うと、Quint の仕様から直接テストデータを作り、普通の `go test` で実装と突き合わせられます。

```go
for i, h := range mbt.Histories[state](t, mbt.Spec{File: "tickets_histories.qnt"}) {
	t.Run(fmt.Sprint(i), func(t *testing.T) {
		// step は仕様の 1 手を実装で実行し、compare は実装と仕様の状態を比べる
		h.Replay(t, step, compare)
	})
}
```

goint はテスト用モジュールの全状態を調べ、指定した種類の操作をすべて含む、少数の短い実行列を選びます。残り 1 席を 2 人が同時に買おうとする、といった見落としがちな順序も試せます。実装が席の確認を忘れていると、こうなります。

```text
state 4: the shop has sold 2, map[ann:Done bob:Done], want 1, map[ann:Done bob:Done]
```

完全な実装例は <https://github.com/ymmt2005/goint/tree/main/examples/> をご覧ください。

Go 以外の言語でも、`goint generate` が出力する JSON を使えば同じことができます。

## goint は信頼できるの？

形式言語を使う理由は、それで不変条件等が満たされることを保証したいためです。その処理系に不具合がもしあったら台無しですね。

goint は、[意図的に変えている点](https://github.com/ymmt2005/goint/blob/main/docs/differences.md)を除き、本家 Quint と同じ結果になることを確認しています。Quint + TLC を Oracle として、ランダムに生成した仕様や実際に存在するモデルに対する検証結果を突き合わせています。詳しくは GitHub をご確認ください。

実際問題、独立した処理系が複数あることは良いことです。独立した処理系が一つしかないと、Quint 自体の形式化がされていない箇所で不具合が残りやすいためです。例えば [Lean はカーネルの独立実装を歓迎しています](https://lean-lang.org/doc/reference/latest/Elaboration-and-Compilation/#The-Lean-Language-Reference--Elaboration-and-Compilation--The-Kernel)。

> Lean's kernel is written in C++. There are independent re-implementations in [Rust](https://github.com/ammkrn/nanoda_lib) and [Lean](https://github.com/digama0/lean4lean), and the Lean project is interested in having as many implementations as possible so that they can be cross-checked against each other.

## 今後のこと

goint を作る過程で、[Quint の様々な不具合](https://github.com/ymmt2005/goint/blob/main/docs/quint-issues.md)を発見してしまいどうしようとなっているところです。処理系は作れても形式言語の在り方や意味論には素人なので、どう連絡するのが良いか分からない。

Discussions で連絡するとかかなぁ。

goint は我々が使う間はメンテします。利用者が万が一増えてしまったらどうするべきか再検討します。
