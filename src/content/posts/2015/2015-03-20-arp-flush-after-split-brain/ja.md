---
title: スプリットブレインが起きたら ARP フラッシュが必要になった
slug: arp-flush-after-split-brain
publishedAt: "2015-03-20T13:25:48+09:00"
topics: []
summary: keepalived はその仕組み上、ネットワーク分断時にマスターが二つ以上できます。分断が解消すれば、マスターは一つに収束して問題なし。そのはずでした。ところが先日、ある Linux サーバーだけが、スイッチの仮想 IP と通信できなくなったのです。調べてわかった原因と、しかたなく入れた対策を、誰かの役に立てばと紹介します。
---
これまた誰かの役に立てばということで。

keepalived （VRRP）はその仕組み上、ネットワーク分断時にマスターが二つ以上できます。俗にいう、[スプリットブレイン](http://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%97%E3%83%AA%E3%83%83%E3%83%88%E3%83%96%E3%83%AC%E3%82%A4%E3%83%B3%E3%82%B7%E3%83%B3%E3%83%89%E3%83%AD%E3%83%BC%E3%83%A0)というやつです。

ネットワーク分断が解消したのち、マスターは一つに収束します。ネットワークスイッチの類であれば大概の場合これで問題はありません。ええ、問題はないはずでした。

<!-- more -->

ところが先日、ネットワーク分断解消後にある Linux サーバーからスイッチの仮想IP(VIP)への通信ができなくなる現象が発生しました。原因を調べたところ、VIP を現在持っているスイッチの MAC アドレスではなく、バックアップスイッチ側の MAC アドレスが ARP キャッシュに載っていたためでした。

以下のような経緯で障害になったものと思われます。

1. スプリットブレイン中、複数のマスターから VIP の ARP キャッシュを更新するため[Gratuitous ARP](http://ja.wikipedia.org/wiki/Gratuitous_ARP) が投げられる
2. スプリットブレイン解消後、**keepalived は Gratuitous ARP を投げることなく収束する**
3. Linux サーバーの一部は、マスターでなくなったスイッチの MAC アドレスを ARP キャッシュに保持したままになる
4. そのサーバーはずっと VIP と通信をし続けているため、ARP キャッシュエントリが破棄されない

４の挙動については、http://linux-ip.net/html/ether-arp.html に以下のように記述されていました。

    Entries in the ARP cache are periodically and automatically verified UNLESS CONTINUALLY USED.

しかたないので、VIP とずっと通信をするサーバーについては定期的に ARP キャッシュを破棄するよう cron を仕込みました。同時刻に一斉に破棄しないよう、[shuf](http://linux.die.net/man/1/shuf) でランダム化してあります。

```
*/5 * * * * root sleep $(shuf -i 1-60 -n 1); /sbin/ip neigh flush all
```

いろいろありますわー。

----

追記: @kazuho さんから、以下いただきました。

<blockquote class="twitter-tweet" lang="ja"><p>garp_master_refresh設定する方が良い？ / “スプリットブレインが起きたら <a class="keyword" href="http://d.hatena.ne.jp/keyword/ARP">ARP</a> フラッシュが必要になった - はざまブログ” <a href="http://t.co/8aOjJaYurH">http://t.co/8aOjJaYurH</a></p>&mdash; Kazuho Oku (@kazuho) <a href="https://twitter.com/kazuho/status/578775770186661888">2015, 3月 20</a></blockquote>

