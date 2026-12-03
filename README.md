<p align="center"><img src="assets/obelisk.png" width="150" height="150" alt="Obelisk logo"></p>

# Obelisk

A native plugin runtime and C SDK for **ARK: Survival Evolved** dedicated servers on **Linux x86-64**.

[Install Obelisk](docs/INSTALL.md) · [Build a plugin](docs/SDK_QUICKSTART.md) · [Contribute](CONTRIBUTING.md)

## Current release candidate

**v0.1.0-rc.3** is available for Ubuntu 24.04 on x86-64. [Linux archive](https://github.com/tyr0nsur/Obelisk/releases/download/v0.1.0-rc.3/obelisk-v0.1.0-rc.3-linux-x86_64.tar.gz) · [SHA256SUMS](https://github.com/tyr0nsur/Obelisk/releases/download/v0.1.0-rc.3/SHA256SUMS) · [Release notes](https://github.com/tyr0nsur/Obelisk/releases/tag/v0.1.0-rc.3)

GitHub lists this candidate under [Releases](https://github.com/tyr0nsur/Obelisk/releases) with the **Pre-release** label. The **Latest** label becomes available with a full release.

## What you can do

- Run native plugins through a versioned C API.
- Add chat commands and send replies to the player who invoked them. The included `oPing` plugin demonstrates `/ping`.
- Collect local process metrics with `oMonitor`. Session observations require the native adapter.
- Manage the lifecycle of plugins that support cooperative unloading.

## Get started

The release candidate includes the runtime, C SDK, `oPing` and `oMonitor`. The binary package targets Ubuntu 24.04 on x86-64. The native command adapter requires the exact ASE dedicated-server executable listed in the [installation guide](docs/INSTALL.md). Try the candidate on a test instance before rolling it out to other servers.

Developing your own plugin? The [C11 command starter](examples/sdk_command_plugin/) shows command matching, directed replies and cooperative cleanup.

## Build from source

Install a C++20 toolchain, Git, CMake 3.22+, and the OpenSSL and SQLite development packages. A fresh build fetches pinned copies of fmt, spdlog and subhook.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
scripts/install_obelisk.sh --build-dir "$PWD/build" "$HOME/obelisk"
scripts/install_obelisk_plugin.sh build/plugins/oPing/oPing.so "$HOME/obelisk"
scripts/install_obelisk_plugin.sh build/plugins/oMonitor/oMonitor.so "$HOME/obelisk"
```

## Project links

[Changelog](CHANGELOG.md) · [Report a bug](https://github.com/tyr0nsur/Obelisk/issues/new/choose) · [Security reports](SECURITY.md) · [MIT license](LICENSE)
