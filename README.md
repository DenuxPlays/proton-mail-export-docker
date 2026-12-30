# Proton Mail Export for Docker

This image packages the official [Proton Mail Export](https://github.com/ProtonMail/proton-mail-export) CLI. It is built for `linux/amd64` and `linux/arm64`.

## Run

Create a directory for the export, then run the interactive CLI with that directory mounted:

```sh
mkdir -p export
docker run --rm -it \
  -v "$PWD/export:/data" \
  ghcr.io/denuxplays/proton-mail-export-docker:latest \
  --dir /data
```

The CLI will prompt for the operation and account credentials. The mounted directory is where exported mail and logs are stored. Do not pass passwords as command-line arguments; use the interactive prompts.

The Proton CLI runs as UID/GID `1000:1000` by default, not as root. Override them at runtime to match the owner of your bind-mounted directory:

```sh
docker run --rm -it \
  -e UID="$(id -u)" \
  -e GID="$(id -g)" \
  -v "$PWD/export:/data" \
  ghcr.io/denuxplays/proton-mail-export-docker:latest \
  --dir /data
```

UID and GID must both be non-zero. The entrypoint prepares writable paths, then drops privileges before starting the Proton CLI.

## Image tags

- `main` tracks successful builds from the `main` branch.
- Published releases use `v<project-version>-<proton-mail-export-version>`, for example `v1.0.0-1.0.7`.
- `latest` points to the most recently published release.

Pull a specific release with:

```sh
docker pull ghcr.io/denuxplays/proton-mail-export-docker:v1.0.0-1.0.7
```

The workflow builds `linux/amd64` and `linux/arm64` on separate native runners, pushes each image by digest, then combines those digests into a single multi-platform tag. It does not publish architecture-suffixed tags. Pull requests build both architectures without publishing an image.

## Updating Proton Mail Export

Renovate tracks Proton Mail Export releases and updates `PROTON_MAIL_EXPORT_VERSION` in the Dockerfile. The Docker build checks out the corresponding upstream `v`-prefixed tag and builds it from source.

## License

The packaged upstream application is licensed under GPL-3.0-or-later. See the upstream project's [license](https://github.com/ProtonMail/proton-mail-export/blob/master/LICENSE).
