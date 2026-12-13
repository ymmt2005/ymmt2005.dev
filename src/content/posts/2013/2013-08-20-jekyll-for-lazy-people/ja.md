---
title: ずぼらな人のための Jekyll 入門
slug: jekyll-for-lazy-people
publishedAt: "2013-08-20T17:40:09+09:00"
topics: []
summary: ブログを作るだけなら、はてなブログでも Blogger でもいい。なのに、なぜわざわざ手間をかけて Jekyll を使うのか。広告がない、なんでも置ける、手元で Markdown を書いてプレビューできる、といった利点があるからです。綺麗なスタイルを当てる方法や、お勧めの設定も紹介します。もう知っている人には得るものがない、ずぼらな人のための Jekyll 入門です。
---
毎日暑いですね。私はようやく明日から夏休みです。

さて。今日は [Jekyll][jekyll] で Web サイトやブログを作る話です。  
俺もう知っているって人は、特に得られる情報ないと思います。<span style="font-size: 150%">ずぼら入門</span>なんで。

<!-- more -->

Jekyll は Ruby でできたツールで、CSS や HTML のテンプレートから静的にページを生成してくれます。  
[GitHub Pages][pages] のエンジンとして使われており、以下のようなサイトが Jekyll で動作しています。

* [Cybozu Open Source][cybozuoss]
* [Onion Inc.'s Tech Blob][onioninc]
* [@banyan's blog][banyan]

いまどきブログサイト作るだけなら、たとえばこのはてなブログでもいいし、Blogger でもいいし選択肢はたくさんあります。
なぜ手間をかけて Jekyll というツールを使いたいかと言えば、以下の利点があるからです。

1. 任意のコンテンツを置ける

    スタティックコンテンツを置くだけなので、なんでも置くことができます。  
    例えば [Doxygen][] で生成したドキュメントを置くこともできるので、API マニュアルの公開に便利です。

2. 広告がない

    無料ブログホスティングサービスは通常広告がついてきますが、GitHub Pages なら広告がつきません。
    静的ファイルなので、Amazon S3 でホストすることもできます。

3. 手元で編集してプレビューできる

    編集は [Markdown][] でテキストファイルを作るだけ。  
    プレビューは `jekyll serve` や `rake preview` と打つだけです。

難点があるとしたら、Jekyll 単体では綺麗なスタイルがあたった Web サイトにはならないことです。
でも大丈夫、色々な人がオープンソースとして Jekyll のテーマを公開してくれています。

有名どころとしては [Jekyll Bootstrap][jboot] や [Octopress][] がありますが、ちょっと古かったりテーマが少ないようなので、新しめのテーマを検索するのがお勧めです。

<span style="font-size: 200%">「Jekyll theme github -bootstrap」</span>

というキーワードで検索すると[たくさん出てくる](https://www.google.com/search?q=jekyll+theme+github+-bootstrap)と思います。

あとは書いてある通りの手順でセットアップするだけなんですが、一つお勧めの設定を紹介しておきます。

Markdown のレンダリングエンジンが選べるようになっているのですが、機能が豊富な [redcarpet][] を使いましょう。
`_config.yml` に以下のように記述してください。

```
markdown: redcarpet 
redcarpet: 
    extensions: ["no_intra_emphasis", "fenced_code_blocks", "autolink", 
                 "tables", "with_toc_data"] 
```

あと `gem install redcarpet` も必要かも。gem もないって人はそこから。

```shell
$ sudo apt-get install ruby1.9.1
$ sudo gem install jekyll redcarpet
```

これで GitHub Flavored Markdown のようにコードブロックやテーブルを記法で書くことができるようになります。

以上、Ruby も HTML も CSS も知らなくても、きれいな Web サイトを作るずぼらな方法でした。

[jekyll]: http://jekyllrb.com/
[pages]: http://pages.github.com/
[cybozuoss]: http://cybozu.github.io/
[onioninc]: http://theonion.github.io/
[banyan]: http://banyan.me/2013/05/26/1/
[Doxygen]: http://www.doxygen.org/
[Markdown]: http://ja.wikipedia.org/wiki/Markdown
[jboot]: http://jekyllbootstrap.com/
[octopress]: http://octopress.org/
[redcarpet]: https://github.com/vmg/redcarpet
