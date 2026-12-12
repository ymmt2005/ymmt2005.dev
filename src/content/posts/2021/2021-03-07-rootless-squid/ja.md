---
title: root 権限がいらない Squid Docker イメージを作った
slug: rootless-squid
publishedAt: "2021-03-07T23:43:54+09:00"
topics: []
---
[Squid](http://www.squid-cache.org/) と言えば Web proxy のド定番なわけでコンテナ化して走らせたいことも多いでしょう。

巷に転がっている Squid 用の Dockerfile は root 権限が必要なものが多く root 権限が不要なものが見当たらなかったので作ってみました。
以下に置いてあるのでご活用ください。

[ymmt2005/squid-container](https://github.com/ymmt2005/squid-container)
