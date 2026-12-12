---
title: HTTP 100 Continue in Go
slug: http-100-continue-in-go
publishedAt: "2020-10-21T08:22:49+09:00"
topics: []
summary: "Go で HTTP の 100 Continue を扱う方法のメモです。http.Client では ExpectContinueTimeout を設定して Expect: 100-continue ヘッダを付け、http.Server では Body を読む前にヘッダを検査してエラーを返せば良いことを説明します。"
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
