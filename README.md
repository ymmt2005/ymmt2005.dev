# ymmt2005.dev

Articles, pages and settings for <https://ymmt2005.dev>, built with
[CFGB](https://github.com/ymmt2005/cfgb). This repository holds content only:
`cfgb build` renders it with the renderer embedded in the CFGB executable.

## Checks

The CI workflow builds the site with CFGB v0.8.2's container image, pinned by
digest, and checks every generated link offline, on each pull request and push
to `main`.

Build locally with the same image:

```sh
docker run --rm -it --user "$(id -u):$(id -g)" -v "$PWD:/blog" \
  ghcr.io/ymmt2005/cfgb:v0.8.2 build --out dist
```

Or install CFGB, and build with Node.js 26.12.0 or newer and npm 12:

```sh
cfgb build --force --out dist
```

`dist/` and `.cfgb-work/` are ignored. The Hatena migration's decisions and apply
manifest (`migration/`) are kept locally and not committed.

## Cloudflare Workers Builds

Production deploys from `main` to the Worker; other branches upload private
previews behind Cloudflare Access. Configure these in the Worker's
**Settings → Builds**. Upgrade CFGB by changing `CFGB_VERSION` and `CFGB_SHA256`
together, and keep `CFGB_IMAGE` in `.github/workflows/ci.yml` at the same release.

CFGB's Workers Builds bootstrap has not been run in a live Workers Build yet;
check the first build log closely.

### Build variables

| Variable | Value |
| --- | --- |
| `CFGB_VERSION` | `v0.8.2` |
| `CFGB_SHA256` | `98b3ae92ac2fa60891838b77b472cc686b59f591e35700e7eb10d53bb1ed2a19` (the `cfgb-linux-amd64` asset; it matches the release's checksums and attestation) |
| `NODE_VERSION` | `26.15.0` |
| `SKIP_DEPENDENCY_INSTALL` | `1` |
| `CFGB_CF_WORKER_NAME` | The Worker's name |
| `CLOUDFLARE_ACCOUNT_ID` | The account ID |

The build's API token is supplied as `CLOUDFLARE_API_TOKEN`. Previews also need
the secrets `CFGB_CF_ACCESS_API_TOKEN`, `CFGB_CF_ACCESS_CLIENT_ID` and
`CFGB_CF_ACCESS_CLIENT_SECRET`; see CFGB's
[private previews](https://github.com/ymmt2005/cfgb/blob/v0.8.2/docs/hosting.md#private-previews)
and [API tokens](https://github.com/ymmt2005/cfgb/blob/v0.8.2/docs/hosting.md#api-tokens).

### Build command

Node 26 bundles npm 11, and CFGB needs npm 12.

```sh
set -eu
: "${CFGB_VERSION:?required}" "${CFGB_SHA256:?required}"
npm install --global npm@12.2.0
cfgb_download="$(mktemp)"
trap 'rm -f "$cfgb_download"' EXIT
curl --fail --silent --show-error --location \
  --proto '=https' --proto-redir '=https' \
  "https://github.com/ymmt2005/cfgb/releases/download/${CFGB_VERSION}/cfgb-linux-amd64" \
  --output "$cfgb_download"
printf '%s  %s\n' "$CFGB_SHA256" "$cfgb_download" | sha256sum --check --status
mkdir -p "$HOME/.local/bin"
install -m 0755 "$cfgb_download" "$HOME/.local/bin/cfgb"
"$HOME/.local/bin/cfgb" build --force --out dist
```

### Deploy command

```sh
set -eu
printf '%s  %s\n' "$CFGB_SHA256" "$HOME/.local/bin/cfgb" | sha256sum --check --status
"$HOME/.local/bin/cfgb" deploy --from dist
```

### Preview command

```sh
set -eu
printf '%s  %s\n' "$CFGB_SHA256" "$HOME/.local/bin/cfgb" | sha256sum --check --status
"$HOME/.local/bin/cfgb" preview --from dist
```
