# HostZen yolks

Container images for [HostZen](https://hostzen.net)'s game server eggs, published to GHCR: runtimes as `yolks:<game or language>`, install-script images as `installers:<base>`.

| Image | Used for |
| --- | --- |
| `ghcr.io/hostzen/yolks:fxserver` | FiveM / RedM servers. `fxserver` starts FXServer under txAdmin or from `server.cfg`, and stops with a clear message when something's missing. |
| `ghcr.io/hostzen/installers:alpine` | Install scripts: bash, curl, jq, xz, tar and git preinstalled. |

Images build on every push to `main` and weekly for base image updates. The eggs that use them are in [HostZen/eggs](https://github.com/HostZen/eggs).

The FXServer image is Debian-based on purpose: FXServer's bundled musl loader also searches `/lib`, and an Alpine base's libraries there break it.
