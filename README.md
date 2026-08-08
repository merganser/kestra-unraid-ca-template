# Kestra for Unraid Community Applications

This repository contains an Unraid Community Applications-compatible Docker template for the official Kestra image.

## What this is

This repository **does not build or fork Kestra**. It wraps the official `kestra/kestra:latest` image in an Unraid DockerMan/Community Applications XML template.

The template is designed for a durable home-server installation:

- PostgreSQL repository and queue
- Local persistent Kestra storage under Unraid `appdata`
- Kestra standalone server
- Web UI on port 8080
- Management endpoint on port 8081
- Docker socket access for Docker-based tasks
- Configurable basic authentication
- Configurable JVM heap/timezone

## Recommended Docker networking

Create a user-defined Docker network:

```bash
docker network create kestra-net
```

Attach your existing PostgreSQL container to it **without removing its current network(s)**:

```bash
docker network connect kestra-net <postgres-container-name>
```

Then configure the Kestra container to use `kestra-net` as its primary network and use the PostgreSQL container name in the JDBC URL:

```text
jdbc:postgresql://<postgres-container-name>:5432/kestra
```

A Docker container can be attached to multiple networks, so your existing Immich-to-PostgreSQL connectivity can remain unchanged.

## Test privately on Unraid

Unraid 6.10+ removed the old Template Repositories UI. For local/private CA testing, copy the XML to:

```text
/boot/config/plugins/community.applications/private/kestra/kestra.xml
```

Then open **Apps** and look in the **Private** category.

Helper:

```bash
bash scripts/install-private-template.sh
```

## Preparing this repository for GitHub

Replace every occurrence of:

```text
rmead_mpc
```

with the GitHub account/org that will own the repository.

The recommended repository name is:

```text
kestra-unraid-ca-template
```

The repository must be public for Community Applications ingestion.

## Community Applications publication

After testing the template:

1. Publish this repository publicly on GitHub.
2. Create an Unraid support thread for the template.
3. Update `<Support>` in `templates/kestra.xml` to that support-thread URL.
4. Confirm `<TemplateURL>` resolves to the raw XML on the public GitHub repository.
5. Submit the template repository to the current Unraid Community Applications publishing thread/process.
6. Check CA **Statistics → Template Errors / Invalid Templates** after feed processing if it does not appear.

See `SUBMISSION.md` for the publication checklist.

## Security note

Mounting `/var/run/docker.sock` gives the Kestra container very powerful control over the Docker host. This is needed for Docker-based workflow tasks, but it should be treated as host-level privilege. Protect Kestra authentication, do not run untrusted flows/plugins, and avoid exposing the UI directly to the public Internet.

## Official references

- Kestra: https://kestra.io/
- Kestra Docker Compose/PostgreSQL docs: https://kestra.io/docs/installation/docker-compose
- Kestra configuration basics: https://kestra.io/docs/configuration/configuration-basics
- Unraid container management: https://docs.unraid.net/unraid-os/using-unraid-to/run-docker-containers/managing-and-customizing-containers/


> The included `templates/img/kestra.png` is a simple community-template icon, not the official Kestra brand mark.
