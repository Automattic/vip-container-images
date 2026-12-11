FROM gcr.io/distroless/cc-debian13:latest@sha256:d3060f1f46d2e4b2e11b5dfc1244df4402ec9f3e3cc2ecca5eae6bd1ee76890a

ARG TARGETARCH
COPY --chmod=0755 bin/${TARGETARCH}/edge-workers-runtime /usr/local/bin/edge-workers-runtime
COPY runtime.yaml /etc/edge-workers.yaml

WORKDIR /workers
WORKDIR /sockets
ENV RUNTIME_DIRECTORY=/sockets
ENTRYPOINT ["/usr/local/bin/edge-workers-runtime"]
CMD ["--config", "/etc/edge-workers.yaml"]
