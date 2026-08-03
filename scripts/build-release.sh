#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

project_directory=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
version=$("$project_directory/src/resolve-media-converter" --version | awk '{print $NF}')
release_name="resolve-linux-media-converter-$version"
distribution_directory="$project_directory/dist"
temporary_directory=$(mktemp -d)
release_directory="$temporary_directory/$release_name"
trap 'rm -rf -- "$temporary_directory"' EXIT

mkdir -p "$release_directory"
cp -a \
    "$project_directory/.github" \
    "$project_directory/packaging" \
    "$project_directory/scripts" \
    "$project_directory/src" \
    "$project_directory/tests" \
    "$release_directory/"
cp -a \
    "$project_directory/.editorconfig" \
    "$project_directory/.gitattributes" \
    "$project_directory/.gitignore" \
    "$project_directory/CHANGELOG.md" \
    "$project_directory/CONTRIBUTING.md" \
    "$project_directory/LICENSE" \
    "$project_directory/Makefile" \
    "$project_directory/README.md" \
    "$project_directory/README.ja.md" \
    "$project_directory/SECURITY.md" \
    "$project_directory/install.sh" \
    "$project_directory/uninstall.sh" \
    "$release_directory/"

mkdir -p "$distribution_directory"
tar -czf "$temporary_directory/$release_name.tar.gz" \
    -C "$temporary_directory" "$release_name"

if command -v zip >/dev/null 2>&1; then
    (
        cd "$temporary_directory"
        zip -qr "$release_name.zip" "$release_name"
    )
fi

install -m644 "$temporary_directory/$release_name.tar.gz" \
    "$distribution_directory/$release_name.tar.gz"
if [[ -f "$temporary_directory/$release_name.zip" ]]; then
    install -m644 "$temporary_directory/$release_name.zip" \
        "$distribution_directory/$release_name.zip"
fi

(
    cd "$distribution_directory"
    sha256sum "$release_name.tar.gz" >SHA256SUMS
    if [[ -f "$release_name.zip" ]]; then
        sha256sum "$release_name.zip" >>SHA256SUMS
    fi
    sha256sum -c SHA256SUMS >/dev/null
)

printf 'Release files written to %s\n' "$distribution_directory"
