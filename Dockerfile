FROM golang:1.26-bookworm AS builder

WORKDIR /src/backend
COPY backend/go.mod backend/go.sum ./
RUN go mod download

COPY backend/ ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/code-visualizer .

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    python3 \
    openjdk-17-jdk-headless \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=builder /out/code-visualizer /app/code-visualizer
COPY backend/tracer /app/tracer
COPY frontend /app/frontend

ENV PORT=10000
EXPOSE 10000

CMD ["/app/code-visualizer"]
