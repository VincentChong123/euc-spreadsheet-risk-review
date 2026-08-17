#!/usr/bin/env bash
set -euo pipefail

# Run from the repo root
cd "$(git rev-parse --show-toplevel)"

PIN_FILE="config/submodule-pin.yaml"
REPORT_FILE="EUC_risk_management_report.md"

if [[ ! -f "$PIN_FILE" ]]; then
  echo "Error: $PIN_FILE not found" >&2
  exit 1
fi

if [[ ! -f "$REPORT_FILE" ]]; then
  echo "Error: $REPORT_FILE not found" >&2
  exit 1
fi

TAG=$(awk '/^git_tagged_ver:/ {print $2; exit}' "$PIN_FILE")
HASH=$(awk '/^git_tagged_ver_commit_hash:/ {print $2; exit}' "$PIN_FILE")
URL=$(awk '/^git_tagged_ver_url:/ {print $2; exit}' "$PIN_FILE")
SHORT_HASH="${HASH:0:7}"

if [[ -z "$TAG" || -z "$HASH" || -z "$URL" ]]; then
  echo "Error: Missing required fields in $PIN_FILE" >&2
  exit 1
fi

TAG="$TAG" SHORT_HASH="$SHORT_HASH" URL="$URL" perl -0pi -e \
  's{\*\*Coder version under review\*\*:.*}{\*\*Coder version under review\*\*: $ENV{TAG} (Commit: [`$ENV{SHORT_HASH}`]($ENV{URL}))}g' "$REPORT_FILE"

echo "Updated $REPORT_FILE Coder version under review -> $TAG ($SHORT_HASH)"
