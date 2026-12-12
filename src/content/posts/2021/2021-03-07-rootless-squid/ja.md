---
title: root 権限がいらない Squid Docker イメージを作った
slug: rootless-squid
publishedAt: "2021-03-07T23:43:54+09:00"
topics: []
summary: Web proxy の定番である Squid をコンテナで動かすための、root 権限が不要な Docker イメージを作った紹介です。既存の Squid 用 Dockerfile は root 権限が必要なものが多かったため自作し、GitHub の ymmt2005/squid-container で公開しました。
---
[Squid](http://www.squid-cache.org/) と言えば Web proxy のド定番なわけでコンテナ化して走らせたいことも多いでしょう。

巷に転がっている Squid 用の Dockerfile は root 権限が必要なものが多く root 権限が不要なものが見当たらなかったので作ってみました。
以下に置いてあるのでご活用ください。

[ymmt2005/squid-container](https://github.com/ymmt2005/squid-container)
