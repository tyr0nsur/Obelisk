# Install Obelisk

Use a Linux x86-64 ARK: Survival Evolved dedicated server and run Obelisk as the same user as the game process. The release candidate binary is built for Ubuntu 24.04. The runtime uses the system OpenSSL 3 and GNU C++ runtime libraries. On Ubuntu 24.04, those are provided by `libssl3t64` and `libstdc++6`. Its native command adapter recognizes Steam dedicated-server build `21241282` (ASE server `361.7`). Check the executable before enabling native commands.

```sh
sha256sum /path/to/ShooterGame/Binaries/Linux/ShooterGameServer
```

Expected SHA-256 for the native command adapter

```text
7e7ded49e0c658e74199801d79630bd33da407d3e468e039837bf61a9de7c520
```

## Download and verify

Download the Linux archive and `SHA256SUMS` from the same entry in [Releases](https://github.com/tyr0nsur/Obelisk/releases). Run these commands from the download directory as the game service user. Enter the exact archive name and set `OBELISK_ROOT` to a new directory.

```sh
archive=obelisk-VERSION-linux-x86_64.tar.gz
OBELISK_ROOT="$HOME/obelisk"
awk -v archive="$archive" '$2 == archive' SHA256SUMS | sha256sum --strict -c - &&
  mkdir -m 0700 "$OBELISK_ROOT" &&
  tar -xzf "$archive" --strip-components=1 -C "$OBELISK_ROOT"
```

The archive includes `lib/`, `plugins/`, `sdk/` and the initial configuration directories. Install the ARK dedicated server separately. For plugin development, point CMake at the extracted `sdk/` prefix.

## Start a test instance

Set these environment variables **only on the dedicated server process** using your launcher or service manager. Use the same `OBELISK_ROOT` as in the download step and give each server its own instance ID. If multiple servers use oMonitor, give each one a separate root so they have distinct snapshot directories.

```sh
export OBELISK_ROOT="$HOME/obelisk"
export OBELISK_CONFIG_DIR="$OBELISK_ROOT/config"
export OBELISK_INSTANCE_ID=example
export LD_PRELOAD="$OBELISK_ROOT/lib/libobelisk.so"
```

On first start the runtime seeds disabled plugin configurations under `config/<plugin-id>/config.json`. Stop the test instance before editing them. For oMonitor, set `config/oMonitor` to mode `0700` and make it owned by the game service user. Use real directories for its ancestors, with ownership limited to root or the game service user and without group or public write access. The release archive supplies that mode. For a source install, create the directory with `install -d -m 0700 "$OBELISK_ROOT/config/oMonitor"` before the first launch. Set the plugin configuration to the JSON below.

```json
{
  "enabled": true,
  "allow_all_instances": false,
  "instance_allowlist": ["example"]
}
```

### Enable native commands

For `oPing`, use the same config pattern under `config/oPing/` and enable the native command adapter for that instance.

```sh
install -d -m 0700 "$OBELISK_ROOT/state/instances/$OBELISK_INSTANCE_ID"
touch "$OBELISK_ROOT/state/instances/$OBELISK_INSTANCE_ID/enable-native-commands"
export OBELISK_ENABLE_NATIVE_COMMANDS=1
```

Restart the test server with the instance environment, check its Obelisk log and type `/ping` from a connected client. The expected reply is `pong`. To remove Obelisk from startup, remove `LD_PRELOAD` from the server configuration and restart. Verify that oMonitor updates `$OBELISK_ROOT/config/oMonitor/monitor.snapshot.json` after startup.

See [plugin lifecycle operations](PLUGIN_LIFECYCLE_OPERATIONS.md) for optional socket-based management.
