# Carbon's nightly toolchain (https://github.com/carbon-language/carbon-lang),
# which is only published for x86_64 Linux, hence run in a container on macOS.
FROM debian:trixie-slim
ARG CARBON_VERSION
ARG CARBON_SHA256
# C library files for linking (crt1.o, libc.so, ...).
RUN apt-get update && apt-get install -y --no-install-recommends libc6-dev \
 && rm -rf /var/lib/apt/lists/*
ADD --checksum=sha256:${CARBON_SHA256} \
  https://github.com/carbon-language/carbon-lang/releases/download/v${CARBON_VERSION}/carbon_toolchain-${CARBON_VERSION}.tar.gz \
  /tmp/carbon.tar.gz
RUN mkdir /opt/carbon \
 && tar -xzf /tmp/carbon.tar.gz -C /opt/carbon --strip-components=1 \
 && rm /tmp/carbon.tar.gz \
 && ln -s /opt/carbon/bin/carbon /usr/local/bin/carbon
WORKDIR /work
