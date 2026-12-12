---
title: " 手軽に Go スクリプトを実行する"
slug: running-go-scripts-easily
publishedAt: "2015-04-14T09:12:07+09:00"
topics: []
summary: Linux の binfmt_misc を使い、Go のソースファイルをシェルスクリプトや Python と同じように実行ビットを立てるだけで実行できるようにする小ネタです。go run を呼ぶスクリプトを用意し、Debian や Ubuntu では update-binfmts で登録する手順を紹介します。
---
Linux 限定ですが、[binfmt_misc](http://en.wikipedia.org/wiki/Binfmt_misc) を使えば shell script や Python と同じように実行ビットを立てるだけで実行できるようになります。

1. 以下のスクリプトを `/usr/local/bin/gorun` とでもして保存

    <pre>
    #!/bin/sh
    exec go run "$@"</pre>

2. Debian/Ubuntu なら `update-binfmts` があるので以下を実行  

    ```
    sudo update-binfmts --install go /usr/local/bin/gorun --extension go
    ```

3. Go スクリプトに実行ビットを立てる  

    ```
    chmod a+x hello.go
    ```

4. `hello.go` が直接実行できるようになる  

    <pre>
    $ ./hello.go
    Hello World!</pre>

小ネタで頻出と思いますけど。
