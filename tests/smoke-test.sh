#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

project_directory=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
temporary_directory=$(mktemp -d)
trap 'rm -rf -- "$temporary_directory"' EXIT
input="$temporary_directory/input sample.mp4"
output_directory="$temporary_directory/output"

ffmpeg -v error \
    -f lavfi -i testsrc2=size=1280x720:rate=30 \
    -f lavfi -i sine=frequency=440:sample_rate=48000 \
    -t 2 \
    -c:v libx264 -pix_fmt yuv420p \
    -c:a aac -b:a 128k \
    "$input"

input_hash_before=$(sha256sum "$input" | awk '{print $1}')

"$project_directory/src/resolve-media-converter" \
    --no-gui --no-launch --output-dir "$output_directory" "$input" >/dev/null

mapfile -t outputs < <(find "$output_directory" -maxdepth 1 -type f -name '*.mov' -print)
[[ ${#outputs[@]} -eq 1 ]]
output=${outputs[0]}

video_codec=$(ffprobe -v error -select_streams v:0 \
    -show_entries stream=codec_name -of csv=p=0 "$output")
audio_codec=$(ffprobe -v error -select_streams a:0 \
    -show_entries stream=codec_name -of csv=p=0 "$output")
profile=$(ffprobe -v error -select_streams v:0 \
    -show_entries stream=profile -of csv=p=0 "$output")

[[ "$video_codec" == "dnxhd" ]]
[[ "$audio_codec" == "pcm_s16le" ]]
[[ "$profile" == "DNXHR LB" ]]
[[ "$(sha256sum "$input" | awk '{print $1}')" == "$input_hash_before" ]]

"$project_directory/src/resolve-media-converter" \
    --no-gui --no-launch --output-dir "$output_directory" "$input" >/dev/null
[[ $(find "$output_directory" -maxdepth 1 -type f -name '*.mov' | wc -l) -eq 1 ]]
[[ $(find "$output_directory" -maxdepth 1 -type f -name '*.partial.*' | wc -l) -eq 0 ]]

printf 'Smoke test passed: %s + %s (%s)\n' "$video_codec" "$audio_codec" "$profile"
