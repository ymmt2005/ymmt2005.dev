---
title: 先頭行だけ grep してファイル名を表示したい
slug: grep-first-lines-and-show-file-names
publishedAt: "2015-05-12T20:06:23+09:00"
topics: []
summary: "/usr/local/bin にある #!/usr/bin/python3 なスクリプトを見つけたい。ファイルの中身全体じゃなくて先頭行だけを見て、マッチしたファイル名を表示したい。そんな場面で使えるワンライナーです。先頭の 1 行だけでなく、任意の行数を検査する方法も追記しました。grep といいつつ awk なタイトル詐欺なのはご容赦を。"
---
/usr/local/bin にある `#!/usr/bin/python3` をみつけたい、場面です。

こんな感じ。

    find /usr/local/bin -type file | xargs awk '/python3/ {print FILENAME} {nextfile}'

１行目だけ検査したらさっさと `nextfile` で次に移るので OK というわけ。

>**nextfile**              Stop  processing the current input file.  The next input record read comes from the next
>                      input file.  FILENAME and ARGIND are updated, FNR is reset to 1, and  processing  starts
>                      over with the first pattern in the AWK program. If the end of the input data is reached,
>                      the END block(s), if any, are executed.

**追記**

`FNR` (行番号)を if で判定して `nextfile` することで、任意の行数を処理できます。  
あと、grep といいつつ awk なタイトル詐欺ですみません。
