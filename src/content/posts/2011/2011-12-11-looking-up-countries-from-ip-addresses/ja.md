---
title: IPアドレスから国を引いてみる
slug: looking-up-countries-from-ip-addresses
publishedAt: "2011-12-11T23:39:31+09:00"
updatedAt: "2011-12-12T08:39:31+09:00"
topics: []
summary: IP アドレスから国や地域を調べる Web API は色々ありますが、手元にデータベースが欲しくなりました。教えてもらったデータは重複するエントリーがあったり、サイボウズ本社の IP が別の国になっていたりして諦めることに。では、データはどこから持ってきて、どう持てば小さく引けるのか。1～2 時間で作ってみたら簡単すぎて、こんなのでいいのか逆に不安になった、という顛末です。
---
<p>IPアドレスから国や地域を調べる Web API は色々ありますね。<br />手元にIPアドレスから国を引くデータベースが欲しくなったので作ってみたのですが、<br />こんなのでいいのかどうか自信がないので公開してみます。</p>
<p>☆元データ</p>
<p>hostip.info で<a href="http://www.hostip.info/dl/index.html">公開しているデータ</a>があるよと某氏に教えてもらったのでまず試してみました。あるにはあるんですが、データベースに重複するエントリーがあったり（同じサブネットで国や地域が違うとか）、致命的だったのはサイボウズ本社のIPが別の国になっていたりとかで諦めました。</p>
<p>で、国レベルでいいなら <a href="http://ja.wikipedia.org/wiki/%E5%9C%B0%E5%9F%9F%E3%82%A4%E3%83%B3%E3%82%BF%E3%83%BC%E3%83%8D%E3%83%83%E3%83%88%E3%83%AC%E3%82%B8%E3%82%B9%E3%83%88%E3%83%AA">RIR</a> (地域インターネットレジストリ) から公開されている delegation&nbsp;情報で十分じゃないかなと考えて、そちらをダウンロードしてみました。例えば APNIC なら<a href="http://ftp.apnic.net/stats/apnic/delegated-apnic-latest">ここ</a>にあります。</p>
<p>☆データベース設計</p>
<p>IPアドレスはサブネット単位で管理されているので、IPアドレス全部を逆引きできるようにする必要はありません。B-tree なデータベースであれば対象となるIPアドレスより小さい最近接アドレスの国情報を調べればOK。SQLでいうとこんな感じ。</p>
<p>CREATE TABLE IF NOT EXISTS ip2country (<br />&nbsp; ip INT UNSIGNED PRIMARY KEY,<br />&nbsp; country CHAR(2) NOT NULL<br />);</p>
<p>ip カラムにはMySQL なら&nbsp;<a href="http://dev.mysql.com/doc/refman/5.5/en/miscellaneous-functions.html#function_inet-aton">INET_ATON</a> 関数で数値に変換したアドレスを入れます。１レコードにつきこれなら 4 + 2 = 6 バイトですね。</p>
<p>☆コンパクション</p>
<p>実際のサブネット割り当てを眺めると、US や JP には相当な範囲で連続して割り当てられています。上記のデータベース設計では連続する同じ国のレコードは一番小さなサブネットひとつあれば済みます。</p>
<p>というわけで、delegation 情報から抜き出したサブネットのアドレスをソートして、同じ国コードが連続するときは一番小さなサブネットしか出力しないことにすると、データベースのサイズを小さくできます。SQLのファイルサイズで 1MB 強にできました。</p>
<p>☆完成</p>
<p>というわけで、できたのでひとつ調べてみます。前述の hostip.info のダウンロードサイトのひとつ、ドイツのサイトを試してみました。</p>
<p>$&nbsp;nslookup hostip.consolut.com<br />Name: &nbsp; hostip.consolut.com<br />Address: 188.40.49.10</p>
<p>mysql&gt; select INET_NTOA(ip), country FROM ip2country WHERE ip &lt; INET_ATON("188.40.49.10") ORDER BY ip DESC LIMIT 1;<br />+---------------+---------+<br />| INET_NTOA(ip) | country |<br />+---------------+---------+<br />| 188.40.0.0 &nbsp; &nbsp;| DE &nbsp; &nbsp; &nbsp;|<br />+---------------+---------+<br />1 row in set (0.00 sec)</p>
<p>うまく引けたようです。</p>
<p>☆ソース</p>
<p>delegation 情報を処理するスクリプト貼っとこうかと思ったんですが、はてなブログにファイルを貼る方法がわかりませんので、省略。まあごく簡単なものなのでお察しくださいということで。</p>
<p>作るのに１～２時間程度だったんですが、簡単すぎたのでもっとまともなデータソースを使わないと精度でないんじゃないかと不安です。突っ込みあれば @ymmt2005 までお願いします。</p>
