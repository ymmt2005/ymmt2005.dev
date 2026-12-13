---
title: HTTP 100 Continue in Go
slug: http-100-continue-in-go
publishedAt: "2020-10-21T08:22:49+09:00"
topics: []
summary: 大きなデータを送る前に、サーバーが受け付けてくれるかヘッダだけで確かめたい。そのための HTTP の 100 Continue、Go ではどうやって使うんだっけ。使おうとするたびに忘れて調べなおしているので、自分のためにメモしておきます。http.Client で送る側と、http.Server で受ける側、それぞれのやり方です。
---
使おうとするたびに忘れて調べなおすのでメモ。

HTTP のレスポンスコード 100 は、クライアントが大きなデータを送る前に送信ヘッダレベルで
リクエストの受付が可能か調べて、処理可能ならいったん返すためにある。

用途例： Authorization ヘッダによる認証, Content-Length によるサイズチェック

Go の http.Client では [Transport](https://pkg.go.dev/net/http#Transport) で `ExpectContinueTimeout` を
0 以上に設定し、リクエストヘッダに `Expect: 100-continue` を入れれば、自動で 100 Continue を待機
してからボディを送るようになる。

http.Server は request.Body から読みだすと自動で 100 Continue 応答をクライアントに投げる。
なので 200 以外のエラーは Body から読みだす前にヘッダをチェックして返すようにすれば良い。
