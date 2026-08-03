#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

readonly project_marker="Resolve Linux Media Converter"
script_directory=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
binary_directory="${XDG_BIN_HOME:-$HOME/.local/bin}"
data_directory="${XDG_DATA_HOME:-$HOME/.local/share}"
application_directory="$data_directory/applications"
service_menu_directory="$data_directory/kio/servicemenus"
binary_target="$binary_directory/resolve-media-converter"
application_target="$application_directory/resolve-linux-media-converter.desktop"
service_menu_target="$service_menu_directory/resolve-linux-media-converter.desktop"

check_collision() {
    local target=$1
    if [[ -e "$target" ]] && ! grep -qF "$project_marker" "$target"; then
        printf 'Refusing to overwrite an unrelated file:\n  %s\n' "$target" >&2
        exit 1
    fi
}

render_template() {
    local template=$1 target=$2 mode=$3 escaped_path temporary_file
    escaped_path=$(printf '%s' "$binary_target" | sed 's/[&|\\]/\\&/g')
    temporary_file=$(mktemp)
    trap 'rm -f -- "$temporary_file"' RETURN
    sed "s|@EXEC_PATH@|$escaped_path|g" "$template" >"$temporary_file"
    install -Dm"$mode" "$temporary_file" "$target"
    rm -f -- "$temporary_file"
    trap - RETURN
}

for target in "$binary_target" "$application_target" "$service_menu_target"; do
    check_collision "$target"
done

install -Dm755 "$script_directory/src/resolve-media-converter" "$binary_target"
render_template \
    "$script_directory/packaging/resolve-linux-media-converter.desktop.in" \
    "$application_target" 644
render_template \
    "$script_directory/packaging/resolve-linux-media-converter-servicemenu.desktop.in" \
    "$service_menu_target" 755

if command -v desktop-file-validate >/dev/null 2>&1; then
    desktop-file-validate "$application_target"
fi
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$application_directory"
fi
if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
    kbuildsycoca5 --noincremental >/dev/null 2>&1 || true
fi

printf '%s\n' \
    "Installed Resolve Linux Media Converter." \
    "Application launcher: $application_target" \
    "Command: $binary_target"
