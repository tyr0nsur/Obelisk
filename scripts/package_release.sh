#!/usr/bin/env bash
set -euo pipefail
umask 022

if [[ $# != 3 || ! "$1" =~ ^v[0-9]+\.[0-9]+\.[0-9]+-rc\.[0-9]+$ ]]; then
    printf 'Usage: %s vMAJOR.MINOR.PATCH-rc.N BUILD_DIR OUTPUT_DIR\n' "$0" >&2
    exit 2
fi

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build="$(realpath -e "$2")"
mkdir -p "$3"
output="$(realpath -e "$3")"
name="obelisk-$1-linux-x86_64"
tmp="$(mktemp -d)"
trap 'find "$tmp" -depth -delete' EXIT
package="$tmp/$name"

cmake --install "$build" --prefix "$package" --component Runtime
cmake --install "$build" --prefix "$package/sdk" --component SDK

test -f "$package/lib/libobelisk.so"
install -m 0755 "$build/_deps/subhook-build/libsubhook.so" "$package/lib/"
install -d "$package/plugins" "$package/licenses" "$package/scripts"
install -d -m 0700 "$package/config" "$package/config/oMonitor"
for plugin in oPing oMonitor; do
    install -m 0755 "$build/plugins/$plugin/$plugin.so" "$package/plugins/"
done

install -m 0755 "$repo/scripts/obelisk_plugin_ctl.py" "$package/scripts/"
install -m 0644 "$repo/LICENSE" "$package/LICENSE"
sed "s/obelisk-VERSION-linux-x86_64\.tar\.gz/$name.tar.gz/g" "$repo/docs/INSTALL.md" > "$package/INSTALL.md"
chmod 0644 "$package/INSTALL.md"
install -m 0644 "$repo/docs/PLUGIN_LIFECYCLE_OPERATIONS.md" "$package/"
install -m 0644 "$repo/docs/licenses/nlohmann-json.txt" "$package/licenses/nlohmann-json.txt"
install -m 0644 "$build/_deps/fmt-src/LICENSE.rst" "$package/licenses/fmt.txt"
install -m 0644 "$build/_deps/spdlog-src/LICENSE" "$package/licenses/spdlog.txt"
sed -n '1,/^ \*\//p' "$build/_deps/subhook-src/subhook.h" > "$package/licenses/subhook.txt"

tar --sort=name --mtime="@${SOURCE_DATE_EPOCH:-0}" --owner=0 --group=0 --numeric-owner \
    -C "$tmp" -cf - "$name" | gzip -n > "$tmp/$name.tar.gz"
(cd "$tmp" && sha256sum "$name.tar.gz") > "$tmp/SHA256SUMS"
install -m 0644 "$tmp/$name.tar.gz" "$tmp/SHA256SUMS" "$output/"
