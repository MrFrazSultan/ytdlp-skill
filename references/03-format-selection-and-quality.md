# 03 · Format Selection, Quality Sorting & Stream Merging

## Table of Contents
1. [Inspecting Available Formats (`-F`, `--check-formats`)](#1-inspecting-available-formats--f---check-formats)
2. [Format Selection Grammar (`-f`)](#2-format-selection-grammar--f)
3. [Filtering Formats by Quality, Codec, Size & Protocol](#3-filtering-formats-by-quality-codec-size--protocol)
4. [Format Sorting (`-S` / `--format-sort`)](#4-format-sorting--s----format-sort)
5. [Multi-Stream Merging & Containers](#5-multi-stream-merging--containers)

---

## 1. Inspecting Available Formats (`-F`, `--check-formats`)

Always inspect before guessing format IDs on unfamiliar sites:

```bash
# List all video/audio/storyboard formats (simulates download)
yt-dlp -F "URL"

# Verify formats actually return HTTP 200 before choosing
yt-dlp --check-formats -f "bv*+ba/b" "URL"
yt-dlp --check-all-formats -F "URL"
```

---

## 2. Format Selection Grammar (`-f`)

| Selector | Meaning |
|---|---|
| `b` / `best` | Best single file containing **both** video and audio |
| `w` / `worst` | Worst single file containing both video and audio |
| `bv` / `bestvideo` | Best **video-only** stream |
| `bv*` / `bestvideo*` | Best stream containing video (video-only **or** muxed) |
| `ba` / `bestaudio` | Best **audio-only** stream |
| `ba*` / `bestaudio*` | Best stream containing audio (audio-only **or** muxed) |
| `wv` / `wa` / `wv*` / `wa*` | Worst equivalents of the above |
| `bv*+ba/b` | *(Default behavior)* Merge best video + best audio via `ffmpeg`, or fallback to best muxed |
| `A/B/C` | Precedence fallback: try `A`, else `B`, else `C` |
| `A,B` | Download **both** `A` and `B` as separate outputs |
| `(A,B)[filter]` | Grouped filter applied to multiple selectors |
| `all` | All available formats (or `all[vcodec=none]` for all audio formats) |

---

## 3. Filtering Formats by Quality, Codec, Size & Protocol

Put bracket predicates `[...]` on any selector. Add `?` after an operator (e.g., `[height<=?1080]`) to keep formats where the field is unknown instead of excluding them.

### Numeric Fields
`filesize`, `filesize_approx`, `width`, `height`, `aspect_ratio`, `tbr`, `abr`, `vbr`, `asr`, `fps`, `audio_channels`, `stretched_ratio`

Operators: `<`, `<=`, `>`, `>=`, `=`, `!=`

### String Fields
`url`, `ext`, `acodec`, `vcodec`, `container`, `protocol`, `language`, `dynamic_range`, `format_id`, `format`, `format_note`, `resolution`

Operators: `=` (equals), `^=` (starts with), `$=` (ends with), `*=` (contains), `~=` (regex), plus `!` prefix to negate (e.g. `vcodec!*=av01`, `protocol!=m3u8_native`).

### Practical Format Examples
```bash
# Best up to 1080p in MP4-compatible H.264 + AAC (broadest device/QuickTime/Premiere compatibility)
yt-dlp -f "bv*[height<=1080][vcodec^=avc1]+ba[acodec^=mp4a]/b[height<=1080][ext=mp4]/b" "URL"

# Cap filesize under 100 MB
yt-dlp -f "bv*[filesize<100M]+ba/b[filesize<100M]" "URL"

# Best 60fps 4K video + Opus audio
yt-dlp -f "bv*[height<=2160][fps>=60]+ba[acodec=opus]/bv*+ba/b" "URL"

# Audio-only in highest quality M4A or Opus
yt-dlp -f "ba[ext=m4a]/ba" "URL"

# Download both 1080p video and audio-only file in one pass
yt-dlp -f "bv*[height<=1080]+ba,ba" "URL"
```

---

## 4. Format Sorting (`-S` / `--format-sort`)

Instead of complex `-f` filters, `-S` sorts formats cleanly while keeping fallback safety. Prefix a field with `+` to reverse order (prefer smallest/lowest), or `:` to prefer a specific value order:

- **Default yt-dlp sort order:** `hasvid, ie_pref, lang, quality, res, fps, hdr:12, vcodec:vp9.2, channels, acodec, size, br, asr, proto, ext, hasaud, source, id`
- **Key sort fields:** `res`, `fps`, `hdr`, `vcodec`, `acodec`, `vext`, `aext`, `ext`, `lang`, `size`, `br`, `vbr`, `abr`, `asr`, `channels`, `tbr`

```bash
# Prefer H.264 + AAC MP4 (same strategy used by `-t mp4`), up to 1080p
yt-dlp -S "res:1080,vcodec:h264,acodec:aac,ext:mp4:m4a" "URL"

# Smallest file size that is at least 720p (or smallest overall with +size)
yt-dlp -S "+size,+br" "URL"

# Prefer free open formats (WebM/VP9/AV1/Opus/MKV)
yt-dlp --prefer-free-formats -S "ext" "URL"

# Force user sort order ahead of language/extractor preferences
yt-dlp --format-sort-force -S "res:1080,fps" "URL"
```

---

## 5. Multi-Stream Merging & Containers

- **Target merge container:** `--merge-output-format FORMAT` (`mp4`, `mkv`, `webm`, `mov`, `avi`, `flv`, or fallback chain `"mp4/mkv"`).
- **Multiple video or audio tracks in one file:**
  ```bash
  # Merge English and Japanese dubbed audio tracks into a single MKV
  yt-dlp --audio-multistreams -f "bv*+ba[language=en]+ba[language=ja]" --merge-output-format mkv "URL"

  # Merge multiple video angles/streams
  yt-dlp --video-multistreams -f "bv1+bv2+ba" --merge-output-format mkv "URL"
  ```
- **Preset aliases (`-t`):**
  - `-t mp4` → `--merge-output-format mp4 --remux-video mp4 -S vcodec:h264,lang,quality,res,fps,hdr:12,acodec:aac`
  - `-t mkv` → `--merge-output-format mkv --remux-video mkv`
