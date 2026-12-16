
FROM golang:1.27-alpine3.25 AS builder

RUN apk add --no-cache git gcc musl-dev make

ENV GO111MODULE=on \
    GOOS=linux \
    GOARCH=amd64 \
    CGO_ENABLED=0

WORKDIR /build

COPY . /build

RUN make vendor
RUN make build

FROM alpine:3.25

RUN apk add --no-cache ca-certificates

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

COPY --from=builder /build/out/bin/gowt .
COPY --from=builder /build/templates ./templates

RUN chown -R appuser:appgroup /app

USER appuser

ENTRYPOINT ["./gowt"]
