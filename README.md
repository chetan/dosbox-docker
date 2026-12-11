# DOSBox — Hardened Debian 13 (trixie-slim) Container Image

[![Daily CI](https://github.com/dgcosenza/dosbox-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/dosbox-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/dosbox-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/dosbox-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/dosbox-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/dosbox-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/dosbox-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/dosbox-docker/actions/workflows/public-check.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/dosbox-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/dosbox-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/17265/badge)](https://www.bestpractices.dev/projects/17265)

[![Trivy + Grype: 0 Fixable CVEs](https://img.shields.io/badge/Trivy%20%2B%20Grype-0%20fixable%20CVEs-brightgreen?logo=trivy&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/security/code-scanning)
[![Signed: Cosign OIDC](https://img.shields.io/badge/signed-Cosign%20OIDC-blueviolet)](https://github.com/dgcosenza/dosbox-docker#supply-chain-verification)
[![SLSA Build L3](https://img.shields.io/badge/SLSA-Build%20L3-brightgreen)](https://github.com/dgcosenza/dosbox-docker/attestations)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/dosbox-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/dosbox-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/dosbox-docker?label=version&logo=github)](https://github.com/dgcosenza/dosbox-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/dosbox-docker?label=released&logo=github)](https://github.com/dgcosenza/dosbox-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/dosbox-docker?logo=github)](https://github.com/dgcosenza/dosbox-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/dosbox?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/dosbox)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/dosbox/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/dosbox)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/pkgs/container/dosbox)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/dosbox-docker/blob/main/LICENSE)
[![Upstream License](https://img.shields.io/badge/upstream-GPL--2.0--or--later-green?logo=opensourceinitiative&logoColor=white)](https://www.dosbox.com/)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/dosbox-docker?logo=github)](https://github.com/dgcosenza/dosbox-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)

A hardened multi-arch **DOSBox** browser-accessible Web Desktop container built on **Debian 13 (`trixie-slim`)** with TigerVNC, Openbox, SHA-256-verified static noVNC `1.7.0`, and NGINX HTTP/HTTPS reverse proxy. Maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/dosbox`](https://hub.docker.com/r/dgcosenza/dosbox)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/dosbox`](https://github.com/dgcosenza/dosbox-docker/pkgs/container/dosbox) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/dosbox`](https://gitlab.com/dgcosenza/containers/container_registry/13089868) (identical signed digest)
- **Source Repository:** [`dgcosenza/dosbox-docker`](https://github.com/dgcosenza/dosbox-docker)

## Overview

`dgcosenza/dosbox` packages **DOSBox** (`0.74-3`) on **Debian 13 (`trixie-slim`)** inside a hardened browser-accessible TigerVNC + Openbox + noVNC `1.7.0` + NGINX (`:3000` HTTP / `:3001` HTTPS) desktop, automatically mounting `/dos` as drive `C:` on startup.

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| DOSBox | `0.74-3` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Uncompressed size (per arch) | `amd64: 237.4 MB, arm64: 654.1 MB` |
| Last verified build (UTC) | `2026-12-10` |
| Published multi-arch digest | `dgcosenza/dosbox@sha256:45ee66aa452c4b062c07c234319a7ce8fd982b781f63d6695d70797a8622a2db` |
| GHCR mirror | `ghcr.io/dgcosenza/dosbox@sha256:45ee66aa452c4b062c07c234319a7ce8fd982b781f63d6695d70797a8622a2db` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/dosbox@sha256:45ee66aa452c4b062c07c234319a7ce8fd982b781f63d6695d70797a8622a2db` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (48 upstream-unfixed) |
<!-- versions:end -->

## Supported Tags

Identical signed multi-arch digests are published to **Docker Hub** (`dgcosenza/dosbox`), **GHCR** (`ghcr.io/dgcosenza/dosbox`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/dosbox`).

| Tag | Policy | Description |
| --- | --- | --- |
| `latest` | Moving | Latest verified multi-arch build passing all CVE, Dive, and smoke gates. |
| `<version>` (e.g. `0.74.3`) | Moving | Latest verified build for that upstream release. |
| `<version>-<YYYYMMDD>` | **Immutable** | Date-stamped daily security rebuild. |
| `sha-<short>` | **Immutable** | Git commit tag from this repository. |

Pin production deployments by immutable digest: `dgcosenza/dosbox@sha256:<digest>` or `ghcr.io/dgcosenza/dosbox@sha256:<digest>`.

## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Native x86_64 build, smoke test, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |
| `linux/arm64` | **Published & natively tested** | Native ARM64 build, smoke test, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |

## Quick Start

> **Volume ownership note:** `docker-compose.example.yml` defaults to a named Docker volume so non-root runtime permissions (`1000:1000`) are initialized automatically; if switching to a host bind mount, pre-create the directory owned by `1000:1000` before `docker compose up -d`.

```bash
docker run -d --name dosbox --restart unless-stopped \
  --security-opt no-new-privileges:true --shm-size 1g \
  -p 127.0.0.1:3000:3000 -p 127.0.0.1:3001:3001 \
  -e PUID=1000 -e PGID=1000 -e TZ=Etc/UTC \
  -v dosbox_config:/config \
  dgcosenza/dosbox:latest
```

## Compose Example

See [`docker-compose.example.yml`](https://github.com/dgcosenza/dosbox-docker/blob/main/docker-compose.example.yml):

```yaml
services:
  dosbox:
    image: dgcosenza/dosbox:latest
    container_name: dosbox
    restart: unless-stopped
    shm_size: "1gb"
    security_opt:
      - no-new-privileges:true
    ports:
      - "127.0.0.1:3000:3000"
      - "127.0.0.1:3001:3001"
    environment:
      PUID: "1000"
      PGID: "1000"
      TZ: "Etc/UTC"
      TITLE: "DOSBox"
      CUSTOM_USER: "admin"
      PASSWORD_FILE: "/run/secrets/dosbox_password"
    secrets:
      - dosbox_password
    volumes:
      - dosbox_config:/config
      - dosbox_dos:/dos
secrets:
  dosbox_password:
    file: ./secrets/dosbox_password.txt
volumes:
  dosbox_config:
  dosbox_dos:
```

## Configuration

| Variable | Default | Description |
| --- | --- | --- |
| `PUID` / `PGID` | `1000` / `1000` | UID and GID mapped to the desktop user `abc`. |
| `CUSTOM_USER` | `abc` | Username when HTTP Basic Authentication is enabled. |
| `PASSWORD` / `PASSWORD_FILE` | *(empty)* | Optional password or Docker secret path enabling HTTP Basic Auth on `:3000` / `:3001`. |
| `SCREEN_WIDTH` / `SCREEN_HEIGHT` | `1440` / `900` | Initial virtual display geometry (`AcceptSetDesktopSize=1` resizes dynamically). |
| `TITLE` | `DOSBox` | Browser tab title in the noVNC web client. |
| `TZ` | `Etc/UTC` | Container timezone. |
| `VNC_LOCALHOST` | `yes` | Restrict TigerVNC to container loopback. Set to `no` to allow direct connections. |
| `DOS_DRIVE_MOUNTS` | *(empty)* | Comma-separated extra drives. `D` maps to `/dos`; `E=/games` maps to an existing container directory. Use `A`, `B`, or `D`–`X`. |

**Ports:** `3000/tcp` (HTTP noVNC), `3001/tcp` (HTTPS noVNC), `5900/tcp` (direct VNC). **Volumes:** `/config`, `/dos`. **User:** `abc` (`PUID:PGID`, default `1000:1000` via `setpriv`). **PID 1:** `tini`.

The default `C:` drive still maps to `/dos`. Extra drives are mounted before the commands in `/config/dosbox.conf`, which stays unchanged. The mapping paths are inside the container:

```bash
docker run --rm \
  -v dosfiles:/dos -v games:/games -v tools:/tools \
  -e DOS_DRIVE_MOUNTS='D,E=/games,F=/tools' \
  dosbox-staging:local
```

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD ["sh", "-c", "curl -sk -o /dev/null -w '%{http_code}' --max-time 5 https://127.0.0.1:3001/ | grep -qE '^(200|301|302|401)$'"]
```

Probes `https://127.0.0.1:3001/` and verifies TLS + NGINX + noVNC readiness (`200` or `401` when Basic Auth is active).

## Web Desktop Architecture & Authentication

1. Connect over HTTPS at `https://127.0.0.1:3001/` (or place behind a TLS reverse proxy on `:3000`).
2. Provide `PASSWORD_FILE=/run/secrets/...` to enforce bcrypt HTTP Basic Authentication via NGINX.

## Supply-Chain Verification

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/dosbox-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/dosbox:latest

# Identical signed digests are also verifiable on Docker Hub (dgcosenza/dosbox:latest) and GitLab (registry.gitlab.com/dgcosenza/containers/dosbox:latest)

gh attestation verify oci://ghcr.io/dgcosenza/dosbox:latest --owner dgcosenza
```

## Security

- **0 fixable vulnerabilities of any severity:** Hard-gated in CI by **Trivy** (`UNKNOWN`–`CRITICAL`, `--ignore-unfixed`, exit 1) and **Grype** on the Syft SPDX SBOM (`--only-fixed --fail-on negligible`) on both `amd64` and `arm64`.
- **Hardened runtime:** Runs under `tini` PID 1 with least-privilege capabilities and `no-new-privileges:true`.
- Report issues via [`SECURITY.md`](https://github.com/dgcosenza/dosbox-docker/blob/main/SECURITY.md).

## Build Locally

```bash
docker buildx build --platform linux/amd64 --load -t dgcosenza/dosbox:local .
./tests/smoke.sh dgcosenza/dosbox:local
```

### DOSBox-X variant

Use `DOSBOX_VARIANT=x` to build [DOSBox-X 2026.12.01](https://github.com/joncampbell123/dosbox-x/releases/tag/dosbox-x-v2026.12.01). It uses the same desktop, `/config/dosbox.conf`, and `/dos` mount as the default DOSBox image.

```bash
docker build --build-arg DOSBOX_VARIANT=x -t dosbox-x:local .
```

### DOSBox Staging variant

Use `DOSBOX_VARIANT=staging` to install the official [DOSBox Staging 0.83.1](https://github.com/dosbox-staging/dosbox-staging/releases/tag/v0.83.1) Linux release. Upstream provides the release archive for `linux/amd64`. This variant uses the same desktop, `/config/dosbox.conf`, and `/dos` mount.

```bash
docker build --platform linux/amd64 --build-arg DOSBOX_VARIANT=staging -t dosbox-staging:local .
```

### Direct VNC on the LAN

For any locally built variant, set `VNC_LOCALHOST=no` and publish port `5900` to use a native VNC viewer:

```bash
docker run --rm -e VNC_LOCALHOST=no -p 5900:5900 dosbox-x:local
```

Connect to the Docker host’s LAN IP on port `5900`. Direct VNC is unauthenticated; `PASSWORD` and `PASSWORD_FILE` apply only to the web interface.

## Update Policy

[`.github/workflows/daily.yml`](https://github.com/dgcosenza/dosbox-docker/blob/main/.github/workflows/daily.yml) runs daily at **05:56 UTC** with `--no-cache`: refreshes the `debian:13.8-slim` digest and OS security patches, runs smoke + Dive + Trivy + Grype gates on `amd64` and `arm64`, publishes identical Cosign-signed SLSA L3 digests to Docker Hub, GHCR, and GitLab Container Registry, creates a signed GitHub Release, syncs docs & Docker Hub overview, and manages a single `ci-failure` issue.

## Design Decisions

- **Auto-mounted `C:` drive & X11 keyboard scancode compatibility:** Pre-seeds `usescancodes=false` and `mount c /dos` in `/config/dosbox.conf` for TigerVNC keyboard compatibility.
- **Non-root execution:** Runs as `abc` (`1000:1000`).

## License

Packaging, scripts, workflows, and documentation (`packaging: MIT`, `upstream: GPL-2.0-or-later`) are licensed under the [MIT License](https://github.com/dgcosenza/dosbox-docker/blob/main/LICENSE) — copyright **Daniel G. Cosenza from FNX Labs**. Third-party upstream notices: [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/dosbox-docker/blob/main/THIRD-PARTY-NOTICES.md).

## Credits

Maintained by **Daniel G. Cosenza from FNX Labs**. Upstream project: [dosbox-staging/dosbox-staging](https://www.dosbox.com/).
