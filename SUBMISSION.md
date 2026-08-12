# Community Applications submission checklist

## 1. Test locally

Copy `templates/kestra.xml` to `/boot/config/plugins/community.applications/private/kestra/kestra.xml`, open Apps, and find it under **Private**.

Validate that:

- The pinned GHCR image pulls successfully.
- The Web UI opens on mapped port 8080 and basic authentication is enabled.
- PostgreSQL connects and a test flow survives container and Unraid restarts.
- Data persists under `/mnt/user/appdata/kestra`.
- The health state becomes healthy.
- A Docker task works when, and only when, the optional socket is enabled.
- Files under appdata have the configured PUID/PGID.

## 2. Confirm publication details

- Repository: `merganser/kestra-unraid-ca-template`
- Package: `ghcr.io/merganser/kestra-unraid`
- `<Support>` points to a usable issue tracker or Unraid support thread.
- Raw template and icon URLs resolve from the default branch.

## 3. Final template hygiene

- `<Container version="2">` is present.
- The wrapper image is pinned to a published release.
- The Dockerfile is pinned to the matching official `kestra/kestra` release.
- The Web UI uses `[PORT:8080]`.
- No secrets or passwords are committed.
- Docker socket access is optional and its warning is visible.
- PostgreSQL and custom-network requirements are documented.
- The image is publicly pullable before the XML is submitted.

## 4. Submit to Community Applications

Provide the public template repository, app/project/package URLs, support URL, and a short statement that this thin image wraps the official Kestra OSS image.

If ingestion fails, inspect **Apps → Statistics → Template Errors / Invalid Templates**.

## 5. Maintenance

The template and upstream base are intentionally version-pinned. For each Kestra upgrade, update and test every pinned version reference, publish the matching repository tag, then update the XML only after the image exists.
