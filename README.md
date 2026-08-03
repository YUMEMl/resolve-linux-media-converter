# Resolve Linux Media Converter

[日本語](README.ja.md)

Resolve Linux Media Converter prepares H.264/H.265 and AAC-based downloads or
screen recordings for DaVinci Resolve on Linux. It converts the first video
stream to DNxHR LB, converts every audio stream to Linear PCM, and stores the
result in a MOV container.

The original media is never overwritten. The converter writes to a temporary
file, checks the resulting codecs, and only then moves it into the output
folder.

## Why this exists

The Linux edition of Resolve has a different codec matrix from the Windows and
macOS editions. Blackmagic Design lists H.264 and H.265 decoding on Rocky Linux
as Studio-only, while AAC decoding is not available. See the official
[supported codec list](https://documents.blackmagicdesign.com/SupportNotes/DaVinci_Resolve_20_Supported_Codec_List.pdf).

Installing additional system codecs does not change the codecs built into
Resolve. Converting the media to DNxHR and Linear PCM provides a predictable
workflow for the free Linux edition.

## Requirements

- Linux
- FFmpeg and ffprobe
- DaVinci Resolve, normally installed at `/opt/resolve`
- KDialog and Zenity for the graphical file picker and progress bar
- Dolphin for the optional right-click action

Only FFmpeg and ffprobe are required when using the command line.

## Install

```bash
git clone https://github.com/OWNER/resolve-linux-media-converter.git
cd resolve-linux-media-converter
./install.sh
```

Replace `OWNER` with the account or organization hosting the repository.

The installer places files under `~/.local`. It does not modify the Resolve
installation.

## Use

Open **Resolve Linux Media Converter** from the application menu and choose one
or more videos. After conversion, Resolve starts and the file manager selects
the converted MOV. Drag that MOV into the Media Pool.

In Dolphin, right-click a video and choose **Convert for Resolve**.

Command-line use:

```bash
resolve-media-converter "recording.mp4"
resolve-media-converter --no-gui --no-launch "recording.mp4"
resolve-media-converter --output-dir "$PWD/converted" "recording.mp4"
```

Run `resolve-media-converter --help` for all options.

## Output

By default, converted files are written to a `Resolve Compatible` folder next
to the original media.

| Track | Output |
| --- | --- |
| Video | Avid DNxHR LB, YUV 4:2:2 |
| Audio | Linear PCM, 48 kHz |
| Container | QuickTime MOV |

DNxHR is designed for editing and produces much larger files than H.264. The
converter checks for free space before starting, but long or 4K recordings can
still require tens of gigabytes.

## Remove

```bash
./uninstall.sh
```

Uninstalling leaves converted media and logs in place.

## Verification

```bash
./tests/smoke-test.sh
```

The smoke test generates a short H.264/AAC clip, converts it, checks for DNxHR
and Linear PCM, confirms that the source hash did not change, and checks that a
second run reuses the valid output.

The converter has also been tested with Resolve 21.0.3 on Arch Linux. The test
clip appeared in the Media Pool as Avid DNxHR LB with Linear PCM audio.

## Project scope

This project does not patch Resolve, provide licensed codecs, or include any
Blackmagic Design files. It is an independent compatibility tool and is not
affiliated with or endorsed by Blackmagic Design. DaVinci Resolve is a
trademark of Blackmagic Design Pty Ltd.

## License

[MIT](LICENSE)
