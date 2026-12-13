---
title: builderscon tokyo 2018 一日目
slug: builderscon-tokyo-2018-day-1
publishedAt: "2018-09-07T22:03:02+09:00"
topics: []
summary: builderscon tokyo 2018 に参加してきました。仕事で Kubernetes を扱っているので、初日はその周辺技術、特にサービスメッシュ関係を中心に聞いてきました。Envoy の開発者自身による内部構造の解説に始まり、実際に導入した会社の話、Istio、分散トレーシングと続く流れが見事すぎて、すっかり理解させられてしまいました。一日目のメモです。
---
[builderscon tokyo 2018](https://builderscon.io/tokyo/2018/)に参加してきましたので、メモ。

仕事で Kubernetes を扱っているので、その周辺技術の話を聞いてきました。
初日はサービスメッシュ関係がたくさん。

<!-- more -->

## [Envoy internals deep dive](https://builderscon.io/tokyo/2018/session/838113b5-ea55-40ae-8ef5-eb461e7b97a2)

Envoy 開発者の Matt Klein 氏による、開発の背景と内部アーキテクチャの解説。
Kubecon EU 2018 の拡大版（同じ？）のようで、そちらの資料は公開されていました。

<iframe id="talk_frame_442270" src="https://speakerdeck.com/player/ad938a4efe2a4fd5843d43b6f24af745" width="710" height="463" style="border:0; padding:0; margin:0; background:transparent;" frameborder="0" allowtransparency="true" allowfullscreen="allowfullscreen" mozallowfullscreen="true" webkitallowfullscreen="true"></iframe>

* マイクロサービスが多様な言語で開発されると、サービス間通信の標準的な振る舞いをライブラリアプローチで実装するのが困難
* そこで L7/L4 プロキシとしてサービス間通信を調整する Envoy を開発
* Envoy 自体は通信処理に専念するデータプレーンで、Envoy のクラスタを管理するコントロールプレーンを別に用意する
* アーキテクチャは... 一言でいって美しい。スライドを見てください。

クラスタ運用に最適化されているので、なるほど評価が高いのも頷けるという感じ。

## [Building and operating a service mesh at mid-size company](https://builderscon.io/tokyo/2018/session/4bf634b9-cc92-4499-ba50-3ff6304e4657)

クックパッド社で Envoy によるサービスメッシュを実装した話。
Envoy をサイドカーコンテナでプロキシとして挟み、サービスディスカバリなどを担わせるシンプルな組み込み方。

資料というかブログが公開されています。

[Service Mesh and Cookpad – Envoy Proxy](https://blog.envoyproxy.io/service-mesh-and-cookpad-ba4d5d915dbd)

## [The state of the art of architecting Kubernetes-based infrastructure -Towards Maximum Security and Usability](https://builderscon.io/tokyo/2018/session/d5a623d0-905f-4b25-8f70-cbf76afe9623)

ちょっとサービスメッシュから離れて Kubernetes クラスタの運用の話。
トラブルで開始が遅れたので駆け足でした。

資料はこちら：

<iframe id="talk_frame_463095" src="https://speakerdeck.com/player/55b5831a57994eaf8682176850601a8b" width="710" height="463" style="border:0; padding:0; margin:0; background:transparent;" frameborder="0" allowtransparency="true" allowfullscreen="allowfullscreen" mozallowfullscreen="true" webkitallowfullscreen="true"></iframe>

[teleport](https://github.com/gravitational/teleport) という監査や二要素認証機能がある SSH サーバーが紹介されていて、
知らなかったので discover something new でした。

## [Istio: Weaving a Secure Service Mesh](https://builderscon.io/tokyo/2018/session/b07f7cee-0cd0-4f44-a9fd-3357e7569493)

GCP の中の人による Envoy を利用した高機能サービスメッシュ Istio の解説。
クックパッドの基本形との最大の違いは、クライアントサイドの Envoy だけでなくサーバーサイドにもリバースプロキシとして Envoy を配置することで、TCP/TLS/HTTP 通信をまるごと乗っ取る構成がとれる点です。

アプリケーションを一切いじることなくネットワーク認証を実装できてしまう（mutual TLS と言ってました）など、サービスメッシュの真価を味合わせてくれるデモになっていました。

## [Understanding Microservices with Distributed Tracing](https://builderscon.io/tokyo/2018/session/4aea56c6-fba0-44d0-ac21-147eb121132b)

クラウドサービスはたった一つのプログラムで動作することはほとんどなく、たいていはリクエストを複数のサービスで処理します。
障害が発生するとどこに問題があったかログなどで確認するわけですが、可視化されていないとログやメトリックをサービス別に順次確認していくことになり、手間も時間もかかる作業になってしまいます。まして、マイクロサービスで数百のサービスがあると人力では困難です。

リクエストがサービス間でどのように処理されているかを視覚化したいというわけで、Lyft の中の取り組みが解説されました。

* 追跡用のログ（instrumentation）を共通化する
* [OpenTracing](http://opentracing.io/) を使うと共通の instrumentation ライブラリが 9 言語に用意されていて良い
* [jaeger](https://www.jaegertracing.io/docs/) で可視化・分析できる
* Envoy/Istio でクライアントとサーバー両端で仲介していれば、アプリケーションを修正する必要もなくなる
* Istion にはサービスのフロントになる Ingress (ロードバランサ)実装もあるので、リクエスト ID 発行から一気通貫できるんだろうな

と、ここまでの流れを踏まえて「サービスメッシュすげぇ！」と理解させられました。
これ、builderscon の運営が意図していたなら（意図していたと確信してます）、見事です。

一言でまとめると、最高でした！
