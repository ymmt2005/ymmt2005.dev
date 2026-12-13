---
title: Windows の Path をコマンドラインから設定する
slug: setting-windows-path-from-command-line
publishedAt: "2016-09-06T17:38:24+09:00"
topics: []
summary: GUI が諸事情で使えないけれど、Windows の Path に C:\Go\bin を追加したい。ユーザーごとではなく、マシン全体の Path に入れたい。そんなときに、コマンドラインから設定する方法のメモです。管理者権限の PowerShell で一行入力して、コマンドプロンプトで確かめるだけ。同じ状況の方はどうぞ。
---
メモです。C:\Go\bin にパスを通したいとして、以下のようにするとマシン全体の Path に追加できます。

1. PowerShell を管理者権限で起動する
2. 以下を文字通りに入力する

    `[Environment]::SetEnvironmentVariable("Path", $env:Path+";C:\Go\bin", "Machine")`

3. コマンドプロンプトを別途開いて `go` を打ってみる

GUI が諸事情で使えない人はどうぞ。
