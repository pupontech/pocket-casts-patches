#!/usr/bin/env bash
set -euo pipefail

patch_repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
base="$(cat "$patch_repo/UPSTREAM_BASE")"
eink=("$patch_repo"/patches/e-ink/*.patch)
ad_skipping=("$patch_repo"/patches/ad-skipping/*.patch)

case "${1:-}" in
    e-ink) patches=("${eink[@]}") ;;
    ad-skipping) patches=("${ad_skipping[@]}") ;;
    both) patches=("${eink[@]}" "${ad_skipping[@]}") ;;
    *) echo "Usage from the Android checkout: bash /path/to/apply.sh {e-ink|ad-skipping|both}" >&2; exit 2 ;;
esac

head="$(git rev-parse --verify HEAD)"
if [[ "$head" != "$base" ]]; then
    printf 'Start a branch at upstream %s before applying this series.\n' "$base" >&2
    exit 1
fi
if [[ -n "$(git status --porcelain)" ]]; then
    echo "The Android checkout has uncommitted changes. Use a clean worktree." >&2
    exit 1
fi

git am --3way "${patches[@]}"
git diff --check "$base"..HEAD
