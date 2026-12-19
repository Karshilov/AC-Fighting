#!/bin/bash
set -euo pipefail
cd -- "$(dirname "$0")"
source ./tools/godot.cfg

action=${1:-play}
case "$action" in
    play|editor|test|balance|build) ;;
    *) echo "Usage: $0 [play|editor|test|balance|build]" >&2; exit 2 ;;
esac

release="$GODOT_VERSION-stable"
base="https://github.com/godotengine/godot-builds/releases/download/$release"
local_godot=".tools/Godot.app/Contents/MacOS/Godot"
app="/Applications/Godot.app/Contents/MacOS/Godot"

download() {
    local suffix=$1 checksum=$2 path=$3
    curl -fL --retry 2 "$base/Godot_v${release}_$suffix" -o "$path.part"
    printf '%s  %s\n' "$checksum" "$path.part" | shasum -a 512 -c -
    mv "$path.part" "$path"
}

ensure_template() {
    local dir="$HOME/Library/Application Support/Godot/export_templates/$GODOT_VERSION.stable"
    if [[ -f "$dir/macos.zip" ]]; then return; fi
    mkdir -p "$dir" .tools
    download export_templates.tpz "$TEMPLATES_SHA512" .tools/templates.tpz
    unzip -p .tools/templates.tpz templates/macos.zip > "$dir/macos.zip.part"
    unzip -tq "$dir/macos.zip.part"
    mv "$dir/macos.zip.part" "$dir/macos.zip"
    rm -f .tools/templates.tpz
}

if [[ -z "${GODOT:-}" ]]; then
    if [[ -x "$local_godot" ]]; then
        GODOT=$local_godot
    elif [[ -x "$app" ]]; then
        GODOT=$app
    elif command -v godot >/dev/null; then
        GODOT=$(command -v godot)
    else
        mkdir -p .tools
        download macos.universal.zip "$MAC_SHA512" .tools/godot-macos.zip
        ditto -x -k .tools/godot-macos.zip .tools
        GODOT=$local_godot
    fi
fi
version=$("$GODOT" --version)
if [[ "$version" != "$GODOT_VERSION.stable."* ]]; then
    echo "Expected Godot $release. Found $version. Set GODOT to the correct executable." >&2
    exit 1
fi

mkdir -p build test-results
touch build/.gdignore test-results/.gdignore
godot_headless() {
    "$GODOT" --headless --path . "$@"
}

case "$action" in
    editor) exec "$GODOT" --path . --editor ;;
    play) exec "$GODOT" --path . ;;
esac

godot_headless --import
if [[ "$action" == balance ]]; then
    godot_headless --script tests/balance.gd -- --variants --probes --first=2500 --runs=512
    exit 0
fi
godot_headless --script tests/lease_test.gd
godot_headless --script tests/scene.gd -- --test
godot_headless --script tests/scene.gd -- --test --english
if [[ "$action" == build ]]; then
    ensure_template
    godot_headless --export-release macOS build/AC-Fighting.app
    godot_headless --script tools/notices.gd
    cp docs/PLAYTEST.txt build/PLAYTEST.txt
    echo "Ready: build/AC-Fighting.app, build/NOTICE.txt and build/PLAYTEST.txt"
fi
