# Build your first Obelisk plugin

Use the `sdk/` directory from the [Linux release archive](INSTALL.md#download-and-verify) as your CMake prefix. From a source checkout, you can also [build Obelisk](../README.md#build-from-source) and install its SDK component with `cmake --install build --prefix "$PWD/build/sdk" --component SDK`.

From the Obelisk source tree, build the example against your SDK prefix.

```sh
cmake -S examples/sdk_command_plugin -B build/command-starter -DCMAKE_PREFIX_PATH=/path/to/sdk
cmake --build build/command-starter
```

The package exposes the experimental 0.1 SDK. The RC number identifies the broader distribution. The C11 starter uses the installed headers and the `Obelisk::obelisk_sdk` CMake target. The build produces `build/command-starter/obelisk_sdk_command_plugin.so`.

To try the plugin on a compatible test server, stage the library with `scripts/install_obelisk_plugin.sh` and enable it for a single instance in its generated config. See the [command starter guide](../examples/sdk_command_plugin/README.md) for activation and expected behavior.

Check the ABI version, advertised table size and capabilities before registering callbacks. Borrowed strings stay valid during their callback. Command replies use the current invocation token before returning. Clean up partial registrations and make shutdown idempotent.
