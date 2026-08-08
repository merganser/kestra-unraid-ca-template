# Community Applications submission checklist

## 1. Test locally

Copy `templates/kestra.xml` to:

```text
/boot/config/plugins/community.applications/private/kestra/kestra.xml
```

Open Community Applications and verify the app appears under **Private**.

Validate:

- Image pulls successfully.
- Web UI opens on the mapped 8080 port.
- PostgreSQL connection succeeds.
- A test flow persists across Kestra restarts.
- Local storage persists under `/mnt/user/appdata/kestra/storage`.
- Docker-based script task works.
- Basic authentication is enabled.
- Reboot Unraid and verify Kestra reconnects to PostgreSQL.

## 2. Publish GitHub repository

Recommended public repository:

```text
rmead_mpc/kestra-unraid-ca-template
```

Before publishing, replace `rmead_mpc` in the XML.

## 3. Create an Unraid support thread

The template should have a support location where Unraid users can report installation/template issues. Put that URL in `<Support>`.

## 4. Final template hygiene

Check:

- `<Container version="2">`
- Official image: `kestra/kestra:latest`
- Correct project and registry URLs
- WebUI uses the **container port** token: `[PORT:8080]`
- No secrets/passwords committed
- Appdata paths are under `/mnt/user/appdata/kestra`
- Docker socket security warning is visible
- PostgreSQL dependency is clearly described
- Template URL points to the raw GitHub XML

## 5. Submit to Community Applications

Use the current Unraid Community Applications publication/support thread and provide:

- Public GitHub template-repository URL
- App name: Kestra
- Project URL
- Docker image
- Unraid support-thread URL
- Short statement that this template wraps the official Kestra image

Community Applications periodically processes templates. If the app does not appear after the feed processes, inspect **Apps → Statistics → Template Errors / Invalid Templates**.

## 6. Maintenance

This template tracks `kestra/kestra:latest`. That makes normal Kestra upgrades available through Unraid Docker image updates.

For more deterministic production operation, consider pinning a Kestra version after initial testing and update deliberately.
