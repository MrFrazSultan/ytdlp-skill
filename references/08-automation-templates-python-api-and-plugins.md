# 08 · Output Templates, Automation Hooks, Python API & Community Plugins

## Table of Contents
1. [Output Templates (`-o`) & Path Routing (`-P`)](#1-output-templates--o--path-routing--p)
2. [Lifecycle Execution Hooks (`--exec`) & Progress Templates](#2-lifecycle-execution-hooks---exec--progress-templates)
3. [Built-in Presets (`-t`) & Custom CLI Aliases (`--alias`)](#3-built-in-presets--t--custom-cli-aliases---alias)
4. [Embedding `yt-dlp` in Python (`yt_dlp.YoutubeDL`)](#4-embedding-yt-dlp-in-python-yt_dlpyoutubedl)
5. [Plugin Architecture (`yt_dlp_plugins`)](#5-plugin-architecture-yt_dlp_plugins)
6. [Verified Community Plugins & Ecosystem Extensions](#6-verified-community-plugins--ecosystem-extensions)

---

## 1. Output Templates (`-o`) & Path Routing (`-P`)

### General Field Syntax
```text
%(name[.keys][addition][>strf][,alternate][&replacement][|default])[flags][width][.precision][length]type
```

### Routing Different File Types (`-P` and `-o`)
Prefixes supported by both `-P` (folder) and `-o` (filename template):
`home` (default for `-P`), `temp` (staging folder before moving to `home`), `subtitle`, `thumbnail`, `description`, `infojson`, `link`, `pl_thumbnail`, `pl_description`, `pl_infojson`, `chapter`, `pl_video`.

Passing an empty template disables writing that type (e.g., `--write-thumbnail -o "thumbnail:"` writes only playlist thumbnails).

```bash
# Organize by channel & upload date; separate folders for thumbnails & subtitles; temp staging
yt-dlp -P "home:~/Videos/yt-dlp" -P "temp:/tmp/ytdlp" \
  -P "thumbnail:thumbnails" -P "subtitle:subtitles" \
  -o "%(uploader,channel|Unknown)s/%(upload_date>%Y-%m-%d|NA)s - %(title).120B [%(id)s].%(ext)s" \
  --write-thumbnail --write-subs "URL"

# Conditional formatting: include playlist index only when inside a playlist
yt-dlp -o "%(playlist_index&{} - |)s%(title)s [%(id)s].%(ext)s" "URL"
```

### Cross-OS Filename Sanitization
- `--restrict-filenames`: ASCII only, replaces spaces & `&`.
- `--windows-filenames`: Forces Windows-safe characters (`\ / : * ? " < > |`) on any OS.
- `--trim-filenames LENGTH`: Truncates filename (excluding extension) to `LENGTH` chars.
- `-w` (`--no-overwrites`), `--force-overwrites`, `--output-na-placeholder TEXT` (default `"NA"`).

---

## 2. Lifecycle Execution Hooks (`--exec`) & Progress Templates

### Valid `WHEN` Stages (for `--exec`, `--print`, `--parse-metadata`, `--replace-in-metadata`, `--use-postprocessor`)
1. `pre_process` — Immediately after metadata extraction
2. `after_filter` — After video passes `--match-filters`
3. `video` — After format selection, before download/output
4. `before_dl` — Just before each format download begins
5. `post_process` — After each video download + postprocessing
6. `after_move` *(default for `--exec`)* — After moving final file to its `home` location
7. `after_video` — After downloading & processing all formats of a video
8. `playlist` — After the entire playlist finishes

*Security rule:* Inside `--exec`, only `i`/`d`, `f`, and `q` (shell-quoted) format specifiers are permitted.

```bash
# Run whisper/script after final file move
yt-dlp --exec "after_move:echo Downloaded %(filepath)q" "URL"

# Notify on playlist completion
yt-dlp --exec "playlist:echo Finished %(playlist_title)q" "PLAYLIST_URL"

# Machine-readable progress output
yt-dlp --newline --progress-template "download:%(progress._percent_str)s|%(progress.speed)s|%(progress.eta)s" "URL"
```

---

## 3. Built-in Presets (`-t`) & Custom CLI Aliases (`--alias`)

- **Built-in presets:**
  - `-t mp3`: `-f 'ba[acodec^=mp3]/ba/b' -x --audio-format mp3`
  - `-t aac`: `-f 'ba[acodec^=aac]/ba[acodec^=mp4a.40.]/ba/b' -x --audio-format aac`
  - `-t mp4`: `--merge-output-format mp4 --remux-video mp4 -S vcodec:h264,lang,quality,res,fps,hdr:12,acodec:aac`
  - `-t mkv`: `--merge-output-format mkv --remux-video mkv`
  - `-t sleep`: `--sleep-subtitles 5 --sleep-requests 0.75 --sleep-interval 10 --max-sleep-interval 20`
- **Custom `--alias`:** Define reusable parameterized shortcuts in config files or CLI:
  ```bash
  --alias get-audio,-X "-S aext:{0},abr -x --audio-format {0}"
  ```

---

## 4. Embedding `yt-dlp` in Python (`yt_dlp.YoutubeDL`)

```python
import json
from yt_dlp import YoutubeDL

# 1. Extract full metadata/transcripts/formats WITHOUT downloading media
ydl_opts = {"quiet": True, "no_warnings": True}
with YoutubeDL(ydl_opts) as ydl:
    info = ydl.extract_info("https://www.youtube.com/watch?v=YE7VzlLtp-4", download=False)
    clean_info = ydl.sanitize_info(info)  # Guaranteed JSON-serializable
    print(clean_info["title"], len(clean_info.get("formats", [])))

# 2. Download with progress hook + SponsorBlock + custom options
def on_progress(d):
    if d["status"] == "finished":
        print("Finished downloading:", d["filename"])

opts = {
    "format": "bv*+ba/b",
    "merge_output_format": "mp4",
    "writesubtitles": True,
    "writeautomaticsub": True,
    "subtitleslangs": ["en.*"],
    "progress_hooks": [on_progress],
}
with YoutubeDL(opts) as ydl:
    ydl.download(["https://www.youtube.com/watch?v=YE7VzlLtp-4"])
```

*(Tip: Use `devscripts/cli_to_api.py` in the `yt-dlp` repo to translate any CLI flag list into exact `YoutubeDL(opts)` Python dictionary keys.)*

---

## 5. Plugin Architecture (`yt_dlp_plugins`)

`yt-dlp` loads Python plugin packages exposing `yt_dlp_plugins/extractor/*.py` or `yt_dlp_plugins/postprocessor/*.py` automatically from:

| OS | Default Plugin Directories |
|---|---|
| **macOS / Linux** | `~/.config/yt-dlp/plugins/`, `~/.config/yt_dlp_plugins/`, `~/.local/share/yt_dlp_plugins/`, `/etc/yt-dlp/plugins/` (plus any installed in Python `site-packages` under `yt_dlp_plugins/`) |
| **Windows** | `%APPDATA%\yt-dlp\plugins\`, `%APPDATA%\yt_dlp_plugins\`, `<exe_dir>\yt-dlp-plugins\` (plus Python `site-packages`) |

CLI controls:
- `--plugin-dirs DIR`: Add extra plugin search paths.
- `--no-plugin-dirs`: Ignore all plugin directories.
- `--use-postprocessor NAME[:ARGS]`: Enable plugin postprocessor `NAME` with semicolon-delimited `KEY=VALUE` args (e.g., `when=post_process`).

---

## 6. Verified Community Plugins & Ecosystem Extensions

All plugins below are verified from `yt-dlp/yt-dlp-wiki` (`Plugins.md` & `PO Token Guide.md`):

### A. YouTube Anti-Bot & PO Token Providers
| Plugin | Repo / Author | Category | Purpose & When to Use |
|---|---|---|---|
| `bgutil-ytdlp-pot-provider` | `Brainicism/bgutil-ytdlp-pot-provider` *(yt-dlp maintainer)* | PO Token Provider | Generates Proof-of-Origin (PO) tokens via BgUtils (Node/Deno/HTTP server or script) to prevent YouTube HTTP 403 / `"Sign in to confirm you're not a bot"` blocks without needing account cookies. Installable via `pip install bgutil-ytdlp-pot-provider` (+ provider server/script). |
| `yt-dlp-getpot-wpc` | `coletdjnz/yt-dlp-getpot-wpc` *(yt-dlp core maintainer)* | PO Token Provider | Uses a real local browser session via WebView/Playwright/Chrome to mint YouTube PO tokens as an alternative/fallback provider. |
| `yt-dlp-get-pot` | `coletdjnz/yt-dlp-get-pot` | PO Token Framework | Plugin framework enabling external PO token providers to hook into `yt-dlp`. |
| `yt-dlp-ejs` | `yt-dlp/ejs` *(official companion)* | JS Challenge Solver | Supplies the external JavaScript solver bundle required by YouTube extractors (bundled automatically in `yt-dlp[default]`). |

### B. Community Extractor & Auth Helpers
| Plugin | Repo / Author | Category | Purpose & When to Use |
|---|---|---|---|
| `yt-dlp-YTAgeGateBypass` | `pukkandan/yt-dlp-YTAgeGateBypass` | Extractor | Bypasses YouTube age-gate restrictions using an external account proxy when browser cookies are not desired. |
| `yt-dlp-ChromeCookieUnlock` | `seproDev/yt-dlp-ChromeCookieUnlock` & `csm10495` | Utility / Auth | Unlocks locked Chromium cookie SQLite databases on **Windows** so `--cookies-from-browser chrome` works even while Chrome is running. |

### C. Community Postprocessors & Metadata Enhancers
| Plugin | Repo / Author | Category | Purpose & When to Use |
|---|---|---|---|
| `yt-dlp-dearrow` | `QuantumWarpCode/yt-dlp-dearrow` | Postprocessor | Replaces clickbait YouTube titles/thumbnails with crowd-sourced, accurate titles from the **DeArrow** API. |
| `yt-dlp-returnyoutubedislike` | `pukkandan/yt-dlp-returnyoutubedislike` | Postprocessor | Fetches community dislike counts from `returnyoutubedislike.com` and injects them into YouTube video metadata / `.info.json`. |
| `srt_fix` | `bindestriche/srt_fix` | Postprocessor | Removes duplicate overlapping lines created when converting YouTube `--write-auto-subs` rolling captions into `.srt`. |
| `yt-dlp-replaygain` | `Eboreg/yt-dlp-replaygain` | Postprocessor | Computes and writes track and album ReplayGain tags onto downloaded audio tracks/playlists. |
| `yt-dlp-FixupMtime` | `bradenhilton/yt-dlp-FixupMtime` | Postprocessor | Sets downloaded file `mtime` timestamps to any metadata date field (e.g. `upload_date`). |
| `yt-dont-lock-p` | `Grub4K/yt-dont-lock-p` | System Utility | Acquires an OS wake lock during long `yt-dlp` batch downloads so the machine does not sleep mid-queue. |

> **Security Note:** Community plugins execute arbitrary Python code inside `yt-dlp`'s process. Always inspect source repositories and pin trusted releases before installing.
