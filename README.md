# yt-dlp Master Agent Skill (macOS · Linux · Windows)

A comprehensive, cross-platform AI Agent Skill and capability encyclopedia for **`yt-dlp`**. It teaches AI coding agents and CLI users every capability `yt-dlp` provides—far beyond basic YouTube downloads—while automatically auditing, updating, and installing the full `yt-dlp` runtime ecosystem (`ffmpeg`, `ffprobe`, `deno`, `node`, `bun`, `quickjs`, `yt-dlp-ejs`, `curl_cffi`, `mutagen`, `pycryptodomex`, `brotli`, `websockets`, `aria2c`, `atomicparsley`, Linux `secretstorage`, and optional PO Token plugins) globally on **macOS**, **Linux**, and **Windows**.

---

> **Strict Content Policy (All Languages):** Pornographic, sexually explicit, adult tube, cam, and hentai websites are **prohibited in every language**. The skill enforces this via agent instructions, a guarded CLI wrapper ([`scripts/safe_ytdlp.py`](scripts/safe_ytdlp.py)), a native `yt-dlp` blocker plugin ([`block_adult.py`](scripts/plugins/block_adult/yt_dlp_plugins/extractor/block_adult.py)), and global `yt-dlp` config rules (`--age-limit 17` + `--use-extractors` adult exclusions) installed automatically by the bootstrap scripts.

## What This Skill Does

1. **Auto-Preflight (Check → Update → Install Missing):**
   - Ships [`scripts/bootstrap_ytdlp.sh`](scripts/bootstrap_ytdlp.sh) (macOS & Linux) and [`scripts/bootstrap_ytdlp.ps1`](scripts/bootstrap_ytdlp.ps1) (Windows PowerShell).
   - Audits installed vs. missing CLI tools, JS runtimes, and Python optional libraries.
   - Updates everything already installed and installs missing dependencies globally so `yt-dlp` runs with full capabilities on any OS.
2. **Progressive-Disclosure Agent Skill ([`SKILL.md`](SKILL.md)):**
   - Keeps top-level agent instructions concise while routing to 8 deep, self-contained reference manuals under [`references/`](references/) so agents only load what a task needs.
3. **Complete Platform, CLI, Research, API & Community Plugin Coverage:**
   - Documents all `1,756` registered extractors, `17` CLI option groups, zero-download content research & comment mining, format selection/sorting grammar, segment/chapter editing, subtitles/transcripts/live chat, SponsorBlock, livestreams, browser cookie & cable MSO auth, TLS impersonation, automation hooks, `yt_dlp.YoutubeDL` Python embedding, and verified community plugins.

---

## Repository Structure

```text
.
├── SKILL.md                                                 # Agent skill entrypoint & routing map
├── README.md                                                # Project overview & complete capability list
├── scripts/
│   ├── bootstrap_ytdlp.sh                                   # macOS & Linux preflight, updater, installer & guard
│   ├── bootstrap_ytdlp.ps1                                  # Windows PowerShell preflight, updater, installer & guard
│   ├── safe_ytdlp.py                                        # Guarded wrapper blocking porn sites in all languages
│   └── plugins/block_adult/yt_dlp_plugins/extractor/
│       └── block_adult.py                                   # Native yt-dlp plugin blocking adult domains globally
└── references/
    ├── 01-environment-setup-cross-platform.md               # OS setup, dependencies, global configs, JS runtimes
    ├── 02-extractors-and-platforms.md                       # 1,756 extractors, search prefixes, generic fallback, extractor args
    ├── 03-format-selection-and-quality.md                   # -f selectors, predicates, -S sorting, multi-stream merging
    ├── 04-segments-chapters-and-editing.md                  # --download-sections, chapters, -x audio, remux/recode, --ppa
    ├── 05-subtitles-transcripts-thumbnails-metadata.md      # Subs, auto-transcripts, live_chat, thumbnails, JSON, comments
    ├── 06-sponsorblock-livestreams-playlists-filtering.md   # SponsorBlock, live DVR, playlist slicing, filters, archives
    ├── 07-auth-network-antibot-and-downloaders.md           # Browser cookies, .netrc, MSOs, --impersonate, proxies, aria2c
    ├── 08-automation-templates-python-api-and-plugins.md    # Output templates, --exec, Python API & community plugins
    ├── 09-content-research-and-comment-mining.md            # Zero-download research, comments, heatmaps, social metrics
    └── 10-streaming-protocols-chunk-assembly-and-cloud-hosts.md # HLS/DASH/Mux/Cloudflare chunk assembly & non-social hosts
```

---

## Complete List of `yt-dlp` Capabilities Covered

### 1. Multi-Platform & Site Extraction (`1,756` Registered Extractors)
- **YouTube Full Suite:** Standard videos, Shorts, Clips, Playlists, Channel tabs (`/videos`, `/shorts`, `/streams`, `/playlists`, `/podcasts`, `/releases`), Watch Later, History, Favorites, Subscriptions, Recommended, Notifications, YouTube Music search URLs, and live stream embeds.
- **Social & Short-Form Video:**
  - **Instagram:** Posts, Reels, carousels, Stories (`instagram:story`), Hashtag feeds (`instagram:tag`), iOS extractor *(notes when feed extractors like `instagram:user` are marked `CURRENTLY BROKEN`)*.
  - **TikTok:** Watermark-free/original videos, User feeds (`tiktok:user`), Collections (`tiktok:collection`), Livestreams (`tiktok:live`).
  - **X / Twitter:** Tweet videos/GIFs, multi-video posts, Spaces audio (`twitter:spaces`), Broadcasts, Cards, Amplify.
  - **Facebook:** Videos, Reels (`facebook:reel`), Ad Library (`facebook:ads`), embedded plugin videos.
  - **Reddit:** `v.redd.it` DASH/HLS video+audio auto-merged via `ffmpeg`, plus embedded media.
  - **LinkedIn & Pinterest:** LinkedIn videos, Events, LinkedIn Learning courses; Pinterest video pins & collections.
- **Streaming, VOD, Audio & Regional Platforms:**
  - **Twitch & Vimeo:** Live streams, VODs, Clips, Collections, password-protected & domain-restricted Vimeo embeds.
  - **Audio & Podcasts:** SoundCloud (tracks, sets, playlists, search), Bandcamp (lossless FLAC/WAV tracks, albums, weekly), Apple Podcasts, Mixcloud, Audiomack, BBC Sounds, NPR.
  - **Chinese & East Asian Platforms:** **Douyin**, **Xiaohongshu (RedNote)**, **Weibo** (`WeiboUser`, `WeiboVideo`), **Bilibili** (28 classes incl. Bangumi, Cheese, `BiliIntl`, `BiliLive`), **Ixigua**, **Toutiao**, **Youku**, **iQIYI**, **Tencent Video (`vqq`)**, **MangoTV**, **Sohu**, **CCTV**, **AcFun**, **Douyu**, **Huya**, **QQ Music**, **NetEase Cloud Music**, **Ximalaya** podcasts, **Zhihu**, **Meipai**, **BaiduVideo**, plus Japanese **Niconico**, **TVer**, and **AbemaTV**.
  - **Broadcast TV & International:** Dailymotion, BBC, CNN, NBC, CBS, PBS, Arte, ZDF, ARD, France.tv, SVT, RAI, CBC, VK, Rutube + **430+ Adobe Pass MSO** cable TV providers.
- **Built-in Search Prefixes (No URL Needed):** `ytsearchN:`, `gvsearchN:` (Google Videos), `scsearchN:` (SoundCloud), `bilisearchN:`, `nicosearchN:`, `nicosearchdate:`, `yvsearch:`, `rkfnsearch:`, `prxstories:`, `prxseries:`, plus `--default-search auto`.
- **Generic & HTML5 Fallback:** Extracts direct `<video>`/`<audio>`, `.m3u8` (HLS), `.mpd` (DASH), JSON-LD, OpenGraph, RSS/Atom podcast feeds, and embedded iframes on unlisted websites.
- **Extractor Control:** `--list-extractors`, `--extractor-descriptions`, `--use-extractors` (regex/include/exclude), `--extractor-args` (YouTube `player_client`, `po_token`, `comment_sort`, Twitter `api=syndication`, etc.).

### 2. Format Selection, Quality Sorting & Multi-Stream Merging
- **Format Inspection:** `-F` (`--list-formats`), `--check-formats`, `--check-all-formats`.
- **Granular Format Grammar (`-f`):** `bv*`, `ba`, `b`, `w*`, precedence fallbacks (`/`), simultaneous multi-format downloads (`,`), grouped filters `(mp4,webm)[height<480]`, `all`.
- **Numeric & String Predicates:** Filter by `height`, `width`, `fps`, `filesize`, `tbr`, `vbr`, `abr`, `asr`, `vcodec`, `acodec`, `ext`, `container`, `protocol`, `language`, `dynamic_range` (with `?` fallback for unknown fields and `!` negation).
- **Custom Sort Order (`-S` / `--format-sort`):** Sort by resolution, fps, HDR, codec (`vcodec:h264`, `acodec:aac`), container (`ext`), bitrate, filesize (`+size`), or `--prefer-free-formats`.
- **Multi-Stream Merging:** Merge separate DASH/HLS video & audio (`--merge-output-format mp4/mkv/webm/mov/avi/flv`) or combine multiple video/audio tracks (`--video-multistreams`, `--audio-multistreams` for multi-language dubs).

### 3. Segments, Chapters, Audio Extraction & Video Editing
- **Time-Range & Chapter Slicing (`--download-sections`):** Download arbitrary timestamp ranges (`*01:30-03:45`, negative offsets from end, `*00:00-inf`), `*from-url` (`?t=` parameters), or chapter regexes—without downloading the full video.
- **Chapter Splitting & Removal:** `--split-chapters` (into per-chapter files with `chapter:` templates), `--remove-chapters REGEX`, `--force-keyframes-at-cuts` (frame-accurate cut re-encoding).
- **Audio-Only Extraction (`-x`):** Extract/convert to `best`, `aac`, `alac`, `flac`, `m4a`, `mp3`, `opus`, `vorbis`, or `wav` with VBR/CBR `--audio-quality`.
- **Remuxing & Re-Encoding:** Lossless container switching (`--remux-video` with conditional rules like `aac>m4a/mov>mp4/mkv`) and codec transcoding (`--recode-video`, including `gif`).
- **Playlist Concatenation & Raw FFmpeg Control:** `--concat-playlist` (`multi_video`, `always`, `never`) and `--postprocessor-args` (`--ppa`) targeting specific postprocessors and input/output streams (`_i`, `_o`).

### 4. Subtitles, Transcripts, Live Chat, Thumbnails & Metadata
- **Subtitles & Transcripts:** `--list-subs`, `--write-subs` (manual), `--write-auto-subs` (auto-generated/translated), `--sub-langs` (regexes & exclusions like `all,-live_chat`), `--sub-format`, `--convert-subs` (`srt`, `vtt`, `ass`, `lrc`), `--embed-subs`.
- **Live Chat Capture:** Download YouTube `live_chat` and `live_chat_replay` JSON tracks.
- **Thumbnails & Cover Art:** `--list-thumbnails`, `--write-thumbnail`, `--write-all-thumbnails`, `--convert-thumbnails` (`jpg`, `png`, `webp`), `--embed-thumbnail`.
- **Metadata, Comments, JSON & Heatmaps:** `--write-info-json` (includes formats, chapters, descriptions, storyboards, YouTube `heatmap` most-replayed curves), `--load-info-json` (offline replay), `--write-comments`, `--write-description`, `--embed-metadata`, `--embed-chapters`, `--embed-info-json` (MKV/MKA attachment), `--xattrs` (Dublin Core / XDG), `--mtime`.
- **Dynamic Metadata Rewriting:** `--parse-metadata` (regex extraction across fields, `meta_*` tag overrides, `additional_urls` extraction from descriptions!) and `--replace-in-metadata`.
- **Structured Machine Output:** `-j` / `-J` (`--dump-json` / `--dump-single-json`), `-O` / `--print [WHEN:]TEMPLATE`, `--print-to-file`, `--simulate`, `--skip-download`.
- **OS Internet Shortcuts:** `--write-link` (`.webloc` on macOS, `.url` on Windows, `.desktop` on Linux).

### 5. SponsorBlock Integration (YouTube)
- **Mark or Remove Segments:** `--sponsorblock-mark` (embed SponsorBlock segments as chapters) and `--sponsorblock-remove` (physically cut out segments).
- **All 11 Categories:** `sponsor`, `intro`, `outro`, `selfpromo`, `preview`, `filler`, `interaction`, `music_offtopic`, `hook`, `poi_highlight`, `chapter` (`all`, `default`, `-exclusions`), customizable via `--sponsorblock-chapter-title` and `--sponsorblock-api`.

### 6. Livestreams, Playlists, Filtering & Deduplication
- **Livestreams & Premieres:** `--live-from-start` (DVR capture on YouTube, Twitch, TVer, mellow-fan, WhoWatch), `--wait-for-video MIN[-MAX]`, `--hls-use-mpegts`, `--hls-split-discontinuity`, `--allow-dynamic-mpd`.
- **Playlists & Batch Queues:** `-I` / `--playlist-items` Python-style slicing (`1:3,7,-5::2`, reverse `::-1`), `--flat-playlist`, `--lazy-playlist`, `--playlist-random`, `-a` / `--batch-file` (including stdin `-`).
- **Smart Filtering:** `--match-filters` & `--break-match-filters` (boolean/numeric/regex expressions on any metadata field, or interactive `-`), `--date` / `--datebefore` / `--dateafter` (relative dates like `today-2weeks`), `--min-filesize` / `--max-filesize`, `--age-limit`, `--max-downloads`.
- **Incremental Sync:** `--download-archive FILE`, `--break-on-existing`, `--break-per-input`, `--force-write-archive`.

### 7. Authentication, Anti-Bot Bypass, Network & External Downloaders
- **Browser Cookie Import (`--cookies-from-browser`):** Chrome, Safari, Firefox, Brave, Edge, Chromium, Opera, Vivaldi, Whale (including profiles, Firefox containers, and Linux keyrings `gnomekeyring`/`kwallet`), plus Netscape `--cookies`.
- **Credentials & Cable TV:** `-u`/`-p`/`-2` (2FA), `--netrc` / `--netrc-cmd`, `--video-password`, Adobe Pass `--ap-mso`, client TLS certificates.
- **YouTube JS & PO Token Architecture:** External JS runtimes (`--js-runtimes` for `deno`, `node`, `quickjs`, `bun`), `yt-dlp-ejs`, `--remote-components`, and PO Token support.
- **TLS Impersonation & Network Controls:** `--impersonate` (via `curl_cffi`: Chrome, Safari, Firefox, Edge, Tor), HTTP/HTTPS/SOCKS5 `--proxy`, `--geo-verification-proxy`, `--xff` (`X-Forwarded-For` country/CIDR), `-4`/`-6`, `--add-headers`.
- **Speed, Retries & External Downloaders:** `-N` concurrent fragments, `-r` rate limit, `--throttled-rate`, `--http-chunk-size`, `--retry-sleep` (linear/exponential backoff), `-t sleep`, external `--downloader` (`aria2c`, `curl`, `ffmpeg`, `wget`, `axel`, `httpie`), `--fixup`, and debug flags (`--dump-pages`, `--write-pages`, `--print-traffic`).

### 8. Automation, Python API & Community Plugins
- **Output Templates & Routing (`-o`, `-P`):** Python format mini-language with slicing, conditionals, defaults, and per-type paths (`home`, `temp`, `subtitle`, `thumbnail`, `description`, `infojson`, `chapter`, `pl_video`), plus `--windows-filenames` / `--restrict-filenames`.
- **Lifecycle Hooks & Presets:** `--exec [WHEN:]CMD` across all 8 stages (`pre_process`, `after_filter`, `video`, `before_dl`, `post_process`, `after_move`, `after_video`, `playlist`), `--progress-template`, built-in `-t` presets (`mp3`, `aac`, `mp4`, `mkv`, `sleep`), custom `--alias`.
- **Embeddable Python Library (`yt_dlp.YoutubeDL`):** Programmatic metadata extraction (`extract_info(..., download=False)` + `sanitize_info`), custom format selectors, progress & postprocessor hooks.
- **Plugin System (`yt_dlp_plugins`) & Documented Community Plugins:**
  - *PO Token Providers:* `bgutil-ytdlp-pot-provider`, `yt-dlp-getpot-wpc`, `yt-dlp-get-pot`
  - *JS Solver:* `yt-dlp-ejs`
  - *Auth & Age Bypass:* `yt-dlp-YTAgeGateBypass`, `yt-dlp-ChromeCookieUnlock`
  - *Postprocessors & Utilities:* `yt-dlp-dearrow`, `yt-dlp-returnyoutubedislike`, `srt_fix`, `yt-dlp-replaygain`, `yt-dlp-FixupMtime`, `yt-dont-lock-p`

### 9. Content Research, Audience Intelligence & Comment Mining
- **Zero-Download Research Engine:** Use `--skip-download`, `-s`/`--simulate`, `-j`/`-J`, `-O`/`--print-to-file`, and `--flat-playlist` to mine metrics, transcripts, and comments without downloading media files.
- **Cross-Platform Comment Extraction (`--write-comments`):** Verified `_get_comments` support on **YouTube** (`comment_sort=top|new`, 5-level `max_comments`), **Instagram** (posts/Reels), **SoundCloud** (timed comments + `comments_sort_by`), **Bilibili** (comments + replies), **Patreon**, **Rokfin**, **Niconico Channel+**, **GameJolt**, **Mixch**, **BannedVideo**, and **PiaLive** *(note: TikTok exposes `comment_count` metrics without scraping comment text)*.
- **YouTube Advanced Research:** Channel tabs (`/videos`, `/shorts`, `/streams`, `/playlists`, `/membership`, `/podcasts`, `/releases`, `/@handle/search?query=...`), personal feeds (`history`, `watchlater`, `subscriptions`, `recommended`, `notif`), Shorts audio pivots (`youtube:shorts:pivot:audio`), date-sorted search URLs (`sp=CAI`), `youtubetab:approximate_date`, `youtube:lang=CODE`, `youtube:player_skip`, and standalone `heatmap` ("Most Replayed" peaks) export.
- **Social Network Research Signals:**
  - **Instagram:** Stories, Hashtag feeds, Reels/carousels, comment mining, engagement counts, `instagram:app_id=web|ios`.
  - **TikTok & Douyin:** User feeds, collections, livestreams, native captions/subtitles (`--write-subs`), `view_count`/`like_count`/`repost_count`/`comment_count`, music metadata.
  - **Facebook / X / SoundCloud / LinkedIn / Twitch / Pinterest:** **Facebook Ad Library** (`facebook:ads` competitor ad research), Twitter Spaces & `twitter:api=syndication`, SoundCloud `trackstation` & `related`, LinkedIn Learning courses/events, Twitch Clips/Collections, Pinterest boards.

### 10. Chunked Streaming Protocols, Auto-Assembly & Non-Social Platforms
- **Automatic Chunk Download & Reassembly:** Natively parses **HLS (`.m3u8` → `.ts`/`.fmp4` chunks)**, **MPEG-DASH (`.mpd` → `.m4s` chunks)**, **Microsoft Smooth Streaming (`.ism`)**, **Adobe HDS (`.f4m`)**, **RTMP/RTMPE**, and **WebSocket** streams—downloading fragments concurrently (`-N`), decrypting AES-128 HLS via `pycryptodomex`, splitting ad-break discontinuities (`--hls-split-discontinuity`), repairing timestamps (`--fixup`, `FixupM3u8`), and combining chunks + separate audio/video into one playable file via `ffmpeg`.
- **Direct Manifest Capture:** Pass raw `.m3u8`, `.mpd`, or `stream.mux.com` URLs directly with `--referer`, `--add-headers`, `--cookies`, or `--impersonate` when embedded inside protected pages.
- **Cloud Video Hosts & Embedded Players:** Dedicated extractors for **Mux** (`player.mux.com`, `stream.new/v`, `<mux-player>` / `<mux-video>` embeds + `playback-token`), **Cloudflare Stream**, **BunnyCDN**, **Wistia**, **JWPlatform**, **Brightcove**, **Kaltura**, **SproutVideo**, **Streamable**, **Loom**, and **Vimeo**.
- **Independent Streaming, Memberships, EdTech & Archives:** **Kick**, **Rumble**, **Odysee (`lbry`)**, **PeerTube**, **Nebula**, **Dropout**, **Patreon**, **Substack**, **Udemy**, **Teachable**, **LinkedIn Learning**, **Khan Academy**, **MIT OCW**, **media.ccc.de**, **SlidesLive**, **TED**, **Internet Archive (`archive.org`)**, **UN Web TV**, RSS/Atom feeds, and `file://` URLs.

---

## Quick Start

### 1. Install the Skill via `npx` (Recommended)

Install directly from GitHub into **Claude Code**, **OpenAI Codex**, **Antigravity / Gemini CLI**, Cursor, OpenCode, and other supported AI agents:

```bash
# Install globally for Claude Code, Codex, and Antigravity together
npx skills add MrFrazSultan/ytdlp-skill -g -a claude-code codex antigravity -y

# Or install globally for a specific agent:
npx skills add MrFrazSultan/ytdlp-skill -g -a claude-code -y   # Claude Code
npx skills add MrFrazSultan/ytdlp-skill -g -a codex -y         # OpenAI Codex
npx skills add MrFrazSultan/ytdlp-skill -g -a antigravity -y   # Antigravity / Gemini

# Or install globally across ALL detected agents
npx skills add MrFrazSultan/ytdlp-skill -g --all

# Install only in the current project (installs to .agents/skills for Codex/Antigravity and links .claude/skills for Claude Code)
npx skills add MrFrazSultan/ytdlp-skill -a claude-code codex antigravity -y

# Preview available skills without installing
npx skills add MrFrazSultan/ytdlp-skill --list

# Update installed skill later
npx skills update -g -y
```

### 2. Check, Update & Install All `yt-dlp` Dependencies Globally

**macOS / Linux:**
```bash
bash scripts/bootstrap_ytdlp.sh --check        # Audit installed vs missing capabilities
bash scripts/bootstrap_ytdlp.sh --apply        # Update installed tools + install missing ones globally
bash scripts/bootstrap_ytdlp.sh --apply --with-pot  # Optional: also install bgutil-ytdlp-pot-provider
```

**Windows (PowerShell):**
```powershell
powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -CheckOnly
powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply
powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply -WithPot
```

### 3. Manual Global Skill Installation (Claude Code, Codex & Antigravity)

**macOS / Linux (symlink into global agent directories):**
```bash
mkdir -p ~/.claude/skills ~/.codex/skills ~/.gemini/config/skills ~/.agents/skills

# Claude Code
ln -sfn "$(pwd)" ~/.claude/skills/yt-dlp

# OpenAI Codex (+ universal .agents/skills)
ln -sfn "$(pwd)" ~/.codex/skills/yt-dlp
ln -sfn "$(pwd)" ~/.agents/skills/yt-dlp

# Antigravity / Gemini
ln -sfn "$(pwd)" ~/.gemini/config/skills/yt-dlp
```

**Windows (PowerShell copy into global agent directories):**
```powershell
$dirs = @(
  "$env:USERPROFILE\.claude\skills\yt-dlp",
  "$env:USERPROFILE\.codex\skills\yt-dlp",
  "$env:USERPROFILE\.gemini\config\skills\yt-dlp",
  "$env:USERPROFILE\.agents\skills\yt-dlp"
)
foreach ($d in $dirs) {
  New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null
  Copy-Item -Recurse -Force . $d
}
```

---

## License & Notes

- Skill documentation & bootstrap scripts in this repository are provided for personal and agent automation use.
- `yt-dlp` itself is Unlicense; respects DRM boundaries (does not bypass commercial Widevine/FairPlay DRM).
