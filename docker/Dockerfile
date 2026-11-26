FROM debian:bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl tar \
  && rm -rf /var/lib/apt/lists/*

ARG VERSION=1.1.0
ARG TARGETARCH=amd64

RUN curl -fsSL -o /tmp/podstack.tar.gz \
      "https://github.com/Podstack-ai/podstack-cli-releases/releases/download/v${VERSION}/podstack_linux_${TARGETARCH}.tar.gz" \
  && tar -xzf /tmp/podstack.tar.gz -C /usr/local/bin \
  && chmod 0755 /usr/local/bin/podstack \
  && rm /tmp/podstack.tar.gz

ENTRYPOINT ["podstack", "mcp", "serve"]
