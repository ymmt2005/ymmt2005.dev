---
title: サーバーのコンソールはブランキングしちゃいけません
slug: do-not-blank-server-consoles
publishedAt: "2014-07-09T09:04:18+09:00"
topics: []
summary: サーバーのコンソールは、ブランキングしちゃいけません。理由は、書くのが面倒なのでお察しください。ところが Ubuntu Server は、サーバー向けなのにそのままだとコンソールがブランクしてしまうんです。個人的には Ubuntu の最悪なところだと思ってます。ファイルを一つ作るだけで幸せになれる方法を紹介します。
---
理由はお察しください（書くのめんどい）。

Ubuntu Server はサーバー向けであるのにそのままだとコンソールがブランクしてしまいます。
個人的に Ubuntu の最悪なところだと思ってます。

`/etc/init/console-noblank.conf` を以下の内容で作成すると幸せになれるでしょう。

```
description "Disable console blanking"

# plymouth initializes the console when it stops, so start after it.
start on stopped plymouth

task

script
    setterm -term linux -blank poke </dev/console >/dev/console
    setterm -term linux -blank 0 -powersave off -powerdown 0 </dev/console >/dev/console
end script
```
