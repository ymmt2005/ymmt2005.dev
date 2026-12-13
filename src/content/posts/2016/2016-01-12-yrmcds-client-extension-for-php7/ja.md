---
title: PHP7 で yrmcds クライアントの拡張を動くようにした
slug: yrmcds-client-extension-for-php7
publishedAt: "2016-01-12T15:57:18+09:00"
topics: []
summary: PHP のメジャーバージョンである PHP7 がリリースされました。性能向上のために内部構造が大きく変わったので、PHP5 向けの拡張モジュールは大幅な書き直しが必要です。しかも内部 API の公式解説はほとんどない。先人の資料を頼りに、yrmcds クライアントの拡張 php-yrmcds を PHP7 に対応させたときの手順と、作業を通じて感じたことの雑なメモです。
---
先日 PHP のメジャーバージョンである [PHP7][] がリリースされました。
性能向上のために内部構造が大きく変更されているため、PHP5 向けの拡張モジュールは大幅に書き直しが必要です。

拡張モジュールを開発したことがある人はご存知の通り、PHP の内部 API は公式の解説がほとんどありません。
必然、先人の資料や本体のコードを読み漁ってなんとかするわけで、以下の資料を大いに参考にいたしました。

<!-- more -->

* [Upgrading PHP extensions from PHP5 to NG](https://wiki.php.net/phpng-upgrading)  
    公式のポーティング資料。これを読まないと始まらない。
* [SWFEditor の PHP7 対応](https://speakerdeck.com/yoya/php7-swfed)  
    [@yoya](https://twitter.com/yoya) 氏の詳細な対応資料。一番のポイントは PHP7 用コードを PHP5 と分ける点。
* [PHP5とPHP7の違い（extension編）](http://qiita.com/hnw/items/d615e0d4122f247d4c75)  
    [@hnw](https://twitter.com/hnw) 氏による資料。`TSRMLS_*` マクロが不要になった、など。
* [PHP: internals:engine:objects](https://wiki.php.net/internals/engine/objects)  
    カスタムクラスを作成する方法。PHP7 と直接関係はないが、PHP7 対応のついでにオブジェクトの実装方法を変えたので参照した。

実際の対応については、以下のようにしました。

1. PHP5 と PHP7 でソースコードを分ける  
    [Divide source code for PHP5 and 7. · cybozu/php-yrmcds@353f917 · GitHub](https://github.com/cybozu/php-yrmcds/commit/353f9176271b742fc7921872b93e3396542fd73f)  
    `config.m4` で PHP のバージョンを検出して、PHP5 と PHP7 で別のソースコードをコンパイルするように。
2. 変更されたと明記されている API をちまちま直す  
    [`TSRMLS_*` マクロの削除](https://github.com/cybozu/php-yrmcds/commit/84b85489b0b1759a6559c91aa9fa6f3be4c4c51b)や[文字列長の型を `int` から `size_t` に修正](https://github.com/cybozu/php-yrmcds/commit/e02657252cc1ca9ffe888cb3ce3f0e68e1ecd889)するなど。
3. クラスとリソースの実装を大幅に変更する  
    [リソースをやめてオブジェクト内部にソケットを保持するように変更](https://github.com/cybozu/php-yrmcds/commit/72e663c5eff22d9854910b08472a582bc20d0d8b)するなど。
4. `ZEND_TSRMLS_CACHE_*` マクロを追加  
    `ext_skel` の生成するスケルトンコードに追加されていたので、[PHP7 のソースコードに追加](https://github.com/cybozu/php-yrmcds/commit/fa265e897f2fae315c8106ecba7fabf769127725)。
5. コンパイルして、ほかに必要な API 変更がないか見てみる  
    ここまでの修正が済んでいれば、あと必要な変更はほんの少しだけではないかと思います。  
    私の場合、`zend_register_internal_class_ex` の第三引数が PHP7 では不要になっていた、くらいでした。
6. `make test` でテストを通す  
    もちろん PHP5 と PHP7 の両方で試します。  
    実はこれまで `*.phpt` の形式にしていなかったのですが、いい機会なので[大幅にテストを足しました](https://github.com/cybozu/php-yrmcds/commit/fb1d78019f40fd1aa3b677e544f6cb45234bd16a)。

PHP5 と PHP7 でソースコードを分けるか否か迷うかもしれませんが、もし拡張が内部クラスやリソース、あるいはハッシュテーブルの API を利用している場合、変更が大きすぎるので分けたほうが良いと思います。

最後に感想ですが、PHP7 の内部 API はすごく洗練されたのが作業を通じて理解できました。
PHP5 からのポーティングは大変面倒ですが、PHP7 向けに拡張を書くのはこれまでよりずっと合理的で理解しやすくなっていると思います。

雑なメモですが、どなたかのお役に立てば。

[PHP7]: http://www.php.net/archive/2015.php#id2015-12-03-1
