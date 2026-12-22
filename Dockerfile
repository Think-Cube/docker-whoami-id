FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS build

ARG TARGETOS
ARG TARGETARCH

ENV CGO_ENABLED=0

WORKDIR /src

COPY go.mod *.go ./

# Vet and test on the build platform, then cross-compile a static binary for the target.
RUN go vet ./... && \
    go test ./... && \
    GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags="-s -w" -o /out/whoami .

FROM scratch

LABEL org.opencontainers.image.title="whoami-id" \
      org.opencontainers.image.description="Tiny HTTP server that answers with the container's hostname" \
      org.opencontainers.image.vendor="Think-Cube" \
      org.opencontainers.image.authors="contact@thinkcube.dev" \
      org.opencontainers.image.licenses="MIT"

COPY --from=build /out/whoami /whoami

ENV PORT=8000

EXPOSE 8000

USER 10001:10001

ENTRYPOINT ["/whoami"]
