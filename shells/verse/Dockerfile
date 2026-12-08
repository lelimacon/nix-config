# Builds the `reverse` Verse toolchain (https://github.com/TimMikeladze/reverse).
# Unofficial and unvetted, hence built and run in a container.
FROM rust:1-slim-trixie AS build
ARG REVERSE_REV
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
RUN git clone https://github.com/TimMikeladze/reverse /src && git -C /src checkout "$REVERSE_REV"
WORKDIR /src
# CLI only, the Bevy crate needs extra system libraries.
RUN cargo build --release --locked -p reverse-cli

FROM debian:trixie-slim
COPY --from=build /src/target/release/reverse /usr/local/bin/reverse
RUN useradd -m verse
USER verse
WORKDIR /work
ENTRYPOINT ["reverse"]
