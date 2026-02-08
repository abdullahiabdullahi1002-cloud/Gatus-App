# Build Stage
FROM golang:1.25-alpine AS builder
WORKDIR /app

ENV CGO_ENABLED=0 GOOS=linux GOARCH=amd64
RUN apk add --no-cache ca-certificates

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN go build -trimpath -ldflags="-s -w" -o gatus .

# Runtime Stage
FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=builder /app/gatus /gatus
COPY --from=builder /app/config.yaml /config/config.yaml
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt

ENV GATUS_CONFIG_PATH=/config/config.yaml
ENTRYPOINT ["/gatus"]
