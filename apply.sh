#!/usr/bin/env bash
set -euo pipefail

patch_repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
base="$(cat "$patch_repo/UPSTREAM_BASE")"

skip_base_check=0
declare -A want=()
for arg in "$@"; do
    case "$arg" in
        --skip-base-check)
            skip_base_check=1
            ;;
        both)
            want[e-ink]=1
            want[ad-skipping]=1
            ;;
        all)
            want[e-ink]=1
            want[ad-skipping]=1
            want[minuspod]=1
            ;;
        e-ink|ad-skipping|minuspod|integration)
            want["$arg"]=1
            ;;
        *)
            printf 'Unknown set: %s\n' "$arg" >&2
            printf 'Usage: bash %s [--skip-base-check] {e-ink|ad-skipping|minuspod|both|all} [<set> ...]\n' "$0" >&2
            exit 2
            ;;
    esac
done

if [[ ${#want[@]} -eq 0 ]]; then
    printf 'Usage: bash %s [--skip-base-check] {e-ink|ad-skipping|minuspod|both|all} [<set> ...]\n' "$0" >&2
    exit 2
fi

# Canonical application order: e-ink -> ad-skipping -> minuspod.
# Integration glue is applied only when BOTH ad-skipping and minuspod are selected.
declare -a order=()
for set in e-ink ad-skipping minuspod; do
    if [[ -n "${want[$set]+x}" ]]; then
        order+=("$set")
    fi
done
if [[ -n "${want[ad-skipping]+x}" && -n "${want[minuspod]+x}" ]]; then
    order+=(integration)
fi

start_head="$(git rev-parse --verify HEAD)"
if [[ $skip_base_check -eq 0 && "$start_head" != "$base" ]]; then
    printf 'Start a branch at upstream %s before applying this series (or pass --skip-base-check).\n' "$base" >&2
    exit 1
fi

if [[ -n "$(git status --porcelain)" ]]; then
    echo "The Android checkout has uncommitted changes. Use a clean worktree." >&2
    exit 1
fi

patches=()
for set in "${order[@]}"; do
    for p in "$patch_repo/patches/$set"/*.patch; do
        if [[ -f "$p" ]]; then
            patches+=("$p")
        fi
    done
done

if [[ ${#patches[@]} -eq 0 ]]; then
    echo "No patches matched the selected sets." >&2
    exit 1
fi

git am --3way "${patches[@]}"
git diff --check "$start_head"..HEAD
