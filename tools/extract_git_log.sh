#!/usr/bin/env bash
set -euo pipefail

# Run from the repo root
cd "$(git rev-parse --show-toplevel)"

CONF_FILE="config/git_log.conf"
PIN_FILE="config/submodule-pin.yaml"

if [[ ! -f "$CONF_FILE" ]]; then
  echo "Error: $CONF_FILE not found" >&2
  exit 1
fi

COMMIT_HASH=$(awk '/^commit / {print $2; exit}' "$CONF_FILE")
TAG=$(grep '^commit ' "$CONF_FILE" | head -n 1 | grep -o 'tag: [^,)]*' | sed 's/tag: //')
REPO=$(python3 -c "import yaml; print(yaml.safe_load(open('$PIN_FILE')).get('repo', ''))")

URL="${REPO}/tree/${COMMIT_HASH}"

# Update git_tagged_ver_commit_hash
COMMIT_HASH="$COMMIT_HASH" perl -0pi -e 's{^git_tagged_ver_commit_hash:.*$}{"git_tagged_ver_commit_hash: ".$ENV{COMMIT_HASH}}me' "$PIN_FILE"

# Update git_tagged_ver_url
URL="$URL" perl -0pi -e 's{^git_tagged_ver_url:.*$}{"git_tagged_ver_url: ".$ENV{URL}}me' "$PIN_FILE"

# Update or append git_tagged_ver
if grep -q '^git_tagged_ver:' "$PIN_FILE"; then
  TAG="$TAG" perl -0pi -e 's{^git_tagged_ver:.*$}{"git_tagged_ver: ".$ENV{TAG}}me' "$PIN_FILE"
else
  echo "git_tagged_ver: $TAG" >> "$PIN_FILE"
fi

SUBMODULE=$(python3 -c "import yaml; print(yaml.safe_load(open('$PIN_FILE')).get('submodule', ''))")
git -C "$SUBMODULE" fetch --tags --quiet || true
git -C "$SUBMODULE" checkout --quiet "$COMMIT_HASH"
git add -- "$SUBMODULE"

echo "Extracted commit: $COMMIT_HASH, tag: $TAG from $CONF_FILE"
echo "Updated $PIN_FILE and checked out submodule $SUBMODULE"
