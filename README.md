# ymmt2005.dev

Articles, pages and settings for <https://ymmt2005.dev>, built with
[CFGB](https://github.com/ymmt2005/cfgb). This repository holds content only:
`cfgb build` renders it with the renderer embedded in the CFGB executable.

## Checks

The CI workflow builds the site with CFGB v0.11.0's container image, pinned by
digest, and checks every generated link offline, on each pull request and push
to `main`.

Build locally with the same image:

```sh
docker run --rm -it --user "$(id -u):$(id -g)" -v "$PWD:/blog" \
  ghcr.io/ymmt2005/cfgb:v0.11.0 build --out dist
```

Or install CFGB, and build with Node.js 26.12.0 or newer and npm 12:

```sh
cfgb build --force --out dist
```

`dist/` and `.cfgb-work/` are ignored. The Hatena migration's decisions and apply
manifest (`migration/`) are kept locally and not committed.

## Deploying

The CI workflow also publishes the site to its Cloudflare Worker:

- **`deploy`:** after a push to `main` passes the link check, it builds `main`
  again and deploys it to production.
- **`preview`:** after a pull request's link check, it builds the pull
  request's head commit that the run checked and uploads it as a private
  preview behind Cloudflare Access, then posts the preview URLs as a comment on
  the pull request, updating that comment on later pushes. Pull requests from
  forks are skipped, since they get no secrets.

Each job builds and uploads in one container, because an upload reuses its
build's workspace. Runs queue rather than cancel each other, so an upload is
never stopped halfway. Production and previews run in separate queues, though,
so a deploy of `main` can turn off preview URLs while a preview is checking
them; if a preview fails while `main` is deploying, re-run it. Upgrade CFGB by
changing `CFGB_IMAGE` in `.github/workflows/ci.yml`.

Both jobs are skipped until the `CFGB_CF_WORKER_NAME` variable is set, so
create the environments and secrets first. A preview needs the Worker to
exist, so the first production deploy must come first.

### Repository settings

In **Settings → Secrets and variables → Actions**, add two repository variables:

| Variable | Value |
| --- | --- |
| `CFGB_CF_WORKER_NAME` | The Worker's name |
| `CLOUDFLARE_ACCOUNT_ID` | The account ID |

In **Settings → Environments**, create two environments: `production`, with
its deployment branches limited to `main`, and `preview`. Add these secrets to
them:

| Secret | `production` | `preview` | Value |
| --- | :---: | :---: | --- |
| `CLOUDFLARE_API_TOKEN` | ✓ | ✓ | The deploy token in `production`; the preview upload token in `preview` |
| `CFGB_CF_ACCESS_API_TOKEN` | | ✓ | A token that reads Access applications and policies |
| `CFGB_CF_ACCESS_CLIENT_ID` | | ✓ | The Access service token's client ID |
| `CFGB_CF_ACCESS_CLIENT_SECRET` | | ✓ | The Access service token's client secret |

The first deploy creates the Worker and its custom domain, which needs more
permissions than later deploys. See CFGB's
[API tokens](https://github.com/ymmt2005/cfgb/blob/v0.11.0/docs/cloudflare.md#api-tokens)
and [private previews](https://github.com/ymmt2005/cfgb/blob/v0.11.0/docs/cloudflare.md#private-previews)
for the tokens' permissions and the Access setup.

If the repository is connected to the Worker through Workers Builds, disconnect
it in the Worker's **Settings → Builds**, so that pushes are not deployed
twice.

## Editor

The browser editor runs at <https://edit.ymmt2005.dev/>, behind Cloudflare
Access, and saves drafts as `edit/…` branches through a GitHub App installed on
this repository only. The `editor` section of `cfgb.yaml` holds its settings;
none of them is secret. The App's private key is a Worker secret.

The first deploy, and any deploy that replaces the key, runs by hand from a
checkout with the key in a secrets file outside the repository:

```sh
export CLOUDFLARE_ACCOUNT_ID=<account ID>
read -rs CLOUDFLARE_API_TOKEN; export CLOUDFLARE_API_TOKEN
secrets="$HOME/.config/cfgb/editor-secrets.json"
mount="type=bind,source=$secrets,target=/run/editor-secrets.json,readonly"
docker run --rm --user "$(id -u):$(id -g)" \
  --volume "$PWD:/blog" --mount "$mount" \
  --env CLOUDFLARE_ACCOUNT_ID --env CLOUDFLARE_API_TOKEN \
  ghcr.io/ymmt2005/cfgb:v0.11.0 \
  deploy-editor --secrets-file /run/editor-secrets.json
```

After that, the production deploy job runs `cfgb deploy-editor`, which
redeploys the editor only when its CFGB release or settings change. See CFGB's
[editor guide](https://github.com/ymmt2005/cfgb/blob/v0.11.0/docs/editor.md#deploying-to-cloudflare).
