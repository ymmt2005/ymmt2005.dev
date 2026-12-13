---
title: PERC9 H730 RAIDコントローラーで Non-RAID Disk を扱う
slug: non-raid-disks-on-perc9-h730
publishedAt: "2015-03-17T22:42:40+09:00"
topics: []
summary: Dell 13 世代機の RAID コントローラー（PERC9、H730）には、一部の HDD を RAID にしながら残りを OS にそのまま使わせる Non-RAID Disk の機能があります。ZFS や Btrfs にうってつけなので評価しようとしたのですが、マニュアル通りに操作しても肝心の設定がさっぱり出てこない。そんな方のための、（誰かの）お役立ちメモです。
---
（誰かの）お役立ちメモ。

Dell 13世代機の RAID コントローラーには pass through モード、またの名を Non-RAID Disk に設定する機能があります。
PERC9 とか H730 とかいう世代のものです。(←検索キーワード)

一部の HDD を RAID （たとえば RAID1）にしながら、残りの HDD を OS にそのまま使用させられる機能で、たとえば ZFS や Btrfs のように HDD を自力で RAID として取り扱えるモダンなファイルシステムにうってつけです。

<!-- more -->

当方でも評価してみようと思って[マニュアル](http://www.dell.com/support/Manuals/us/en/19/Topic/poweredge-rc-h730p/PERC9UGPublication-v2/en-us/GUID-811600B8-65F5-41F7-9B8D-7AB3E3982B14)通りに操作したのですが、肝心の Non-RAID にする設定がさっぱり出てこないのです。

結論からいうと、一度 RAID コントローラーをファクトリーリセットしたら、ダイアログが出現するようになりました。

![](http://cdn-ak.f.st-hatena.com/images/fotolife/y/ymmt2005/20150317/20150317224919.jpg)

↓"Convert to Non-RAID Disk" がありますね。
![](http://cdn-ak.f.st-hatena.com/images/fotolife/y/ymmt2005/20150317/20150317224933.jpg)

結構、工場出荷設定じゃない状態で入荷されるんですよね。。
