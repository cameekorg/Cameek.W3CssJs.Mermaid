#!/usr/bin/env bash
# GHCR creates private packages on the first push. Establish visibility using
# an empty marker so application layers are only pushed to a verified private package.
set -euo pipefail
package=${1:?Pass the GHCR package name.}
case "$package" in
    cameek-w3cssjs-mermaid-webserver-test|cameek-w3cssjs-mermaid-webassembly-test) ;;
    *) echo "Unexpected package name: $package" >&2; exit 1 ;;
esac
: "${GH_TOKEN:?GitHub Actions package token required.}"
api="https://api.github.com/orgs/cameekorg/packages/container/$package"
image="ghcr.io/cameekorg/$package"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

read_visibility() {
    local status
    status=$(curl --silent --show-error --output "$work/package.json" --write-out '%{http_code}' \
        --header "Authorization: Bearer $GH_TOKEN" --header 'Accept: application/vnd.github+json' "$api")
    case "$status" in
        200) jq -er '.visibility' "$work/package.json" ;;
        404) echo missing ;;
        *) echo "GitHub package metadata request returned HTTP $status for $package." >&2; return 1 ;;
    esac
}

visibility=$(read_visibility)
if [[ $visibility == missing ]]; then
    printf 'FROM scratch\nLABEL org.opencontainers.image.source="https://github.com/cameekorg/Cameek.W3CssJs.Mermaid"\n' > "$work/Dockerfile"
    docker buildx build --load --tag "$image:visibility-check" - < "$work/Dockerfile"
    docker push "$image:visibility-check"
    for attempt in {1..10}; do
        visibility=$(read_visibility)
        [[ $visibility == missing ]] || break
        sleep 2
    done
fi
if [[ $visibility != private ]]; then
    echo "Package $package must be private before publishing. GitHub reported: $visibility." >&2
    exit 1
fi
printf 'Verified private package %s.\n' "$image"
