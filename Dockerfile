# syntax=docker/dockerfile:1

FROM golang:1.23 AS builder
WORKDIR /app

ENV CGO_ENABLED=1

RUN apt-get update && \
    apt-get install -y gcc g++ libc6-dev sqlite3 libsqlite3-dev

COPY go.mod go.sum ./
RUN go mod download

# Copy project files
COPY . .

RUN go build -o app main.go

FROM debian:bookworm-slim
WORKDIR /app

# Install certs
RUN apt-get update && apt-get install -y ca-certificates sqlite3 && update-ca-certificates

# Copy binary
COPY --from=builder /app/app .

# Copy database directory
RUN mkdir -p /app/database
COPY --from=builder /app/database/GraduateEmploymentSurvey.db /app/database/

# Env file
COPY .env.example .env

EXPOSE 8081

CMD ["./app"]
