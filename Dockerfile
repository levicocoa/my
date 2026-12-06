# Run Emby's official Docker Hub image. Railway can build this Dockerfile directly.
FROM emby/embyserver:latest

# Emby HTTP web app. Configure Railway's public networking to target this port.
EXPOSE 8096
