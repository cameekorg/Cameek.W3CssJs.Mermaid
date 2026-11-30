#!/usr/bin/env bash
set -euo pipefail
mode=${1:?Pass webserver or webassembly.}
image=${2:?Pass a built local image.}
engine=${CONTAINER_ENGINE:-docker}
library=_content/Cameek.W3CssJs.Mermaid
assets=(js/mermaid.esm.min.mjs js/mermaid.min.js)
case "$mode" in
    webserver|webassembly) ;;
    *) echo "Unknown hosting model: $mode" >&2; exit 1 ;;
esac
container=$("$engine" run --detach --publish 127.0.0.1::8080 "$image")
trap '"$engine" rm --force "$container" >/dev/null' EXIT
address=$("$engine" port "$container" 8080/tcp)
base="http://$address"
page=$(curl --fail --silent --show-error --retry 20 --retry-all-errors --retry-delay 1 \
    --max-time 3 --retry-max-time 30 "$base/") || {
    "$engine" logs --tail 30 "$container" >&2
    exit 1
}
boot=$(grep -oE 'src="/?_framework/blazor\.web[^"]*\.js"' <<< "$page" | cut -d'"' -f2)
curl --fail --silent --show-error "$base/${boot#/}" >/dev/null
check_route() {
    local route=$1 heading=$2 response
    response=$(curl --fail --silent --show-error "$base/$route")
    if [[ $mode == webserver ]]; then
        grep -Eq "<h1([[:space:]][^>]*)?>$heading</h1>" <<< "$response"
    else
        [[ $response == "$page" ]]
    fi || { echo "Unexpected response at /$route ($mode)." >&2; return 1; }
}

check_route sequence 'Request sequence'
check_route state 'Ticket lifecycle'
if [[ $mode == webserver ]]; then
    grep -Fq 'Blazor Server' <<< "$page"
else
    grep -Fq 'Blazor WebAssembly' <<< "$page"
    grep -Fq 'manifest.webmanifest' <<< "$page"
    manifest=$(curl --fail --silent --show-error "$base/manifest.webmanifest")
    jq -e '.icons | any(.sizes == "192x192") and any(.sizes == "512x512")' <<< "$manifest" >/dev/null
    while IFS= read -r icon; do
        [[ $(curl --fail --silent --show-error --output /dev/null --write-out '%{content_type}' "$base/${icon#/}") == image/png ]]
    done < <(jq -r '.icons[].src' <<< "$manifest")
    worker=$(curl --fail --silent --show-error "$base/service-worker.js")
    grep -Fq 'service-worker-assets.js' <<< "$worker"
    asset_manifest=$(curl --fail --silent --show-error "$base/service-worker-assets.js")
    grep -Fq "$library/${assets[0]}" <<< "$asset_manifest"
    grep -Fq "$library/js/chunks/mermaid.esm.min/" <<< "$asset_manifest"
    asset=$("$engine" exec "$container" sh -c 'for f in /usr/share/nginx/html/_framework/*.wasm; do basename "$f"; break; done')
    curl --fail --silent --show-error --head "$base/_framework/$asset" | grep -iq 'content-type: application/wasm'
    [[ $(curl --silent --output /dev/null --write-out '%{http_code}' "$base/_framework/missing.js") == 404 ]]
fi
for file in "${assets[@]}"; do
    curl --fail --silent --show-error "$base/$library/$file" >/dev/null
done
[[ $("$engine" exec "$container" id -u) != 0 ]]
echo "$mode image serves Blazor and the library assets as a non-root user."
