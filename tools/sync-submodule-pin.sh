#!/usr/bin/env bash
#
# Sync the pinned `euc-spreadsheet-uplift` submodule version into the docs, from
# a single source of truth: submodule-pin.yaml (the lock file).
#
# The lock file declares the tag, git_tagged_ver_commit_hash, and exact GitHub URL. This script:
#   1. Cross-checks the declared git_tagged_ver_commit_hash against the git_tagged_ver_commit_hash the git submodule
#      actually points to (and that the URL's embedded hash matches). Any
#      disagreement is a hard failure — the docs never get out of step with the
#      code, and a typo'd/pasted URL can't slip through.
#   2. Rewrites the docs from the lock file: every `euc-spreadsheet-uplift/blob/
#      <sha>/...` and `.../tree/<sha>` URL -> the pinned git_tagged_ver_commit_hash, and the text
#      between `<!-- pin -->` / `<!-- /pin -->` markers -> `<short> (<tag>)`.
#
# Usage:
#   tools/sync-submodule-pin.sh            # verify lock file vs submodule, sync docs (hook path)
#   tools/sync-submodule-pin.sh v1.3.0     # bump: move submodule to the tag, rewrite the lock file, sync docs
#
# Behaves like a pre-git_tagged_ver_commit_hash fixer: if it changes anything it exits non-zero so the
# git_tagged_ver_commit_hash aborts. Re-stage (`git add -u`) and git_tagged_ver_commit_hash again — the second is clean.
#
set -euo pipefail

# Run from the repo root regardless of where the hook invokes us.
cd "$(git rev-parse --show-toplevel)"

PIN_FILE="config/submodule-pin.yaml"
FILES=("README.md" "EUC_risk_management_report.md")

[[ -f "$PIN_FILE" ]] || { echo "sync-submodule-pin: $PIN_FILE not found" >&2; exit 1; }

# Read a top-level scalar from the lock file (PyYAML is already a repo dependency).
pin_get() { python3 -c "import yaml,sys; print(yaml.safe_load(open('$PIN_FILE')).get('$1') or '')"; }

SUBMODULE="$(pin_get submodule)"
REPO="$(pin_get repo)"

# --- Optional bump: move the submodule to <tag/ref/git_tagged_ver_commit_hash>, then rewrite the lock file ---
REF="${1:-}"
if [[ -n "$REF" ]]; then
  git -C "$SUBMODULE" fetch --tags --quiet || true
  if ! git -C "$SUBMODULE" rev-parse --verify --quiet "${REF}^{git_tagged_ver_commit_hash}" >/dev/null; then
    echo "sync-submodule-pin: '$REF' is not a valid tag/ref/git_tagged_ver_commit_hash in $SUBMODULE" >&2
    exit 1
  fi
  git -C "$SUBMODULE" checkout --quiet "$REF"
  git add -- "$SUBMODULE"
  NEWSHA="$(git -C "$SUBMODULE" rev-parse HEAD)"
  NEWTAG="$(git -C "$SUBMODULE" describe --tags --exact-match "$NEWSHA" 2>/dev/null || echo "$REF")"
  NEWSHA="$NEWSHA" perl -0pi -e 's{^git_tagged_ver_commit_hash:.*$}{"git_tagged_ver_commit_hash: ".$ENV{NEWSHA}}me'                 "$PIN_FILE"
  NEWTAG="$NEWTAG" perl -0pi -e 's{^git_tagged_ver:.*$}{"git_tagged_ver: ".$ENV{NEWTAG}}me'                        "$PIN_FILE"
  URL="$REPO/tree/$NEWSHA" perl -0pi -e 's{^url:.*$}{"url: ".$ENV{URL}}me'                   "$PIN_FILE"
  git add -- "$PIN_FILE"
  echo "sync-submodule-pin: $PIN_FILE -> $NEWTAG (${NEWSHA:0:7})"
fi

# --- Declared truth (lock file) ---
TAG="$(pin_get git_tagged_ver)"
git_tagged_ver_commit_hash="$(pin_get git_tagged_ver_commit_hash)"
URL="$(pin_get git_tagged_ver_url)"

# --- Computed truth (the actual submodule gitlink in the index; mode 160000) ---
COMPUTED="$(git ls-files -s "$SUBMODULE" | awk '$1 == 160000 {print $2; exit}')"

# --- Hash embedded in the pasted GitHub URL ---
URLHASH="$(printf '%s' "$URL" | grep -oE '[0-9a-f]{40}' | head -1 || true)"

# --- Cross-checks: the lock file, the submodule, and the URL must all agree ---
fail=0
if [[ -z "$COMPUTED" ]]; then
  echo "sync-submodule-pin: '$SUBMODULE' is not a tracked submodule" >&2; fail=1
elif [[ "$git_tagged_ver_commit_hash" != "$COMPUTED" ]]; then
  echo "sync-submodule-pin: MISMATCH — submodule points to $COMPUTED" >&2
  echo "                    but $PIN_FILE declares git_tagged_ver_commit_hash $git_tagged_ver_commit_hash" >&2
  echo "                    fix: run 'tools/sync-submodule-pin.sh <tag>', or edit $PIN_FILE + 'git add $SUBMODULE' to match" >&2
  fail=1
fi
if [[ "$URLHASH" != "$git_tagged_ver_commit_hash" ]]; then
  echo "sync-submodule-pin: MISMATCH — url hash in $PIN_FILE (${URLHASH:-<none>}) != git_tagged_ver_commit_hash ($git_tagged_ver_commit_hash)" >&2
  echo "                    fix: paste the github.com tree URL for git_tagged_ver_commit_hash $git_tagged_ver_commit_hash into $PIN_FILE" >&2
  fail=1
fi
[[ "$fail" -eq 1 ]] && exit 1

# --- Propagate the locked pin into the docs ---
SHORT="${git_tagged_ver_commit_hash:0:7}"
label="\`$SHORT\`"
[[ -n "$TAG" ]] && label="$label ($TAG)"

changed=0
for f in "${FILES[@]}"; do
  [[ -f "$f" ]] || continue
  before="$(cat "$f")"

  git_tagged_ver_commit_hash="$git_tagged_ver_commit_hash" perl -0pi -e \
    's{(euc-spreadsheet-uplift/(?:blob|tree)/)[0-9a-f]{40}}{$1 . $ENV{git_tagged_ver_commit_hash}}ge' "$f"
  LABEL="$label" perl -0pi -e \
    's{<!-- pin -->.*?<!-- /pin -->}{"<!-- pin -->" . $ENV{LABEL} . "<!-- /pin -->"}gse' "$f"

  # Update "**Version under review**: <tag> (Commit: [`<short>`]..."
  UPPER_TAG=""
  [[ -n "$TAG" ]] && UPPER_TAG="$(echo "$TAG" | sed 's/^v/V/')"
  UPPER_TAG="$UPPER_TAG" SHORT="$SHORT" perl -0pi -e \
    's{\*\*Version under review\*\*:.*?\(\s*Commit:\s*\[`[0-9a-f]+`\]}{"**Version under review**: " . ($ENV{UPPER_TAG} ? $ENV{UPPER_TAG} . " " : "") . "(Commit: [`" . $ENV{SHORT} . "`]" }gse' "$f"

  # Update the text inside [vX.Y.Z][pinned-version]
  LINK_LABEL="${TAG:-$SHORT}"
  LINK_LABEL="$LINK_LABEL" perl -0pi -e \
    's{\[.*?\]\[pinned-version\]}{"[" . $ENV{LINK_LABEL} . "][pinned-version]"}gse' "$f"

  # Update the definition of [pinned-version]: https://...
  URL="$URL" perl -0pi -e \
    's{^\[pinned-version\]:\s*.*$}{"[pinned-version]: " . $ENV{URL}}me' "$f"

  # Update git_tagged_ver* definitions
  TAG="$TAG" perl -0pi -e \
    's{^\[git_tagged_ver\]:\s*.*$}{"[git_tagged_ver]: " . $ENV{TAG}}me' "$f"
  HASH="$git_tagged_ver_commit_hash" perl -0pi -e \
    's{^\[git_tagged_ver_commit_hash\]:\s*.*$}{"[git_tagged_ver_commit_hash]: " . $ENV{HASH}}me' "$f"
  SHORT_HASH="${git_tagged_ver_commit_hash:0:7}" perl -0pi -e \
    's{^\[git_tagged_ver_hash\]:\s*.*$}{"[git_tagged_ver_hash]: " . $ENV{SHORT_HASH}}me' "$f"
  URL="$URL" perl -0pi -e \
    's{^\[git_tagged_ver_url\]:\s*.*$}{"[git_tagged_ver_url]: " . $ENV{URL}}me' "$f"

  if [[ "$(cat "$f")" != "$before" ]]; then
    git add -- "$f"
    changed=1
    echo "sync-submodule-pin: updated $f -> $SHORT${TAG:+ ($TAG)}"
  fi
done

if [[ "$changed" -eq 1 ]]; then
  echo "sync-submodule-pin: docs re-synced to $PIN_FILE; review and git_tagged_ver_commit_hash again." >&2
  exit 1
fi

exit 0
