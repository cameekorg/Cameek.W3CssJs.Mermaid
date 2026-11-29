#!/usr/bin/env bash
set -euo pipefail

dry_run=false
if [[ ${1:-} == --dry-run ]]; then dry_run=true; shift; fi
if [[ ${1:-} == -- ]]; then shift; fi
if (($# > 1)); then echo 'error: snapshot accepts only a commit count.' >&2; exit 2; fi
count="${1:-1}"
if [[ ! "$count" =~ ^[1-9][0-9]*$ ]]; then
  echo 'error: Snapshot commit count must be a positive integer.' >&2
  exit 2
fi

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"
revision="$(git rev-parse --verify HEAD)"
snapshots="$repo_root/artifacts/snapshots"
if [[ "$dry_run" == true ]]; then
  printf 'Would archive committed HEAD and the latest %s commits under %s.\n' "$count" "$snapshots"
  exit 0
fi

mkdir -p "$snapshots"
name="${repo_root##*/}"
stamp="$(date -u +%Y%m%d-%H%M%S)"
destination="$(mktemp -d "$snapshots/$name-$stamp-XXXXXX")"
archive="$name.tar.gz"
patch="$name.commit.diff"
trap 'rm -f -- "$destination/$archive" "$destination/$patch" "$destination/SHA256SUMS"; rmdir -- "$destination"' EXIT

git archive --format=tar.gz --output="$destination/$archive" "$revision"
git log --binary --format=fuller --patch -n "$count" "$revision" > "$destination/$patch"
cd "$destination"
if command -v sha256sum >/dev/null; then
  sha256sum "$archive" "$patch" > SHA256SUMS
else
  shasum -a 256 "$archive" "$patch" > SHA256SUMS
fi
trap - EXIT
printf 'Snapshot: %s\nCommitted HEAD only; uncommitted and untracked files are excluded.\n' "$destination"
