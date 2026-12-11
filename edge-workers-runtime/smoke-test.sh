#!/usr/bin/env bash
set -euo pipefail

# Run against a locally built image. Docker assigns a free loopback port.
socket_group=12345
container=$(docker create --user "0:$socket_group" -v /sockets -p 127.0.0.1::9090 "$1")
cleanup() {
    if [[ $? != 0 ]]; then docker logs "$container" >&2; fi
    docker rm -fv "$container" >/dev/null
}
trap cleanup EXIT
docker cp tests/1 "$container:/workers/"
docker start "$container" >/dev/null
address=$(docker port "$container" 9090/tcp)
url="http://$address"
curl --noproxy '*' --fail --silent --show-error --max-time 3 --retry 15 \
    --retry-all-errors --retry-delay 1 "$url/healthz" | grep -Fx ok
revision=$(cut -c1-12 REVISION)
curl --noproxy '*' --fail --silent --show-error --max-time 3 "$url/metrics" |
    grep -E "^ew_build_info\{[^}]*commit=\"$revision\"[^}]*\} 1$"

docker run --rm -i --network none --user "0:$socket_group" --volumes-from "$container" \
    python:3.13-alpine@sha256:758d04216452bb905dc25d2c34792b88c111eb4306b754a4cabb655293fca8a5 \
    python - < tests/relay.py
