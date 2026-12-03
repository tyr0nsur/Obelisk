# Build your first Obelisk plugin

## Choose an SDK

If you [installed the Linux release archive](INSTALL.md#download-and-verify), use its `sdk/` directory and clone the matching source tag. The commands below use the default install directory and the current candidate.

```sh
SDK_PREFIX="$HOME/obelisk/sdk"
git clone --branch v0.1.0-rc.3 --depth 1 https://github.com/tyr0nsur/Obelisk.git
cd Obelisk
```

If you [built Obelisk from source](../README.md#build-from-source), stay in that checkout and install the SDK component from the same build.

```sh
SDK_PREFIX="$PWD/build/sdk"
cmake --install build --prefix "$SDK_PREFIX" --component SDK
```

## Build and try the example

```sh
cmake -S examples/sdk_command_plugin -B build/command-starter -DCMAKE_PREFIX_PATH="$SDK_PREFIX"
cmake --build build/command-starter
```

The package exposes the experimental 0.1 SDK. The RC number identifies the broader distribution. The C11 starter uses the installed headers and the `Obelisk::obelisk_sdk` CMake target. The build produces `build/command-starter/obelisk_sdk_command_plugin.so`.

On a compatible test server, [enable the native command adapter](INSTALL.md#enable-native-commands), then stage the library.

```sh
scripts/install_obelisk_plugin.sh build/command-starter/obelisk_sdk_command_plugin.so "$OBELISK_ROOT"
```

Enable the plugin for one instance in `$OBELISK_CONFIG_DIR/obelisk_sdk_command_plugin/config.json`. See the [command starter guide](../examples/sdk_command_plugin/README.md) for expected behavior.

Check the ABI version, advertised table size and capabilities before registering callbacks. Borrowed strings stay valid during their callback. Command replies use the current invocation token before returning. Clean up partial registrations and make shutdown idempotent.
