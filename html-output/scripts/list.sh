#!/bin/bash
# List public URLs of HTML docs in the S3 bucket,
# optionally filtered by name prefix.
# Useful for finding existing docs to cross-link in wiki-style documents.
#
# Usage:
#   list.sh                       # all HTML files
#   list.sh setup-guide           # files matching prefix "setup-guide"
#   list.sh setup-guide --keys-only   # just keys, no URL prefix

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="$SCRIPT_DIR/../config.json"

if [[ ! -f "$CONFIG" ]]; then
  echo "error: config.json not found at $CONFIG. see references/setup.md." >&2
  exit 1
fi

read_cfg() {
  python3 -c "import json; v=json.load(open('$CONFIG')).get('$1'); print('' if v is None else v)"
}

BUCKET=$(read_cfg bucket)
REGION=$(read_cfg region)

if [[ -z "$BUCKET" || -z "$REGION" ]]; then
  echo "error: config.json must have 'bucket' and 'region'." >&2
  exit 1
fi

if ! command -v aws >/dev/null 2>&1; then
  echo "error: aws cli is not installed." >&2
  exit 1
fi

# Parse args: [prefix] [--keys-only]
PREFIX=""
KEYS_ONLY=0
for arg in "$@"; do
  if [[ "$arg" == "--keys-only" ]]; then
    KEYS_ONLY=1
  else
    PREFIX="$arg"
  fi
done

NAMES=$(aws s3api list-objects-v2 \
  --bucket "$BUCKET" \
  --prefix "$PREFIX" \
  --query 'Contents[?ends_with(Key, `.html`)].Key' \
  --output text 2>/dev/null | tr '\t' '\n' | grep -v '^None$' || true)

if [[ -z "$NAMES" ]]; then
  exit 0
fi

if [[ "$KEYS_ONLY" == "1" ]]; then
  echo "$NAMES"
else
  echo "$NAMES" | sed "s|^|https://${BUCKET}.s3.${REGION}.amazonaws.com/|"
fi
