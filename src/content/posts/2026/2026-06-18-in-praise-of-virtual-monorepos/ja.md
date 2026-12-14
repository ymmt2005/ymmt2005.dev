---
title: Virtual monorepo のすゝめ
slug: in-praise-of-virtual-monorepos
publishedAt: "2026-06-18T23:01:20+09:00"
topics: [dev-environment]
lead: プロダクトの構成要素がたくさんの Git リポジトリに分かれていて、コーディングエージェントに全体の文脈を与えにくい。かといってモノリポ化はいばらの道。そんなあなたに、手軽で効果的な virtual monorepo パターンと、その実際の使い方を指南します。とてもシンプルなせいか採用事例をあまり見かけないので、枯れ木も山の賑わいと思って書きました。
---
**TL;DR** プロダクトの構成要素が多数の Git リポジトリに分かれているが、モノリポ化するのは大変。でもコーディングエージェントにはモノリポのほうが文脈与えやすくて、どうしよう。そんなあなたに virtual monorepo パターンと実際の使い方を指南します。

Claude Code をはじめとするコーディングエージェントを一切使わないというのは、今や難しいご時世かと思います。
私も多用していますが、その話はまた後日に。今回は身の回りでそれなりに流行している virtual monorepo というパターンを紹介します。

<!-- more -->

Virtual monorepo の初出はたぶん以下の記事だと思います。中身は後で解説しますがとてもシンプルで、それが故かあまり採用事例が公になっているのを見かけません。
手軽でかつ効果的なので、枯れ木も山の賑わいと思い、本記事を書いています。

[The “Virtual Monorepo” Pattern: How I Gave Claude Code Full-System Context Across 35 Repos](https://medium.com/devops-ai/the-virtual-monorepo-pattern-how-i-gave-claude-code-full-system-context-across-35-repos-43b310c97db8)

適用対象は、一つのプロダクトやサービスを構成するのに多数の Git リポジトリを使用しているところです。
例えば以下のように Git リポジトリが分かれているとしましょう。

- backend: バックエンドAPIの定義と実装
- web: Webフロントエンド
- mobile: モバイルアプリ
- infra: Terraform のような IaC
- design: デザインシステムやトークン

職能に応じて作業していた時にはそれなりに意味があった分け方ですが、コーディングエージェントに仕事を任せようとすると面倒なことになります。
例えば web リポジトリで作業していて、backend リポジトリのAPI実装を参照させたいというときに、ごく普通にはエージェントがうまくやってはくれないわけですね。
どこにあるのかわからないので。

もちろん `AGENTS.md` なり `CLAUDE.md` で「これこれには〇〇を見よ」とか書いておくことは可能です。
でもリポジトリが分かれていると、手元のどこに backend リポジトリを置いてあるか、開発者ごとにバラバラでしょう。
そうなると、各開発者が自分でローカルルールを作らないといけなくなります。不便ですね。

真っ先に思いつく解決方法は全リポジトリを統合してモノリポ化することです。実際、初期にはコーディングエージェント用にはモノリポがいい、みたいな記事を見かけた気がします。
でも現実に分散リポジトリをモノリポ化した人、そんなにいないんじゃないかなーと。なぜなら**モノリポ化はいばらの道**だからです。

- ビルド方法や依存関係の複雑化
- ビルドや CI の長時間化や不安定化
- コーディングエージェントの調査範囲が拡大することによる性能劣化
- Git 履歴が断絶して過去の調査に手間取る

ぱっと出てくるだけでもこれくらい、課題があります。そこでようやく本題の virtual monorepo です。
Virtual monorepo は、最小で以下の構成要素からなります。

- セットアップスクリプト `setup.sh`
- `AGENTS.md` or `CLAUDE.md`
- `.gitignore`

`setup.sh` （ファイル名は何でもいい）は以下のようなスクリプトで、既存の Git リポジトリを clone して配置します。
`gh` を内部で使っていますが、GitHub 以外をお使いなら適当に変更してください。

```sh
#!/usr/bin/env bash
set -euo pipefail

# Demo: set up a virtual monorepo by cloning each subrepo into a local
# directory. Each clone keeps its own .git, so the workspace is just a
# convenient view over several independent repositories.

ORG="your-github-org"

# Local directory -> GitHub repo name
declare -A REPOS=(
  [backend]=backend
  [web]=web
  [mobile]=mobile
  [infra]=infra
  [design]=design
)

cd "$(dirname "$0")"

for dir in "${!REPOS[@]}"; do
  repo="${REPOS[$dir]}"

  if [[ -e "$dir" ]]; then
    echo "SKIP: $dir already exists"
    continue
  fi

  echo "Cloning $ORG/$repo into $dir..."
  gh repo clone "$ORG/$repo" "$dir"
done
```

次に `AGENTS.md` ないし `CLAUDE.md` を以下のような感じで作成します。
サブディレクトリが対応している Git リポジトリと、その関係性の説明が主です。
さらに、`architecture/` というフォルダが virtual monorepo にあり、そこにはリポジトリを横断するシステム全体のアーキテクチャ説明を置いてあると説明しています。

```markdown
# MyApp Virtual Monorepo — System Map

## Purpose

This is a **virtual monorepo workspace** — a local directory holding several
independent Git repositories side by side so Claude Code can reason across them.
Each subdirectory is its own Git repo. The workspace is not a deployable unit.

## Workspace Structure

\```
myapp/
├── architecture/   # Architecture & design docs (workspace-level, not a repo)
├── backend/        # API and services
├── web/            # Web frontend
├── mobile/         # Mobile app
├── infra/          # Infrastructure as code
└── design/         # Design assets and specs
\```

## Repository Map

| Directory | Repo | Role | Tech Stack |
|---|---|---|---|
| `./backend/` | backend | API and services | Go |
| `./web/` | web | Web frontend | TypeScript, React |
| `./mobile/` | mobile | Mobile app | Flutter, Dart |
| `./infra/` | infra | Infrastructure as code | Terraform |
| `./design/` | design | Design assets and specs | HTML, CSS |

## Dependencies

- **web → backend**: consumes the generated API client from `./backend/`
- **mobile → backend**: consumes the generated API client from `./backend/`
- **infra → backend**: deploys the services defined in `./backend/`

## Cross-Repo Change Rules

- When changing backend APIs, regenerate the clients and check `./web/` and
  `./mobile/` for breaking changes.
- When changing services, verify `./infra/` deployment configs stay consistent.

## Architecture Documents (`./architecture/`)

The `architecture/` directory is workspace-local (not a separate Git repo) and
holds design documents that span multiple repositories. **Read these first**
when working on a topic they cover — they capture decisions and system-wide
context that individual repos do not.

## Notes

- Each subdirectory has its own `.git` — commits, branches, and history are
  per-repo.
- A subdirectory may have its own `CLAUDE.md`; defer to it for repo-internal
  details and use this file for cross-repo reasoning.
```

最後に .gitignore でサブリポジトリのディレクトリを無視しておきましょう。`architecture/` は含みません。

```
# Cloned repositories
/backend
/web
/mobile
/infra
/design
```

完成した virtual monorepo をチームの人に clone してもらい、`setup.sh` を実行すれば準備は完了です。
この時点で、以下のようなことがすぐに実行できます。

## サブリポジトリでコーディングエージェントを立ち上げるとシステムの全体構成を理解している

コーディングエージェントは親ディレクトリの `AGENTS.md` or `CLAUDE.md` を再帰的に読み込んでくれるためです。
`architecture/` フォルダにあるアーキテクチャ資料も適当に読み込んでくれます。

逆に、virtual monorepo の AGENTS.md に余計なことを書くとノイズになるのでコンパクトに留めましょう。

## 関連するサブリポジトリを調べてくれる

`AGENTS.md` にリポジトリ間の依存関係を明記してあるので、バックエンド API の使われ方を web/mobile リポジトリで調べさせるのが簡単です。

## 複数リポジトリで共通の修正を一括で行える

Virtual monorepo でコーディングエージェントを立ち上げて、「サブリポ全部で〇〇しなさい」というだけのお仕事です。
定型作業は skill にするのも良いです。

---

と、まあそれだけのことなんですが、便利です。参考になれば幸い。
