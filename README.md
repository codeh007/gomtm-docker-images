# gomtm-docker-images

Public base Docker images for gomtm-related services and AI-agent sandboxes.

This repository owns the reusable runtime base image. Application repositories should build their service images from the published base image instead of embedding a gomtm project Dockerfile or calling `gomtm install ...` during image build.

## Images

GitHub Actions publishes:

```text
docker.io/gitgit188/gomtm:latest
docker.io/gitgit188/gomtm:<git-sha>
docker.io/gitgit188/gomtm:vX.Y.Z
```

## What is included

The base image is intentionally generic:

- Ubuntu 24.04
- non-root `code` user with passwordless sudo
- common CLI/network/build tools
- Node.js via nvm
- Go toolchain
- Python 3 + uv
- Docker CLI and Compose plugin
- VNC/Xvfb/browser support packages
- OpenClaw CLI
- OpenAI Codex CLI
- Hermes Agent CLI

It does not include gomtm application source, gomtm server entrypoints, service-specific secrets, or app runtime data.

## Build locally

```bash
docker build -t gitgit188/gomtm:local .
docker run --rm gitgit188/gomtm:local bash -lc 'node --version && go version && uv --version && docker --version && codex --version && hermes --version && command -v hermes-agent'
```

## Use as a base image

```dockerfile
FROM docker.io/gitgit188/gomtm:latest

USER root
# install app-specific packages and copy app files here
USER code
```

Service images should keep only their own app packaging logic. If a service requires PostgreSQL, Redis, or other daemons, install them explicitly in the service image or compose them as separate services.
