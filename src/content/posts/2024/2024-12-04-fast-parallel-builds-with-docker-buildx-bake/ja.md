---
title: docker buildx bake で高速並列ビルド
slug: fast-parallel-builds-with-docker-buildx-bake
publishedAt: "2024-12-04T00:46:08+09:00"
topics: [programming]
lead: Docker ビルド職人の朝は早い。モノリポの数十のマイクロサービスを、それぞれのコンテナイメージにビルドするのに数分かかるようになってしまいました。全部一つのイメージに入れればいいじゃない、という突っ込みは禁止です。シェル芸で並列化する手もありますが、もっと楽な方法があります。docker buildx bake の紹介です。
---
Docker ビルド職人の朝は早いーー

毎日コンテナイメージを山ほどビルドしては捨てている皆様、おはようございます。
ビルドの速度はそのまま CI にかかる時間だったりするので、短縮には余念のないことと思います。

レイヤのキャッシュやマルチステージビルドといった基本テクニックについて、ご存じない方は以下の記事がお勧めです。

[2024年版のDockerfileの考え方＆書き方 | フューチャー技術ブログ](https://future-architect.github.io/articles/20240726a/)

この記事では、良い Dockerfile をさらに活用できる、かもしれない [`docker buildx bake`](https://matsuand.github.io/docs.docker.jp.onthefly/engine/reference/commandline/buildx_bake/) について紹介します。

<!-- more -->

bake の紹介の前に、私が抱えていた問題を説明します。

目下のプロジェクトでは Kubernetes 上で多数のマイクロサービスを動作させています。
マイクロサービス群はモノリポ（monorepo）上の共通のフレームワークやライブラリを用いて効率的に開発されています。
そのため、全マイクロサービスをビルドすること自体は時間を要さず速やかにできます。

問題はマイクロサービスそれぞれを別のコンテナイメージにするのに時間を要していたことです。

... 「全サービス一つのイメージにぶっこんで、引数でどれを実行するか切り替えればいいじゃない」という突っ込みは禁止です。
ま、ちょっと前流行りましたよね、そういうハイパーなイメージ。

<span style="font-size: 120%">でもここでは忘れてください。</span>

以下のような Dockerfile でまとめてビルドして、各ステージで特定のマイクロサービスのイメージを作っています。

```dockerfile
ARG base_image=gcr.io/distroless/static-debian11

# The first stage to build all binaries
FROM golang AS build

WORKDIR /go/src
RUN mkdir /gobin
RUN GOBIN=/gobin go install ./...

# service1
FROM $base_image AS service1

COPY --from=build /gobin/service1 /
ENTRYPOINT ["/service1"]

# service2
FROM $base_image AS service2

COPY --from=build /gobin/service2 /
ENTRYPOINT ["/service2"]

# service3
FROM $base_image AS service3

COPY --from=build /gobin/service3 /
ENTRYPOINT ["/service3"]
```

こうすると `build` ステージはキャッシュされるので、以下のようにターゲットステージを指定することで各マイクロサービス用イメージが高速に作れます。

```shell
for img in service1 service2 service3 ...; do
    docker buildx build --target=$img -t $img:test .
done
```

これでしばらくは満足していたんですが、サービスの数が数十を越えるようになってくると数分かかるようになり改善したくなりました。
時間がかかる理由は単純で、ビルドするイメージ数に比例して時間がかかるためです。
for ループなので、直列実行されて CPU がたくさんあっても速くなりません。

では `docker buildx build` を並列実行すれば解決しそうですね。
それはきっとそうで、シェル芸をたしなむ方なら `xargs -P $(nproc)` でさっと片づけるところかもしれません。

<span style="font-size: 150%">でもここでは忘れてください。</span>

いやま、`xargs` 使うにしても `build` ステージはほかに先行させなきゃいけないとか、ほらちょっと面倒でしょう？

というわけで本題の `docker buildx bake` の出番となります。

これはなにかというと、`docker-bake.hcl` みたいなファイルに書いたルールに従ってイメージをビルドしてくれるものです。
Makefile のターゲットのように、ビルドするイメージをターゲットとして書いておくことができます。
これの何がいいって、最終的に欲しいターゲットを列挙すれば並列処理等は勝手にやってくれるんですよ！

例えば上の Dockerfile にある serviceX のターゲットは、matrix という機能で以下のようにシンプルに書くことができます。

```hcl
target "default" {
    matrix = {
        img = [
            "service1",
            "service2",
            "service3",
            "service4",
            "service5",
            "service6",
            ...
        ]
    }

    name = img
    tags = ["${img}:test"]
    target = img
}
```

上記の内容を `docker-bake.hcl` として Dockerfile と同じディレクトリにおいて、`docker buildx bake` を実行すれば全マイクロサービスのコンテナイメージを自動で並列にビルドしてくれます。

うちではこれで数分ビルド時間を削減できましたが、コンテナイメージの数が多いほど効果があるでしょう。

以上です。
