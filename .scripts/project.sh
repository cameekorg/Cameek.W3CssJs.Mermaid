#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "$script_dir/.." && pwd)"
cd "$repo_root"
# Repository-owned configuration; no paths are inferred from the caller's directory.
source "$script_dir/release.conf"
configuration="${CONFIGURATION:-Release}"
dry_run=false
if [[ ${1:-} == --dry-run ]]; then dry_run=true; shift; fi
action="${1:---help}"
if (($#)); then shift; fi

fail() { printf 'error: %s\n' "$*" >&2; exit 2; }
execute() {
  if [[ "$dry_run" == true ]]; then printf 'Would run:'; printf ' %q' "$@"; printf '\n';
  else "$@"; fi
}
require_file() { [[ -f "$repo_root/$1" ]] || fail "Configured project file does not exist: $1"; }

case "$action" in
  --help|-h|help)
    cat <<'USAGE'
Usage: .scripts/project.sh [--dry-run] restore|build|test|pack|clean|snapshot|status
       .scripts/project.sh [--dry-run] run|watch [webserver|webassembly]

Commands use .scripts/release.conf and run from this repository's root.
Run starts the selected sample host. Watch starts it with .NET Hot Reload.
Both default to WebServer. Set CONFIGURATION to override Release (Debug for watch).
Snapshot accepts an optional positive commit count (default 1), archives committed
HEAD plus the recent commit diff, and retains older snapshots in artifacts/snapshots.
Clean runs dotnet clean for Debug and Release; it does not remove source or snapshots.
USAGE
    ;;
  restore|build)
    (($# == 0)) || fail "$action does not accept arguments."
    require_file "$BUILD_TARGET"
    if [[ "$action" == restore ]]; then execute dotnet restore "$BUILD_TARGET";
    else execute dotnet build "$BUILD_TARGET" --configuration "$configuration"; fi
    ;;
  test)
    (($# == 0)) || fail 'test does not accept arguments.'
    if [[ -n "${TEST_TARGET:-}" ]]; then require_file "$TEST_TARGET"; fi
    execute bash "$script_dir/test-release-scripts.sh"
    execute bash "$script_dir/test-project-scripts.sh"
    if [[ -n "${TEST_TARGET:-}" ]]; then
      execute dotnet test "$TEST_TARGET" --configuration "$configuration"
    else printf 'This repository has no .NET test project. Its test action runs the release and project script suites.\n'; fi
    ;;
  pack)
    (($# == 0)) || fail 'pack does not accept arguments.'
    if [[ -n "${PACK_SCRIPT:-}" ]]; then
      require_file "$PACK_SCRIPT"
      execute bash "$repo_root/$PACK_SCRIPT"
    else
      ((${#PACK_PROJECTS[@]})) || fail 'No package projects are configured.'
      for project in "${PACK_PROJECTS[@]}"; do require_file "$project"; done
      for project in "${PACK_PROJECTS[@]}"; do
        execute dotnet pack "$project" --configuration "$configuration" \
          -p:GeneratePackageOnBuild=false --output "$repo_root/artifacts/nuget"
      done
    fi
    ;;
  clean)
    (($# == 0)) || fail 'clean does not accept arguments.'
    require_file "$BUILD_TARGET"
    execute dotnet clean "$BUILD_TARGET" --configuration Debug
    execute dotnet clean "$BUILD_TARGET" --configuration Release
    ;;
  status)
    (($# == 0)) || fail 'status does not accept arguments.'
    execute git -C "$repo_root" status --short --branch
    execute bash "$script_dir/read-version.sh"
    ;;
  run|watch)
    (($# <= 1)) || fail "$action accepts one optional host: webserver or webassembly."
    case "${1:-}" in
      '') project="${RUN_PROJECT:-}" ;;
      webserver) project="${RUN_WEBSERVER_PROJECT:-}" ;;
      webassembly) project="${RUN_WEBASSEMBLY_PROJECT:-}" ;;
      *) fail "Unknown sample host '$1'. Choose webserver or webassembly." ;;
    esac
    [[ -n "$project" ]] || fail 'This library has no runnable demo host configured for that selection.'
    require_file "$project"
    if [[ "$action" == watch ]]; then
      execute dotnet watch --project "$project" run --configuration "${CONFIGURATION:-Debug}"
    else
      execute dotnet run --project "$project" --configuration "$configuration"
    fi
    ;;
  snapshot)
    snapshot_args=(-- "$@")
    if [[ "$dry_run" == true ]]; then snapshot_args=(--dry-run "${snapshot_args[@]}"); fi
    exec bash "$script_dir/create-git-snapshot.sh" "${snapshot_args[@]}"
    ;;
  *) fail "Unknown project action: $action" ;;
esac
