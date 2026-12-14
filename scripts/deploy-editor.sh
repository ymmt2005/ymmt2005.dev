#!/usr/bin/env bash
# Deploys the browser editor with the GitHub App's private key, which the first
# deploy and a new key need. Later deploys run in the production deploy job.
#
#   scripts/deploy-editor.sh [APP_PRIVATE_KEY.pem]
#
# Without a .pem file, the key comes from ~/.config/cfgb/editor-secrets.json.
# The script asks for the Cloudflare API token, and reads the account ID from
# the repository's CLOUDFLARE_ACCOUNT_ID variable unless it is set.
set -euo pipefail
cd "$(dirname "$0")/.."

image=$(sed -n 's/^  CFGB_IMAGE: //p' .github/workflows/ci.yml)
if [[ -z $image ]]; then
  echo "CFGB_IMAGE not found in .github/workflows/ci.yml" >&2
  exit 1
fi

secrets=$(mktemp)
trap 'rm -f "$secrets"' EXIT
if [[ $# -gt 0 ]]; then
  jq -n --rawfile key "$1" '{CFGB_APP_PRIVATE_KEY: $key}' > "$secrets"
else
  cp ~/.config/cfgb/editor-secrets.json "$secrets"
fi

if [[ -z ${CLOUDFLARE_ACCOUNT_ID:-} ]]; then
  CLOUDFLARE_ACCOUNT_ID=$(gh variable get CLOUDFLARE_ACCOUNT_ID)
fi
if [[ -z ${CLOUDFLARE_API_TOKEN:-} ]]; then
  read -rsp "Cloudflare API token: " CLOUDFLARE_API_TOKEN
  echo
fi
export CLOUDFLARE_ACCOUNT_ID CLOUDFLARE_API_TOKEN

docker run --rm --user "$(id -u):$(id -g)" \
  --volume "$PWD:/blog" \
  --mount "type=bind,source=$secrets,target=/run/editor-secrets.json,readonly" \
  --env CLOUDFLARE_ACCOUNT_ID --env CLOUDFLARE_API_TOKEN \
  "$image" deploy-editor --secrets-file /run/editor-secrets.json
