FROM gcr.io/distroless/cc-debian12:latest@sha256:e5d81ddde149641e2a9ba55be4545bc125c67de07508b03ba4c22e6eb0ded5aa

ARG TARGETARCH
COPY --chmod=0755 bin/${TARGETARCH}/edge-workers-runtime /usr/local/bin/edge-workers-runtime
COPY runtime.yaml /etc/edge-workers.yaml

WORKDIR /workers
WORKDIR /sockets
ENV RUNTIME_DIRECTORY=/sockets
ENTRYPOINT ["/usr/local/bin/edge-workers-runtime"]
CMD ["--config", "/etc/edge-workers.yaml"]
