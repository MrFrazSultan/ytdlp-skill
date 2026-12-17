# 05 · Subtitles, Transcripts, Live Chat, Thumbnails, Metadata & Shortcuts

## Table of Contents
1. [Subtitles & Transcripts (`--write-subs`, `--write-auto-subs`)](#1-subtitles--transcripts---write-subs---write-auto-subs)
2. [YouTube Live Chat & Replay Capture](#2-youtube-live-chat--replay-capture)
3. [Thumbnails & Cover Art](#3-thumbnails--cover-art)
4. [Metadata, JSON, Comments, Heatmaps & Storyboards](#4-metadata-json-comments-heatmaps--storyboards)
5. [Modifying & Parsing Metadata (`--parse-metadata`, `--replace-in-metadata`)](#5-modifying--parsing-metadata---parse-metadata---replace-in-metadata)
6. [Targeted Output Printing (`-O` / `--print`, `-j`, `-J`)](#6-targeted-output-printing--o----print--j--j)
7. [OS Internet Shortcuts & Extended Attributes](#7-os-internet-shortcuts--extended-attributes)

---

## 1. Subtitles & Transcripts (`--write-subs`, `--write-auto-subs`)

`yt-dlp` extracts both creator-uploaded subtitles and platform auto-generated captions (usable as clean video transcripts).

```bash
# Inspect all manual & auto-generated subtitle tracks without downloading
yt-dlp --list-subs "URL"

# Download English manual + auto-generated transcripts as SRT without downloading video
yt-dlp --skip-download --write-subs --write-auto-subs --sub-langs "en.*" --convert-subs srt "URL"

# Download all languages EXCEPT YouTube live_chat
yt-dlp --skip-download --write-subs --sub-langs "all,-live_chat" "URL"

# Download video and embed English/Spanish subtitles inside MP4/MKV/WebM
yt-dlp --write-subs --sub-langs "en,es" --embed-subs --merge-output-format mkv "URL"
```

- **`--sub-format`:** Preference order before download, e.g., `srt/vtt/best` or `ass/srt/best`.
- **`--convert-subs`:** Convert downloaded captions via `ffmpeg` to `ass`, `lrc`, `srt`, or `vtt` (use `none` to disable).
- *Community Tip:* Auto-generated YouTube captions converted to `.srt` often repeat overlapping lines; the `srt_fix` community postprocessor plugin cleans those duplicates (see `08-automation-templates-python-api-and-plugins.md`).

---

## 2. YouTube Live Chat & Replay Capture

For live streams or VODs with chat replay, YouTube registers `live_chat` as a subtitle language (`ext: json`):

```bash
# Download ONLY the live chat replay JSON (no video)
yt-dlp --skip-download --write-subs --sub-langs "live_chat" "URL"

# Download all real subtitles without accidentally pulling massive live_chat JSON
yt-dlp --write-subs --sub-langs "all,-live_chat" "URL"
```

---

## 3. Thumbnails & Cover Art

```bash
# List all available thumbnail URLs and resolutions
yt-dlp --list-thumbnails "URL"

# Download highest-resolution thumbnail without downloading video, converted to PNG
yt-dlp --skip-download --write-thumbnail --convert-thumbnails png "URL"

# Download EVERY thumbnail variant/resolution
yt-dlp --skip-download --write-all-thumbnails "URL"

# Embed thumbnail as cover art inside video or audio file
yt-dlp --embed-thumbnail --convert-thumbnails jpg "URL"

# Save thumbnails into a dedicated subfolder
yt-dlp --write-thumbnail -P "thumbnail:./thumbnails" "URL"
```

Supported `--convert-thumbnails` formats: `jpg`, `png`, `webp` (supports conditional rules like `webp>png/jpg`).

---

## 4. Metadata, JSON, Comments, Heatmaps & Storyboards

- **Dump & reload metadata offline:**
  - `--write-info-json`: Writes complete `.info.json` (video info, formats, subtitles, chapters, thumbnails, `heatmap` most-replayed graph data, storyboard specs, uploader info).
  - `--no-clean-info-json`: Retains internal filename/http header keys (by default `--clean-info-json` strips sensitive/internal keys).
  - `--load-info-json FILE`: Replay downloads or post-processing offline from a saved `.info.json`.
  - `--write-playlist-metafiles` / `--no-write-playlist-metafiles`: Control playlist-level metadata files.
- **Descriptions & Comments:**
  - `--write-description`: Saves `.description` text file.
  - `--write-comments` (`--get-comments`): Fetches comment threads into `.info.json` (tune YouTube limits with `--extractor-args "youtube:comment_sort=top;max_comments=100,20,10,5"`).
- **Embed inside media files:**
  - `--embed-metadata` (`--add-metadata`): Writes title, date, artist, album, genre, description, synopsis, webpage URL, track/season/episode tags (plus chapters/infojson unless disabled).
  - `--embed-chapters` (`--add-chapters`): Writes chapter markers only.
  - `--embed-info-json`: Attaches the `.info.json` inside `.mkv` / `.mka` containers.
  - `--mtime`: Sets the file's modification timestamp from the HTTP `Last-modified` header.

---

## 5. Modifying & Parsing Metadata (`--parse-metadata`, `--replace-in-metadata`)

Transform fields dynamically before filename formatting and tag embedding:

```bash
# Parse "Artist - Title" from video title into artist and title fields
yt-dlp --parse-metadata "title:%(artist)s - %(title)s" --embed-metadata "URL"

# Regex extraction from description into embedded comment tag (multiline)
yt-dlp --parse-metadata "description:(?s)(?P<meta_comment>.+)" --embed-metadata "URL"

# Clear a default embedded tag (e.g. remove synopsis)
yt-dlp --parse-metadata ":(?P<meta_synopsis>)" --embed-metadata "URL"

# Replace underscores and spaces with hyphens in title and uploader
yt-dlp --replace-in-metadata "title,uploader" "[ _]" "-" "URL"

# Advanced: extract an additional URL from description and queue it for download!
yt-dlp --parse-metadata "description:(?P<additional_urls>https?://www\.vimeo\.com/\d+)" "URL"
```

Prefix fields with `meta_` to override embedded container tags, or `meta1_` / `meta2_` for per-stream tags (e.g. `meta1_language`).

---

## 6. Targeted Output Printing (`-O` / `--print`, `-j`, `-J`)

Never scrape noisy progress output in scripts—use structured output flags:

```bash
# Print full JSON per video (simulates download unless --no-simulate)
yt-dlp -j "URL"

# Print single JSON object for an entire playlist
yt-dlp -J --flat-playlist "PLAYLIST_URL"

# Print specific fields cleanly (implies --quiet and --simulate unless --no-simulate)
yt-dlp -O "%(id)s | %(duration_string)s | %(title)s" "URL"

# Print final saved file path AFTER download and post-processing move
yt-dlp --print "after_move:filepath" "URL"

# Append metadata rows to a CSV/log file
yt-dlp --print-to-file "%(upload_date)s,%(id)s,%(title)s" "catalog.csv" "URL"
```

---

## 7. OS Internet Shortcuts & Extended Attributes

- **Internet shortcuts:**
  - `--write-link`: Auto-detects OS (`.webloc` on macOS, `.url` on Windows, `.desktop` on Linux).
  - Or force a specific type: `--write-webloc-link`, `--write-url-link`, `--write-desktop-link`.
- **Extended filesystem attributes (`--xattrs`):**
  - Writes Dublin Core and XDG metadata (`user.dublincore.*`, `user.xdg.referrer.url`, etc.) directly into file xattrs on supported Linux/macOS filesystems.
