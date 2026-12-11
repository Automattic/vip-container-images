# Edge Workers runtime

This image runs VIP Edge Workers in a local development environment. It packages the two prebuilt Linux executables in `bin/`. Docker chooses the one for the engine's architecture.

After publication, pull the image for this runtime revision with the following command.

```sh
docker pull ghcr.io/automattic/vip-container-images/edge-workers-runtime:23ff383f323e
```

Mount compiled workers read-only at `/workers/<numeric-site-id>/<worker-name>.wasm`. Share a writable volume at `/sockets` with the HTTP relay. The runtime accepts HTTP on `client.sock` and `origin.sock` and forwards upstream requests to the relay's `return-client.sock` and `return-origin.sock` in the same volume. Send `SIGHUP` after changing workers. TCP port 9090 serves health and metrics.

For a non-root relay, give the runtime and relay the same primary group (for example, run the runtime as `0:12345` and the relay as `65534:12345`). Initialize the socket volume directory with group `12345` and mode `2770`. The runtime creates its listeners with mode `0660`. The relay must also allow that group to connect to its return sockets.

## Updating the artifacts

From a clean `Automattic/edge-workers` checkout at the desired revision, build both artifacts with the upstream Makefile. Pass the 12-character revision explicitly so the running binary reports the revision used in the image tag.

```sh
make binaries COMMIT="$(git rev-parse HEAD | cut -c1-12)"
```

Copy `build/edge-workers-runtime-amd64` and `build/edge-workers-runtime-arm64` to their respective `bin/<arch>/edge-workers-runtime` paths in this image directory. Record the full Git SHA in `REVISION`, update the pull example, and regenerate the checksums from this directory.

```sh
sha256sum bin/amd64/edge-workers-runtime bin/arm64/edge-workers-runtime > SHA256SUMS
```

CI checks the files and the running revision on both native architectures. It sends a request through each Unix socket and checks that the worker adds its header to the relay's 2 MiB response. Consumers can pin the published multi-platform digest to select an exact image build.

For the first customer release, confirm redistribution with the runtime owners and verify an anonymous pull of the GHCR package on both platforms.
