# Emby on Railway

A minimal Railway-ready host for the **official Emby Server Docker image** (`emby/embyserver`). It keeps Emby's setup and playback experience intact; this repository is only the container/deployment wrapper.

## Deploy to Railway

1. Push this repository to GitHub, then in Railway create a project and add a service from this GitHub repository. Railway detects the root `Dockerfile` and builds the official `emby/embyserver:latest` image.
2. In the Emby service's **Settings → Networking**, generate a public domain and set its target port to **8096**. Railway terminates HTTPS at the public domain and forwards traffic to Emby's HTTP listener.
3. In **Settings → Volumes**, attach **one** persistent volume to the Emby service, mounted at **`/config`**. Railway allows one volume per service; this single volume stores both Emby's settings and your media.
4. Deploy, open the generated HTTPS domain, and finish Emby's first-run wizard. Add a TV library and point it at **`/config/media/TV`** (or the folder where you upload your shows).
5. Install the Emby app on your TV and connect it to the Railway public URL. Sign in with the Emby account you create during setup. If the TV app does not discover the server automatically, enter the URL manually.

**Keep the `/config` volume.** It contains Emby's server setup, users, library metadata, and your media. Keep it backed up separately. Railway mounts volumes as root; if the container reports volume permission errors, set the Railway service variable `RAILWAY_RUN_UID=0` so the image can initialize its volume permissions.

### Upload your media from your computer

Railway does support copying files to a volume; it just does not bundle your computer's files into a GitHub deployment. The Railway CLI can upload them directly to the mounted volume:

1. Install and authenticate the [Railway CLI](https://docs.railway.com/cli), then link it to this project and Emby service (`railway link`).
2. Find the volume name with `railway volume list`.
3. From the folder containing your local media directory, upload it into the volume:

   ```sh
   railway volume files --volume YOUR_VOLUME_NAME upload ./media /media
   ```

   This places local `./media` contents under `/config/media` in Emby. For example, `./media/TV/Show/Season 1/episode.mkv` becomes `/config/media/TV/Show/Season 1/episode.mkv`.

   Or open the interactive file browser with `railway volume browse /` and use its upload action. `railway volume files upload` can transfer a directory recursively; large libraries may take a while, so check Railway's volume capacity and transfer limits first.

Do not commit your media to this repository or bake it into the Docker image. Railway volumes are remote persistent storage, and your TV streams over the internet from Railway—not from your home computer. Storage and network usage depend on your Railway plan.

## Local Docker test

For a quick local test, put media under `./media` (for example `./media/TV`) and run:

```sh
docker compose up -d --build
```

Open <http://localhost:8096>. The Compose setup persists configuration under `./config` and mounts local media read-only at `/config/media`, matching the Railway library path. To stop it, run `docker compose down`.

## Notes

- Emby listens on HTTP port **8096**. Port 8920 is optional and is not exposed here because Railway's public HTTPS endpoint handles TLS.
- Railway's containers generally do not provide access to a GPU or `/dev/dri`; hardware transcoding should not be expected. Direct play avoids server-side transcoding where possible.
- This uses the upstream `latest` image tag, so a later redeploy may pull a newer Emby release. Check Emby's release notes before upgrading if you need tightly controlled versions.
- Emby is a third-party product. Review its licensing and feature requirements, especially before relying on transcoding or other premium features.
