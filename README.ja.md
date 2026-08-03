# Resolve Linux Media Converter

[English](README.md)

Linux版DaVinci Resolveで読み込めないH.264、H.265、AAC素材を、編集向けの
DNxHRとLinear PCMへ変換する小さなツールです。元動画は上書きしません。

変換中は一時ファイルへ書き込み、映像と音声のコーデックを検査してから出力先へ
移動します。

## なぜ変換が必要か

Linux版Resolveの対応コーデックは、Windows版やmacOS版と異なります。
Blackmagic Designの
[公式対応表](https://documents.blackmagicdesign.com/SupportNotes/DaVinci_Resolve_20_Supported_Codec_List.pdf)
では、Rocky Linux上のH.264とH.265はStudio版のみ、AAC音声は非対応です。

OS側へコーデックを追加しても、Resolve本体に組み込まれた対応形式は増えません。
このツールは動画をDNxHR、音声をLinear PCMへ変換して、無料版でも扱える素材を
作ります。

## 必要なもの

- Linux
- FFmpegとffprobe
- DaVinci Resolve。通常は `/opt/resolve` にインストールされます
- GUIで使う場合はKDialogとZenity
- Dolphinの右クリック機能を使う場合はDolphin

コマンドだけで使う場合、KDialog、Zenity、Dolphinは不要です。

## インストール

```bash
git clone https://github.com/OWNER/resolve-linux-media-converter.git
cd resolve-linux-media-converter
./install.sh
```

`OWNER` は公開するGitHubアカウント名またはOrganization名に置き換えてください。
インストール先は `~/.local` です。Resolve本体は変更しません。

## 使い方

アプリ一覧から「Resolve用メディア変換」を起動し、動画を選びます。変換後に
Resolveと保存先が開くので、選択されているMOVをメディアプールへドラッグします。

Dolphinでは、動画を右クリックして「Resolve用に変換して開く」も選べます。

コマンドから使う場合:

```bash
resolve-media-converter "録画.mp4"
resolve-media-converter --no-gui --no-launch "録画.mp4"
resolve-media-converter --output-dir "$PWD/変換済み" "録画.mp4"
```

オプション一覧は `resolve-media-converter --help` で確認できます。

## 出力形式

通常は元動画と同じ場所に `Resolve Compatible` フォルダを作ります。

| トラック | 変換後 |
| --- | --- |
| 映像 | Avid DNxHR LB、YUV 4:2:2 |
| 音声 | Linear PCM、48 kHz |
| コンテナ | QuickTime MOV |

DNxHRは編集しやすい代わりに、H.264よりファイルサイズが大幅に増えます。長時間や
4Kの動画では、数十GBの空き容量が必要になることがあります。

## アンインストール

```bash
./uninstall.sh
```

変換済み動画とログは削除しません。

## 動作確認

```bash
./tests/smoke-test.sh
```

テスト用のH.264/AAC動画を生成し、DNxHRとLinear PCMへ変換できること、元動画の
ハッシュが変化しないこと、再実行で正常な出力を再利用することを確認します。

Arch LinuxとResolve 21.0.3でも確認しています。変換後の素材はメディアプールへ
入り、Avid DNxHR LBとLinear PCMとして認識されました。

## このツールが行わないこと

Resolve本体へのパッチ、ライセンスが必要なコーデックの追加、Blackmagic Designの
ファイル配布は行いません。このプロジェクトはBlackmagic Designとは関係のない
非公式ツールです。DaVinci ResolveはBlackmagic Design Pty Ltdの商標です。

## ライセンス

[MIT](LICENSE)
