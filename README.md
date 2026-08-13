# Kestra for Unraid

This repository builds a thin, Unraid-focused image on top of the official **Kestra OSS** image and provides a Community Applications template. It adds packaging and startup behavior only; Kestra itself and its bundled plugins remain upstream.

## What the wrapper adds

- One persistent `/config` volume:
  - `/config/kestra/application.yml` — generated runtime configuration
  - `/config/storage` — Kestra internal storage
  - `/config/tmp` — task working files
- Friendly environment variables instead of fragile nested Micronaut environment keys
- PostgreSQL repository and queue configuration
- A configurable default script runner, with safe Process execution out of the box
- PUID/PGID/UMASK-aware file ownership
- Optional Docker socket discovery and group access
- A container healthcheck using Kestra's management endpoint on port 8081
- Multi-architecture GHCR publishing for `linux/amd64` and `linux/arm64`

## Install on Unraid

Use `templates/kestra.xml` as a private template while testing, or install it from Community Applications after publication. The image is version-pinned so an Unraid update does not silently move Kestra to a new release.

Create a custom Docker network and attach both Kestra and PostgreSQL. In Unraid's advanced view, set Kestra's network to that network, then use the PostgreSQL container name in the JDBC URL:

```text
jdbc:postgresql://postgres:5432/kestra
```

The PostgreSQL database and user must already exist. The wrapper does not manage PostgreSQL itself.

## Required settings

| Variable | Purpose |
| --- | --- |
| `POSTGRES_URL` | PostgreSQL JDBC URL |
| `POSTGRES_USERNAME` | Kestra database user |
| `POSTGRES_PASSWORD` | Kestra database password |
| `KESTRA_ADMIN_USERNAME` | Basic-auth username (an email address is recommended) |
| `KESTRA_ADMIN_PASSWORD` | Basic-auth password |
| `KESTRA_URL` | Public URL Kestra uses when creating links |

Common optional variables are `PUID=99`, `PGID=100`, `UMASK=022`, `JAVA_OPTS`, `KESTRA_ANONYMOUS_USAGE=true`, `KESTRA_SCRIPT_RUNNER=process`, and `KESTRA_DOCKER_VOLUME_ENABLED=false`.

## Script runner modes

The Unraid template defaults `KESTRA_SCRIPT_RUNNER` to `process`. This makes Kestra's tutorial and other script tasks work immediately without granting access to the Unraid Docker daemon. The generated setting is a non-forced global plugin default, so any flow can still select a different task runner explicitly.

Available modes:

| Mode | Behavior |
| --- | --- |
| `process` | Safe default. Script tasks execute as child processes inside the Kestra container. Only tools installed in that image are available. |
| `docker` | Script tasks use isolated Docker containers. The wrapper requires `/var/run/docker.sock`, grants the runtime user access to its group, and sets `DOCKER_HOST=unix:///var/run/docker.sock`. |
| `native` | Adds no global runner default and preserves Kestra's upstream behavior, which currently defaults script tasks to Docker. |

The default is not forced. For example, a flow can use Docker while the installation default remains Process:

```yaml
taskRunner:
  type: io.kestra.plugin.scripts.runner.docker.Docker
```

### Bring your own application.yml

The default `KESTRA_CONFIG_MODE=generated` rewrites the managed YAML atomically at each start so Unraid setting changes take effect. To maintain the file yourself, place it at `/config/kestra/application.yml` and set:

```text
KESTRA_CONFIG_MODE=existing
```

See `application.yaml.example` for the generated shape.

## Enabling the Docker runner

Docker tasks are disabled by default. To make Docker the installation-wide default:

1. Add a Path in the Unraid template from `/var/run/docker.sock` on the host to the same container path.
2. Set **Default Script Runner** to `docker`.
3. Set `KESTRA_DOCKER_VOLUME_ENABLED=true` only when flows need to bind-mount host paths into task containers.

At startup, the wrapper detects the socket's numeric group and adds the runtime user to it. It refuses to start in Docker mode if the socket is missing, avoiding a running installation whose script tasks are guaranteed to fail. This avoids requiring the whole Kestra process to run as root. Docker socket access is nevertheless equivalent to host-level control. Only run trusted flows and plugins.

## Image versions and updates

`Dockerfile` pins the upstream base with `KESTRA_VERSION` (currently `v1.3.20`). Release tags in this repository publish matching immutable tags such as:

```text
ghcr.io/merganser/kestra-unraid:v1.3.20
```

The `latest` tag is also published for convenience, but the Unraid XML deliberately uses a version tag. To upgrade Kestra, update the Dockerfile default, CI build argument, template image tag, and release notes; test; then create the matching Git tag.

## Local build and test

```bash
docker build -t kestra-unraid:test .
bash tests/entrypoint-test.sh kestra-unraid:test
```

GitHub Actions validates the XML and scripts, performs the entrypoint/permissions test, checks both supported architectures, and publishes build provenance plus an SBOM to GHCR.

## Private Community Applications testing

Copy the template to:

```text
/boot/config/plugins/community.applications/private/kestra/kestra.xml
```

The included `scripts/install-private-template.sh` performs that copy when run on Unraid.

## Health and troubleshooting

Docker checks `http://127.0.0.1:8081/health`. A healthy response includes PostgreSQL connectivity. Inspect container logs if the state remains `starting` or becomes `unhealthy`. The most common causes are an unreachable PostgreSQL hostname, incorrect credentials, or containers not sharing a Docker network.

## References

- [Kestra Docker installation](https://kestra.io/docs/installation/docker)
- [Kestra with PostgreSQL](https://kestra.io/docs/installation/docker-compose)
- [Kestra monitoring and health checks](https://kestra.io/docs/administrator-guide/monitoring)
- [Unraid container management](https://docs.unraid.net/unraid-os/using-unraid-to/run-docker-containers/managing-and-customizing-containers/)

Kestra is licensed by its upstream authors under Apache-2.0. This repository's wrapper files do not modify or replace Kestra.
