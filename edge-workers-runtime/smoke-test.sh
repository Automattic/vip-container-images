#!/usr/bin/env bash
set -euo pipefail

# Run against a locally built image. Docker assigns a free loopback port.
container=$(docker run -d -p 127.0.0.1::9090 "$1")
cleanup() {
    if [[ $? != 0 ]]; then docker logs "$container" >&2; fi
    docker rm -f "$container" >/dev/null
}
trap cleanup EXIT
address=$(docker port "$container" 9090/tcp)
url="http://$address"
curl --noproxy '*' --fail --silent --show-error --max-time 3 --retry 15 \
    --retry-all-errors --retry-delay 1 "$url/healthz" | grep -Fx ok
revision=$(cut -c1-12 REVISION)
curl --noproxy '*' --fail --silent --show-error --max-time 3 "$url/metrics" |
    grep -E "^ew_build_info\{[^}]*commit=\"$revision\"[^}]*\} 1$"
