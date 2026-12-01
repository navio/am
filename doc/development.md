---
title: Development
description: Build, test, and contribute to Alias Manager.
---

# Development

## Prerequisites

- Go 1.25.5 or later

## Build and test

```bash
go mod download
go build -o am
go test ./...
```

For coverage:

```bash
go test ./... -cover
```

## Project structure

```
am/
├── cmd/          # CLI commands
├── internal/     # alias logic, dotfile I/O, shell detection
└── main.go       # entry point
```

## Homebrew releases

Maintainers should follow the [Homebrew release maintenance guide](https://github.com/navio/am/blob/main/HOMEBREW_RELEASE.md). It verifies the release archive checksum and keeps the public tap formula synchronized.

## Contributing

1. Fork and branch (`git checkout -b feature/your-topic`).
2. Make changes and add tests where useful.
3. Run `go test ./...` before opening a PR.
4. Submit a PR to `main` on GitHub.
