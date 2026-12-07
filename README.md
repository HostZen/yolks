# HostZen yolks

Container images for [HostZen](https://hostzen.net)'s game server eggs, published to GHCR: runtimes as `yolks:<game or language>`, install-script images as `installers:<base>`.

| Image | Used for |
| --- | --- |
| `ghcr.io/hostzen/yolks:fxserver` | FiveM / RedM servers. `fxserver` starts FXServer under txAdmin or from `server.cfg`, and stops with a clear message when something's missing. |
| `ghcr.io/hostzen/yolks:java_<8\|11\|17\|21\|25>` | Minecraft: Java Edition servers and proxies (amd64 and arm64). `minecraft` starts the server jar with the panel's Java flags, after a malware scan of new plugins and mods. |
| `ghcr.io/hostzen/installers:alpine` | Install scripts: bash, curl, jq, xz, tar and git preinstalled. |

Images build on every push to `main` and weekly for base image updates. The eggs that use them are in [HostZen/eggs](https://github.com/HostZen/eggs).

The FXServer image is Debian-based on purpose: FXServer's bundled musl loader also searches `/lib`, and an Alpine base's libraries there break it.

The Java images are Eclipse Temurin JREs with `tini` as PID 1, so Stop (SIGTERM) saves the worlds at any point of boot. Before each start, new or changed jars in `plugins/` and `mods/` are scanned with [MCAntiMalware](https://github.com/OpticFusion1/MCAntiMalware) (GPL-3.0, Spigot plugin malware) and [Nekodetector](https://github.com/MCRcortex/nekodetector) (MIT, fractureiser), both bundled unmodified. A known-malware match stops the server from starting, with the file named in the console; heuristic matches that popular plugins also trip (Geyser, SkinsRestorer) only print a warning. Jars that pass are remembered by hash in `.hostzen/malware-scan`, so later starts skip them. `HZ_MALWARE_SCAN=0` turns the scan off. The Java 8 and 11 images carry a Java 21 for the scanners.
