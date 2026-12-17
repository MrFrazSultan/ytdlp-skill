# 04 · Segments, Chapters, Audio Extraction & Video Editing

## Table of Contents
1. [Downloading Time Ranges & Chapter Segments (`--download-sections`)](#1-downloading-time-ranges--chapter-segments---download-sections)
2. [Splitting & Removing Chapters (`--split-chapters`, `--remove-chapters`)](#2-splitting--removing-chapters---split-chapters---remove-chapters)
3. [Audio Extraction & Quality Control (`-x`)](#3-audio-extraction--quality-control--x)
4. [Container Remuxing & Re-Encoding (`--remux-video`, `--recode-video`)](#4-container-remuxing--re-encoding---remux-video---recode-video)
5. [Concatenating Multi-Part Playlists (`--concat-playlist`)](#5-concatenating-multi-part-playlists---concat-playlist)
6. [Custom FFmpeg / FFprobe / AtomicParsley Flags (`--postprocessor-args` / `--ppa`)](#6-custom-ffmpeg--ffprobe--atomicparsley-flags---postprocessor-args---ppa)

---

## 1. Downloading Time Ranges & Chapter Segments (`--download-sections`)

Requires `ffmpeg`. Avoids downloading the entire video when you only need a clip or chapter.

- **Time-range syntax (`*START-END`):**
  - Supports `HH:MM:SS`, `MM:SS`, seconds, `inf` (end of video), and negative offsets from end (e.g., `*-01:00-inf` for the last 60 seconds).
- **URL timestamps (`*from-url`):**
  - Reads `start_time` / `end_time` query parameters (`?t=90` or `#t=...`) from the URL.
- **Chapter regex syntax (no `*` prefix):**
  - Matches internal video chapters by regex.
- **Multiple sections:** Repeat `--download-sections` to download multiple clips in one command.
- **Frame-accurate cuts:** Add `--force-keyframes-at-cuts` (slower, re-encodes at cut points to eliminate black/frozen GOP frames).

```bash
# Download 01:30 to 03:45 only
yt-dlp --download-sections "*01:30-03:45" "URL"

# Download multiple segments (00:10-00:30 AND chapters matching "Conclusion")
yt-dlp --download-sections "*00:10-00:30" --download-sections "(?i)conclusion" "URL"

# Frame-accurate clip using URL start/end timestamps
yt-dlp --download-sections "*from-url" --force-keyframes-at-cuts "https://www.youtube.com/watch?v=ID&t=65"

# Download only an audio segment as MP3
yt-dlp --download-sections "*05:00-06:30" -x --audio-format mp3 "URL"
```

---

## 2. Splitting & Removing Chapters (`--split-chapters`, `--remove-chapters`)

- **Split a video or podcast into one file per chapter:**
  ```bash
  yt-dlp --split-chapters -o "chapter:%(title)s/%(section_number)02d - %(section_title)s.%(ext)s" "URL"
  ```
  - Use `-k` / `--keep-video` if you want to keep the full unsplit file too.
  - Combine with `--sponsorblock-mark all` so SponsorBlock segments become chapters you can split or inspect.
- **Remove unwanted chapters by regex:**
  ```bash
  yt-dlp --remove-chapters "(?i)(intro|outro|credits)" "URL"
  ```
  *(Note: For SponsorBlock categories, `--sponsorblock-remove` is dedicated and faster to configure.)*

---

## 3. Audio Extraction & Quality Control (`-x`)

Requires `ffmpeg` + `ffprobe`.

- **Supported `--audio-format` targets:** `best` (default), `aac`, `alac`, `flac`, `m4a`, `mp3`, `opus`, `vorbis`, `wav` (supports conditional rules like `vorbis>mp3/best`).
- **Quality (`--audio-quality`):** `0` (best VBR) to `10` (worst VBR, default `5`), or explicit bitrate like `128K`, `192K`, `320K`.

```bash
# Quick MP3 using built-in preset
yt-dlp -t mp3 "URL"

# High-quality 320k MP3 with embedded cover art and metadata tags
yt-dlp -x --audio-format mp3 --audio-quality 0 --embed-thumbnail --embed-metadata "URL"

# Lossless FLAC extraction (useful on Bandcamp or raw PCM/WAV sources)
yt-dlp -x --audio-format flac --embed-thumbnail --embed-metadata "URL"

# Quick AAC preset
yt-dlp -t aac "URL"
```

---

## 4. Container Remuxing & Re-Encoding (`--remux-video`, `--recode-video`)

Supported formats for both: `avi`, `flv`, `gif`, `mkv`, `mov`, `mp4`, `webm`, `aac`, `aiff`, `alac`, `flac`, `m4a`, `mka`, `mp3`, `ogg`, `opus`, `vorbis`, `wav`.

- **`--remux-video` (lossless, fast):** Changes container without re-encoding. Fails if the target container cannot hold the source codecs (e.g., Opus inside `.mp4` may need `mkv` or `--recode-video`).
  ```bash
  # Conditional remux rules:
  yt-dlp --remux-video "aac>m4a/mov>mp4/mkv" "URL"
  ```
- **`--recode-video` (re-encodes via FFmpeg):** Converts codecs when needed (e.g. making an animated GIF or forcing H.264/AAC MP4).
  ```bash
  yt-dlp --recode-video mp4 "URL"
  yt-dlp --recode-video gif "URL"
  ```

---

## 5. Concatenating Multi-Part Playlists (`--concat-playlist`)

Policies:
- `multi_video` *(default)*: Concatenates only when playlist entries represent parts of a single show/video.
- `always`: Forces concatenation of all entries in a playlist into one file (all entries must share codecs and stream counts).
- `never`: Never concatenate.

Customize output path with the `pl_video:` prefix:
```bash
yt-dlp --concat-playlist always -o "pl_video:%(playlist_title)s.%(ext)s" "PLAYLIST_URL"
```

---

## 6. Custom FFmpeg / FFprobe / AtomicParsley Flags (`--postprocessor-args` / `--ppa`)

Pass fine-grained flags to any postprocessor (`Merger`, `ModifyChapters`, `SplitChapters`, `ExtractAudio`, `VideoRemuxer`, `VideoConvertor`, `Metadata`, `EmbedSubtitle`, `EmbedThumbnail`, `SubtitlesConvertor`, `ThumbnailsConvertor`, `Fixup*`) or executable (`FFmpeg`, `FFprobe`, `AtomicParsley`):

- Syntax: `--ppa "NAME:ARGS"` or `--ppa "PP+EXE[_iN|_oN]:ARGS"`
  - `_i` / `_i1` / `_o`: Insert args before input file, input #1, or output file.

```bash
# Re-encode to H.264 CRF 20 + AAC 192k + faststart when using VideoConvertor
yt-dlp --recode-video mp4 --ppa "VideoConvertor+ffmpeg:-c:v libx264 -crf 20 -preset medium -c:a aac -b:a 192k -movflags +faststart" "URL"

# Normalize audio loudness (EBU R128) during ExtractAudio
yt-dlp -x --audio-format mp3 --ppa "ExtractAudio+ffmpeg:-af loudnorm" "URL"

# Silence merger ffmpeg output
yt-dlp --ppa "Merger+ffmpeg_i1:-v quiet" "URL"
```
