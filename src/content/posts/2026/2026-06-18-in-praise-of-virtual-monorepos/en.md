---
title: In Praise of Virtual Monorepos
slug: in-praise-of-virtual-monorepos
publishedAt: "2026-06-18T23:01:20+09:00"
topics: [dev-environment]
lead: >-
  Your product is split across many Git repositories, which makes it hard to
  give a coding agent the context of the whole system. Yet merging them into a
  monorepo is a hard road. For you, here is the virtual monorepo, a simple and
  effective pattern, and how to use it in practice. Perhaps because it is so
  simple, I rarely see anyone write about adopting it, so I figured one more
  write-up couldn't hurt.
---
**TL;DR** Your product is split across many Git repositories, but turning them into a monorepo is a lot of work. Coding agents, though, are easier to give context to in a monorepo. What to do? For you, here is the virtual monorepo pattern and how to use it in practice.

These days it is hard to get by without using any coding agent at all, Claude Code or otherwise.
I use them heavily myself, but that is a story for another day. This time I will introduce a pattern called the virtual monorepo, which has become fairly popular around me.

<!-- more -->

I believe the virtual monorepo first appeared in the article below. I will explain the details later, but it is very simple, and perhaps for that reason I rarely see adoptions of it made public.
It is easy and effective, so I figured one more write-up couldn't hurt, and wrote this article.

[The “Virtual Monorepo” Pattern: How I Gave Claude Code Full-System Context Across 35 Repos](https://medium.com/devops-ai/the-virtual-monorepo-pattern-how-i-gave-claude-code-full-system-context-across-35-repos-43b310c97db8)

It applies wherever a single product or service is built from many Git repositories.
For example, suppose the Git repositories are split up like this:

- backend: backend API definitions and implementation
- web: web frontend
- mobile: mobile app
- infra: IaC such as Terraform
- design: design system and tokens

This split made some sense when people worked according to their roles, but it gets in the way once you try to hand work to a coding agent.
For example, when you are working in the web repository and want the agent to look at the API implementation in the backend repository, it will not normally manage that on its own.
It does not know where that repository is.

Of course, you can write something like "for such-and-such, see so-and-so" in `AGENTS.md` or `CLAUDE.md`.
But with separate repositories, where each developer keeps the backend repository on their machine will differ from person to person.
Then every developer has to make up their own local rules. That is inconvenient.

The first solution that comes to mind is to merge all the repositories into a monorepo. In fact, early on I think I saw articles saying monorepos are better for coding agents.
But I suspect not many people have actually turned their scattered repositories into a monorepo. That is because **turning them into a monorepo is a hard road**.

- Building and dependencies become more complicated
- Builds and CI become slower and flakier
- The coding agent's performance degrades as the area it has to explore grows
- Git history gets broken, which makes digging into the past harder

That is how many problems come to mind off the top of my head. Which finally brings us to the main topic: the virtual monorepo.
At a minimum, a virtual monorepo consists of the following:

- A setup script, `setup.sh`
- `AGENTS.md` or `CLAUDE.md`
- `.gitignore`

`setup.sh` (any file name will do) is a script like the one below, which clones the existing Git repositories into place.
It uses `gh` internally; if you use something other than GitHub, change it as needed.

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

Next, create `AGENTS.md` or `CLAUDE.md` along the lines of the following.
It mainly describes which Git repository each subdirectory corresponds to, and how they relate to each other.
It also explains that the virtual monorepo has an `architecture/` folder, which holds documents on the architecture of the whole system across repositories.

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

Finally, ignore the subrepository directories in `.gitignore`. `architecture/` is not included.

```
# Cloned repositories
/backend
/web
/mobile
/infra
/design
```

Have your teammates clone the finished virtual monorepo and run `setup.sh`, and they are all set.
At this point, you can immediately do things like the following.

## A coding agent started in a subrepository understands the whole system

This is because coding agents recursively read `AGENTS.md` or `CLAUDE.md` in parent directories.
They also read the architecture documents in the `architecture/` folder as appropriate.

Conversely, anything unnecessary in the virtual monorepo's AGENTS.md becomes noise, so keep it compact.

## It looks into related subrepositories

Since `AGENTS.md` spells out the dependencies between repositories, it is easy to have the agent look into how the backend API is used in the web and mobile repositories.

## You can make the same change across multiple repositories at once

All it takes is starting a coding agent in the virtual monorepo and saying "do such-and-such in every subrepo".
Turning routine tasks into skills is also a good idea.

---

So, that is all there is to it, but it is handy. I hope you find it useful.
