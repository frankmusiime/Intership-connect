#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v firebase >/dev/null 2>&1; then
  echo 'Firebase CLI is not installed.' >&2
  exit 1
fi
firebase deploy --only firestore:rules,firestore:indexes
