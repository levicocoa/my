# Emby on Railway

A minimal Railway-ready host for the **official Emby Server Docker image** (`emby/embyserver`). It keeps Emby's setup and playback experience intact; this repository is only the container/deployment wrapper.

## Deploy to Railway

1. Push this repository to GitHub, then in Railway create a project and add a service from this GitHub repository. Railway detects the root `Dockerfile` and builds the official `emby/embyserver:latest` image.
2. In the Emby service's **Settings → Networking**, generate a public domain and set its target port to **8096**. Railway terminates HTTPS at the public domain and forwards traffic to Emby's HTTP listener.
3. In **Settings → Volumes**, attach persistent volumes to the Emby service:
   - Mount **`/config`** for Emby's server configuration, users, libraries, and database.
   - Mount **`/mnt/share1`** for your TV/movie files. You can use a different mount path, but then select that path when adding libraries in Emby.
4. Deploy, open the generated HTTPS domain, and finish Emby's first-run wizard. Add a TV library and point it at `/mnt/share1` (or a subfolder such as `/mnt/share1/TV`).
5. Install the Emby app on your TV and connect it to the Railway public URL. Sign in with the Emby account you create during setup. If the TV app does not discover the server automatically, enter the URL manually.

**Keep `/config` on a persistent volume.** Without it, server setup and library metadata can be lost when Railway replaces the container. Keep your `/config` volume backed up separately.

### Put your media on Railway

The media mount is an empty persistent volume; Railway does not copy files from your computer into it automatically. Populate it using a transfer workflow you control (for example, download files directly into the mounted path from a shell in the running service, or use an uploader you trust). Keep the mount private and only add media you have the rights to store and stream. Avoid putting media in the image or repository: image rebuilds are not persistent storage and large media files make deployments impractical.

Railway storage and network transfer are subject to your Railway plan and limits. A Railway-hosted server is remote from your home network; it does not automatically see USB drives or files on your home computer.

## Local Docker test

For a quick local test, put media under `./media` (for example `./media/TV`) and run:

```sh
docker compose up -d --build
```

Open <http://localhost:8096>. The Compose setup persists configuration in a named Docker volume and mounts local media read-only at `/mnt/share1`. To stop it, run `docker compose down` (the named config volume remains).

## Notes

- Emby listens on HTTP port **8096**. Port 8920 is optional and is not exposed here because Railway's public HTTPS endpoint handles TLS.
- Railway's containers generally do not provide access to a GPU or `/dev/dri`; hardware transcoding should not be expected. Direct play avoids server-side transcoding where possible.
- This uses the upstream `latest` image tag, so a later redeploy may pull a newer Emby release. Check Emby's release notes before upgrading if you need tightly controlled versions.
- Emby is a third-party product. Review its licensing and feature requirements, especially before relying on transcoding or other premium features.
