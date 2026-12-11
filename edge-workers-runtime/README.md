# Edge Workers runtime

This image runs VIP Edge Workers in a local development environment. It packages the two prebuilt Linux executables in `bin/`. Docker chooses the one for the engine's architecture.

After publication, pull the image for this runtime revision with the following command.

```sh
docker pull ghcr.io/automattic/vip-container-images/edge-workers-runtime:23ff383f323e
```

Mount compiled workers read-only at `/workers/<numeric-site-id>/<worker-name>.wasm`. Share a writable volume at `/sockets` with the HTTP relay. The runtime accepts HTTP on `client.sock` and `origin.sock` and forwards upstream requests to the relay's `return-client.sock` and `return-origin.sock` in the same volume. Send `SIGHUP` after changing workers. TCP port 9090 serves health and metrics.

## Updating the artifacts

Replace both executables with builds of the same upstream `Automattic/edge-workers` revision. Record the full Git SHA in `REVISION` and update `SHA256SUMS` and the pull example. CI checks the files, starts each image on its native architecture, and checks the revision reported by the running binary. The image tag uses the first 12 characters of the runtime revision. Consumers can pin the published multi-platform digest to select an exact image build.

For the first customer release, confirm redistribution with the runtime owners and verify an anonymous pull of the GHCR package on both platforms.
