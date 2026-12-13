---
title: C++チップス
slug: cpp-tips
publishedAt: "2012-01-19T17:35:04+09:00"
topics: []
summary: 最近 120 年ぶりに C++ を書くことになり、もだーんとは何かという禅問答を繰り返しました。C ではなく C++ を使う理由の 99.999% は何か。STL だけでは足りないとき、どのライブラリを使うか。Java 脳がハマりがちな初期化やリソース解放の落とし穴は何か。久しぶりの人がつまずくポイントを、その記録として公開します。
---
<p>最近 120 年ぶりに C++ を書くことにしたので、もだーんとは何かという禅問答を繰り返した記録を公開。</p>
<h1>C++ のススメ</h1>
<p>なぜ C ではなく C++ を使うのか。その理由の 99.999% は std::string にある。<br />char* は忘れるんだ！ std::string を使うだけで&darr;のように幸せになれる！</p>
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_906582" class="syntaxhighlighter nogutter  cpp ie">
<div class="toolbar">&nbsp;</div>
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp keyword bold">void</code> <code class="cpp plain">f(</code><code class="cpp keyword bold">const</code> <code class="cpp plain">std::string&amp; s) { </code></div>
<div class="line number2 index1 alt1"><code class="cpp spaces"> </code><code class="cpp plain">g(</code><code class="cpp string">"hoge "</code><code class="cpp plain">+s); </code></div>
<div class="line number3 index2 alt2"><code class="cpp plain">}</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
<p>C ならこんな感じになるところだ。</p>
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_610601" class="syntaxhighlighter nogutter  c ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="c keyword bold">void</code> <code class="c plain">f(</code><code class="c keyword bold">const</code> <code class="c color1 bold">char</code><code class="c plain">* s) { </code></div>
<div class="line number2 index1 alt1"><code class="c spaces"> </code><code class="c color1 bold">char</code> <code class="c plain">buf[256]; </code></div>
<div class="line number3 index2 alt2"><code class="c spaces"> </code><code class="c functions bold">sprintf</code><code class="c plain">(buf, </code><code class="c string">"hoge %s"</code><code class="c plain">, s); </code></div>
<div class="line number4 index3 alt1"><code class="c spaces"> </code><code class="c plain">g(buf); </code></div>
<div class="line number5 index4 alt2"><code class="c plain">}</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
<h2><a name="C%2B%2B%E3%83%A1%E3%83%A2-%E3%83%A9%E3%82%A4%E3%83%96%E3%83%A9%E3%83%AA"></a>ライブラリ</h2>
<p>STL は機能リッチとはとても言えないので、ちょっとなにかやりたいことがあるとライブラリをまず探すという面倒なことになる。まあ主要なところをいくつかまとめておく。</p>
<div class="table-wrap">
<table class="confluenceTable">
<tbody>
<tr><th class="confluenceTh">用途</th><th class="confluenceTh">名称</th><th class="confluenceTh">URL</th><th class="confluenceTh">コメント</th></tr>
<tr>
<td class="confluenceTd">広範</td>
<td class="confluenceTd">Boost</td>
<td class="confluenceTd"><a class="external-link" href="http://www.boost.org/" rel="nofollow">http://www.boost.org/</a></td>
<td class="confluenceTd">事実上標準的な地位にある。機能はとても豊富。でもテンプレートメタプログラミングを駆使しているのでコンパイルが<span style="color: #cc0000;"><strong>とても</strong></span>遅い。私は好きじゃない。</td>
</tr>
<tr>
<td class="confluenceTd">広範</td>
<td class="confluenceTd">POCO</td>
<td class="confluenceTd"><a class="external-link" href="http://pocoproject.org/" rel="nofollow">http://pocoproject.org/</a></td>
<td class="confluenceTd"><span style="color: #333333; font-family: Arial, Helvetica, FreeSans, sans-serif; font-size: 110%; line-height: 17px; text-align: left;">MySQL ライブラリ等を備えていて boost よりも実用的アプリに向く。ネットワークアプリを作るのにとても便利。激しくお勧め。</span></td>
</tr>
<tr>
<td class="confluenceTd">マルチスレッド</td>
<td class="confluenceTd">TinyThread++</td>
<td class="confluenceTd"><a class="external-link" href="http://tinythread.sourceforge.net/" rel="nofollow">http://tinythread.sourceforge.net/</a></td>
<td class="confluenceTd">ミニマリスト。生スレッドの 100 倍はマシ。</td>
</tr>
<tr>
<td class="confluenceTd">JSON</td>
<td class="confluenceTd">picojson</td>
<td class="confluenceTd"><a class="external-link" href="https://github.com/kazuho/picojson" rel="nofollow">https://github.com/kazuho/picojson</a></td>
<td class="confluenceTd"><a href="https://twitter.com/kazuho">@kazuho</a> 作。お勧め。</td>
</tr>
</tbody>
</table>
</div>
<h2><a name="C%2B%2B%E3%83%A1%E3%83%A2-Tips"></a>Tips</h2>
<ul>
<li>初期化子<br />メンバー変数の定義順（出現順）に初期化子も並べる必要がある。正確には、初期化子がどういう順序で書かれていようとも定義順に初期化がなされるので、初期化子の順番に初期化がされると思うととんでもない不具合になる。コンパイラで -Wall とかしておけば警告してくれる。</li>
</ul>
<ul>
<li>クラスメンバの初期化<br />primitive はスタックオブジェクトだと 0 初期化されない。ので、必ず初期化子で初期化する。オブジェクトはデフォルトコンストラクタ呼んでくれるので初期化子で明示的に初期化する必要は普通はない。</li>
</ul>
<ul>
<li>Javaのようにオーバーロードしたコンストラクタを参照したい<br />できません。コンストラクタは初期化だけすればよろしい。以上。</li>
</ul>
<ul>
<li>finally ないの？<br /><span style="color: #cc0000;"><strong><span style="font-size: 180%;">この Java 脳め！</span></strong></span><br />C++ はスタックオブジェクトはスコープを外れるとデストラクタを必ず呼んでくれるので、それを使えばリソースを確実に解放できる。auto_ptr などはそれを利用している。RAIIという。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_696757" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp keyword bold">void</code> <code class="cpp plain">f() { </code></div>
<div class="line number2 index1 alt1"><code class="cpp spaces"> </code><code class="cpp plain">std::auto_ptr&lt;T&gt; t(</code><code class="cpp keyword bold">new</code> <code class="cpp plain">T(...)); </code></div>
<div class="line number3 index2 alt2"><code class="cpp spaces"> </code><code class="cpp plain">... </code><code class="cpp keyword bold">do</code> <code class="cpp plain">anything ... </code></div>
<div class="line number4 index3 alt1"><code class="cpp spaces"> </code><code class="cpp comments">// no need for delete t </code></div>
<div class="line number5 index4 alt2"><code class="cpp plain">}</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
</li>
</ul>
<ul>
<li>RAII<br />Q. RAII はいいんだが、配列とかどう RAII するの?<br />A. auto_ptr は配列には使えないので、vector でやる。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_436125" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp plain">std::vector&lt;</code><code class="cpp color1 bold">char</code><code class="cpp plain">&gt; v(SIZE); </code></div>
<div class="line number2 index1 alt1"><code class="cpp color1 bold">char</code><code class="cpp plain">* buf = &amp;(v[0]);</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
</li>
</ul>
<ul>
<li>例外安全<br />new するな。以下のように auto_ptr と vector を使う。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_19450" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp keyword bold">class</code> <code class="cpp plain">C { </code></div>
<div class="line number2 index1 alt1"><code class="cpp spaces"> </code><code class="cpp plain">C(...): m_object(</code><code class="cpp keyword bold">new</code> <code class="cpp plain">T(...)), m_array(SIZE) {} </code></div>
<div class="line number3 index2 alt2"><code class="cpp spaces"> </code><code class="cpp plain">std::auto_ptr&lt;T&gt; m_object; </code></div>
<div class="line number4 index3 alt1"><code class="cpp spaces"> </code><code class="cpp plain">std::vector&lt;T&gt; m_array; </code></div>
<div class="line number5 index4 alt2"><code class="cpp plain">};</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
</li>
</ul>
<ul>
<li>例外<br />stdexcept に基本的なのはある。<br />なげるときはスタックオブジェクトでいい。処理系が例外オブジェクトにコピーしてくれる。<br />なので、コピー可能なオブジェクトである必要がある。catch するときはそのコピーを参照で受け取る。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_828946" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp preprocessor">#include &lt;stdexcept&gt; </code></div>
<div class="line number2 index1 alt1">&nbsp;</div>
<div class="line number3 index2 alt2"><code class="cpp keyword bold">class</code> <code class="cpp plain">MyException: </code><code class="cpp keyword bold">public</code> <code class="cpp plain">std::runtime_error { ... }; </code></div>
<div class="line number4 index3 alt1"><code class="cpp keyword bold">try</code> <code class="cpp plain">{ </code></div>
<div class="line number5 index4 alt2"><code class="cpp spaces"> </code><code class="cpp keyword bold">throw</code> <code class="cpp plain">MyException(</code><code class="cpp string">"error"</code><code class="cpp plain">); </code></div>
<div class="line number6 index5 alt1"><code class="cpp plain">} </code><code class="cpp keyword bold">catch</code><code class="cpp plain">( </code><code class="cpp keyword bold">const</code> <code class="cpp plain">MyException&amp; e ) { </code></div>
<div class="line number7 index6 alt2"><code class="cpp spaces"> </code><code class="cpp plain">... </code></div>
<div class="line number8 index7 alt1"><code class="cpp plain">}</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
</li>
</ul>
<ul>
<li>例外は投げ捨てる漢へ<br />バックトレース出力を追加すると幸せ。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_871411" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp plain">std::terminate_handler orig_handler = 0; </code></div>
<div class="line number2 index1 alt1"><code class="cpp keyword bold">const</code> <code class="cpp color1 bold">int</code> <code class="cpp plain">MAX_BACKTRACE = 100; </code></div>
<div class="line number3 index2 alt2"><code class="cpp keyword bold">void</code> <code class="cpp plain">my_terminate() { </code></div>
<div class="line number4 index3 alt1"><code class="cpp spaces"> </code><code class="cpp plain">std::cerr &lt;&lt; </code><code class="cpp string">"Backtrace:"</code> <code class="cpp plain">&lt;&lt; std::endl; </code></div>
<div class="line number5 index4 alt2"><code class="cpp spaces"> </code><code class="cpp keyword bold">void</code><code class="cpp plain">* bt[MAX_BACKTRACE]; </code></div>
<div class="line number6 index5 alt1"><code class="cpp spaces"> </code><code class="cpp color1 bold">int</code> <code class="cpp plain">bt_num = backtrace(bt, MAX_BACKTRACE); </code></div>
<div class="line number7 index6 alt2"><code class="cpp spaces"> </code><code class="cpp plain">backtrace_symbols_fd(bt, bt_num, 2); </code></div>
<div class="line number8 index7 alt1"><code class="cpp spaces"> </code><code class="cpp plain">std::cerr &lt;&lt; std::endl; </code></div>
<div class="line number9 index8 alt2"><code class="cpp spaces"> </code><code class="cpp keyword bold">if</code><code class="cpp plain">( orig_handler ) orig_handler(); </code></div>
<div class="line number10 index9 alt1"><code class="cpp spaces"> </code><code class="cpp functions bold">abort</code><code class="cpp plain">(); </code></div>
<div class="line number11 index10 alt2"><code class="cpp plain">} </code></div>
<div class="line number12 index11 alt1">&nbsp;</div>
<div class="line number13 index12 alt2"><code class="cpp color1 bold">int</code> <code class="cpp plain">main(</code><code class="cpp color1 bold">int</code> <code class="cpp plain">argc, </code><code class="cpp color1 bold">char</code><code class="cpp plain">** argv) { </code></div>
<div class="line number14 index13 alt1"><code class="cpp spaces"> </code><code class="cpp plain">orig_handler = std::set_terminate(my_terminate); </code></div>
<div class="line number15 index14 alt2"><code class="cpp spaces"> </code><code class="cpp keyword bold">throw</code> <code class="cpp plain">std::runtime_error(</code><code class="cpp string">"Failed to open "</code><code class="cpp plain">+argv[0]); </code></div>
<div class="line number16 index15 alt1"><code class="cpp spaces"> </code><code class="cpp keyword bold">return</code> <code class="cpp plain">0; </code></div>
<div class="line number17 index16 alt2"><code class="cpp plain">}</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
<p>実行例:</p>
<div class="preformatted panel" style="border-width: 1px;">
<div class="preformattedContent panelContent">
<pre>Backtrace:
./tbs[0x402b4f]
/usr/lib/libstdc++.so.6(+0xcad16)[0x7f040877cd16]
/usr/lib/libstdc++.so.6(+0xcad43)[0x7f040877cd43]
/usr/lib/libstdc++.so.6(+0xcae3e)[0x7f040877ce3e]
./tbs[0x40305e]
./tbs[0x402c35]
/lib/libc.so.6(__libc_start_main+0xfd)[0x7f0407eb3c4d]
./tbs[0x401c09]

terminate called after throwing an instance of 'std::runtime_error'
  what():  Failed to open /home/ymmt/eieie
Abort
</pre>
</div>
</div>
</li>
</ul>
<ul>
<li>ファイルローカルスコープ<br />static は時代遅れ。無名名前空間を使え。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_906211" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp keyword bold">namespace</code> <code class="cpp plain">{ </code></div>
<div class="line number2 index1 alt1"><code class="cpp spaces"> </code><code class="cpp color1 bold">int</code> <code class="cpp plain">local = 3; </code></div>
<div class="line number3 index2 alt2"><code class="cpp plain">}</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
</li>
</ul>
<ul>
<li>const ってヘッダに書けるの？<br />const 変数は既定でコンパイル単位ローカル。なので書ける。</li>
</ul>
<ul>
<li>デフォルトコンストラクタのオブジェクトを作る<br />以下のコードはダメ。関数になってしまうので。
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_6511" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp plain">Object o();</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
<p>正しくはこう。</p>
<div class="code panel" style="border-width: 1px;">
<div class="codeContent panelContent">
<div>
<div id="highlighter_589004" class="syntaxhighlighter nogutter  cpp ie">
<table border="0" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td class="code">
<div class="container" title="Hint: double-click to select code">
<div class="line number1 index0 alt2"><code class="cpp plain">Object o;</code></div>
</div>
</td>
</tr>
</tbody>
</table>
</div>
</div>
</div>
</div>
</li>
</ul>
