---
title: " http.Response を返すような関数は作らないのが賢明"
slug: do-not-write-functions-returning-http-response
publishedAt: "2017-05-10T13:41:47+09:00"
topics: []
summary: Go の context でタイムアウトを設定して HTTP リクエストを送る関数が http.Response を返すと、関数から戻る時点で cancel されて大きなレスポンスの Body 読み込みが失敗する罠を説明します。小さなデータはヘッダ解析時にバッファされるため成功してしまい、気づきにくいと述べます。
---
Go 1.7 から本体に入った [context](https://golang.org/pkg/context/) パッケージは便利、というより今や必須の道具です。以下のように書くことで、一定時間で処理をキャンセルできたりします。

```go
func slowOperationWithTimeout(ctx context.Context) (Result, error) {
	ctx, cancel := context.WithTimeout(ctx, 100*time.Millisecond)
	defer cancel()  // releases resources if slowOperation completes before timeout elapses
	return slowOperation(ctx)
}
```

`defer cancel()` とありますが、このようにしないとリソースリークするので context 使うときはこう書くのがパターンです。


さて、以下のプログラムですが、返ってくるデータが小さいうちは問題なく動きますが、大きなデータになると `resp.Body` の読み込みで必ずエラーが返るようになります。

<!-- more -->

```go
func doRequest(ctx context.Context, ...) *http.Response {
    ctx, cancel := context.WithTimeout(ctx, 5 * time.Second)
    defer cancel()

    req := http.NewRequest("GET", "http://...", nil)
    req = req.WithContext(ctx)

    resp, err := httpClient.Do(req)
    if err != nil {
        panic(err)
    }
    return resp
}

func main() {
    resp := doRequest(context.Background())
    defer resp.Body.Close()

    data, err := ioutil.ReadAll(resp.Body)
    if err != nil {
        panic(err)
    }
    
    fmt.Println(string(data))
}
```

`doRequest` から帰る時点で cancel されてしまっているため、その後の resp.Body からの読み込みが失敗するわけです。が、データが小さいうちは特にエラーにならずに成功してしまうため、気づきにくい罠です。

データが小さいうちは成功してしまう理由は、http クライアント内部で、レスポンスのヘッダを解析する時点で body のデータも読み込んで内部的にバッファしているためです。body が小さいうちはヘッダ解析処理時点ですべて読まれているため、cancel されても問題ないと。
