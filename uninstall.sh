#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

readonly project_marker="Resolve Linux Media Converter"
binary_directory="${XDG_BIN_HOME:-$HOME/.local/bin}"
data_directory="${XDG_DATA_HOME:-$HOME/.local/share}"
application_directory="$data_directory/applications"
service_menu_directory="$data_directory/kio/servicemenus"

remove_managed_file() {
    local target=$1
    [[ -e "$target" ]] || return 0
    if ! grep -qF "$project_marker" "$target"; then
        printf 'Skipped unrelated file: %s\n' "$target" >&2
        return 0
    fi
    rm -f -- "$target"
    printf 'Removed: %s\n' "$target"
}

remove_managed_file "$binary_directory/resolve-media-converter"
remove_managed_file "$application_directory/resolve-linux-media-converter.desktop"
remove_managed_file "$service_menu_directory/resolve-linux-media-converter.desktop"

if command -v update-desktop-database >/dev/null 2>&1 && [[ -d "$application_directory" ]]; then
    update-desktop-database "$application_directory"
fi
if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
    kbuildsycoca5 --noincremental >/dev/null 2>&1 || true
fi

printf '%s\n' \
    "Uninstall finished." \
    "Converted media and cache logs were left in place."
