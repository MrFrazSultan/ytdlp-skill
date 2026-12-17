---
name: yt-dlp
description: Comprehensive cross-platform (macOS, Linux, Windows) yt-dlp skill covering all 1,756+ site extractors (YouTube, Instagram, TikTok, Douyin, Xiaohongshu/RedNote, Weibo, X/Twitter, Reddit, Facebook, Twitch, Kick, Vimeo, Mux, Cloudflare Stream, BunnyCDN, Wistia, Brightcove, Kaltura, Rumble, Odysee, PeerTube, Udemy, Patreon, SoundCloud, Bilibili, Youku, iQIYI, Tencent Video, QQ Music, NetEase Cloud Music, LinkedIn, Pinterest, Apple Podcasts, generic HTML5), chunked HLS/DASH/ISM/F4M auto-assembly, content research & comment mining, format selection, segment/chapter cutting, subtitles/transcripts/live chat, thumbnails, metadata/JSON/heatmaps, SponsorBlock, livestreams, cookies/auth, TLS impersonation, Python API, and community plugins. ALWAYS use this skill whenever the user mentions yt-dlp, downloading video/audio/reels/shorts/stories/podcasts/livestreams/chunks (.m3u8, .mpd, Mux, Cloudflare Stream) from any URL, doing content/competitor/channel research, reading/scraping comments, extracting transcripts/subtitles/thumbnails/metadata/heatmaps, clipping segments, removing sponsors, or setting up/updating yt-dlp and its ecosystem dependencies (ffmpeg, deno, node, bun, yt-dlp-ejs, curl_cffi, mutagen, pycryptodomex, aria2, PO token plugins).
---

# yt-dlp Master Skill (macOS · Linux · Windows)

> **PROHIBITED CONTENT POLICY (MANDATORY · ALL LANGUAGES):**
> Pornographic, sexually explicit, NSFW adult tube, cam, hentai, escort, or adult-only websites are **strictly prohibited in every language** (English, Chinese, Japanese, Korean, Russian, Spanish, French, German, Arabic, etc.). **Never** download, inspect, extract metadata/comments/subtitles/thumbnails from, search, or use `generic` / `.m3u8` / `.mpd` / plugins on any pornographic site or sexually explicit content. If a URL, domain, search query, or batch file points to a porn site in any language, refuse immediately without executing `yt-dlp`. When executing commands programmatically, use [`scripts/safe_ytdlp.py`](scripts/safe_ytdlp.py) and keep the global adult-guard config + `block_adult` plugin enabled.

`yt-dlp` is not just a YouTube downloader—it is a full-spectrum media extraction, filtering, downloading, post-processing, and automation engine supporting **1,756+ extractors**, direct search prefixes, arbitrary time/chapter slicing, transcript & live-chat capture, SponsorBlock editing, browser-cookie/MSO authentication, TLS fingerprint impersonation, and an embeddable Python API (`yt_dlp.YoutubeDL`).

---

## Step 1: Mandatory Preflight (Check → Update → Install Missing)

Before running non-trivial `yt-dlp` tasks—or whenever a capability such as YouTube JS challenge solving, `--impersonate`, merging, audio extraction, or segment cutting might be needed—run the bundled preflight script for the user's OS.

1. **Audit current environment (read-only first):**
   - **macOS / Linux:**
     ```bash
     bash scripts/bootstrap_ytdlp.sh --check
     ```
   - **Windows (PowerShell):**
     ```powershell
     powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -CheckOnly
     ```
2. **Update what is already installed and install anything missing:**
   - **macOS / Linux:**
     ```bash
     bash scripts/bootstrap_ytdlp.sh --apply
     # Optional: also install PO Token provider plugin (bgutil-ytdlp-pot-provider)
     bash scripts/bootstrap_ytdlp.sh --apply --with-pot
     ```
   - **Windows (PowerShell):**
     ```powershell
     powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply
     # Optional: also install PO Token provider plugin
     powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply -WithPot
     ```

The bootstrap scripts inspect, update, and install the complete capability stack across **macOS** (`brew` + `pip`), **Linux** (`apt`/`dnf`/`pacman`/`zypper` + `pip` + Deno), and **Windows** (`winget`/`scoop`/`choco` + `py -m pip`):
- Core: `yt-dlp[default,curl-cffi]` (includes `yt-dlp-ejs`, `mutagen`, `pycryptodomex`, `brotli`, `websockets`, `requests`, `certifi`, `urllib3`, `curl_cffi`)
- Media engine: `ffmpeg` + `ffprobe`
- JS runtimes (for YouTube EJS): `deno` (default/recommended), `node`, `bun`, `quickjs`
- Accelerators & legacy taggers: `aria2` (`aria2c`), `atomicparsley`
- Linux keyring decryption (for `--cookies-from-browser`): `secretstorage`

See [01-environment-setup-cross-platform.md](references/01-environment-setup-cross-platform.md) for manual commands, config file paths, and troubleshooting.

---

## Step 2: Capability Routing Map (Read Only What You Need)

| Capability Domain | When to Read | Reference File |
|---|---|---|
| **OS Setup, Configs, Deps & Auto-Updater** | Installing/updating on macOS, Linux, Windows; JS runtimes (`deno`/`node`/`bun`/`quickjs`); `yt-dlp-ejs`; `curl_cffi`; `mutagen`; `pycryptodomex`; global `config` files | [references/01-environment-setup-cross-platform.md](references/01-environment-setup-cross-platform.md) |
| **Supported Platforms, Extractors & Search** | YouTube tabs/Shorts/clips/music, Instagram, TikTok, X/Twitter, Reddit, Facebook, Twitch, Vimeo, Bilibili, SoundCloud, LinkedIn, Pinterest, Apple Podcasts, `generic`/HTML5, `ytsearch:`/`scsearch:`/`gvsearch:`, `--extractor-args` | [references/02-extractors-and-platforms.md](references/02-extractors-and-platforms.md) |
| **Format Selection, Sorting & Merging** | `-f` selectors, predicates (`[height<=1080]`), `-S` format sort, `--merge-output-format`, `--video-multistreams` / `--audio-multistreams`, `--prefer-free-formats`, `-F`, `--check-formats` | [references/03-format-selection-and-quality.md](references/03-format-selection-and-quality.md) |
| **Segments, Chapters, Audio & Transcoding** | `--download-sections` (timestamps/chapters/`*from-url`), `--split-chapters`, `--remove-chapters`, `--force-keyframes-at-cuts`, `-x` audio (`mp3`/`flac`/`m4a`/`opus`/`wav`), `--remux-video`, `--recode-video`, `--ppa`, `--concat-playlist` | [references/04-segments-chapters-and-editing.md](references/04-segments-chapters-and-editing.md) |
| **Subtitles, Transcripts, Thumbnails & Metadata** | `--write-subs`, `--write-auto-subs`, `--sub-langs`, `--convert-subs`, `--embed-subs`, YouTube `live_chat`, `--write-thumbnail` / `--write-all-thumbnails`, `--embed-thumbnail`, `--write-info-json`, `--load-info-json`, `--write-comments`, `--parse-metadata`, `--replace-in-metadata`, `-O`/`--print`, `-j`/`-J`, `--xattrs`, `--write-link` | [references/05-subtitles-transcripts-thumbnails-metadata.md](references/05-subtitles-transcripts-thumbnails-metadata.md) |
| **SponsorBlock, Livestreams, Playlists & Filters** | `--sponsorblock-mark`, `--sponsorblock-remove`, `--live-from-start`, `--wait-for-video`, `--hls-use-mpegts`, `-I` playlist slicing, `--flat-playlist`, `--batch-file`, `--download-archive`, `--match-filters`, `--date`/`--dateafter`/`--datebefore` | [references/06-sponsorblock-livestreams-playlists-filtering.md](references/06-sponsorblock-livestreams-playlists-filtering.md) |
| **Auth, Cookies, Proxies, Impersonation & Downloaders** | `--cookies-from-browser`, `--cookies`, `--netrc`/`--netrc-cmd`, `--ap-mso` (Adobe Pass TV), `--proxy`, `--xff`, `--geo-verification-proxy`, `--impersonate`, `--throttled-rate`, `-N` fragments, `--downloader aria2c/curl/ffmpeg`, `--fixup`, sleep/backoff | [references/07-auth-network-antibot-and-downloaders.md](references/07-auth-network-antibot-and-downloaders.md) |
| **Templates, Hooks, Python API & Community Plugins** | `-o` / `-P` output templates, `--exec` lifecycle stages, `-t` presets & `--alias`, `yt_dlp.YoutubeDL` Python embedding, PO Token plugins (`bgutil-ytdlp-pot-provider`, `yt-dlp-getpot-wpc`), `yt-dlp-dearrow`, `yt-dlp-returnyoutubedislike`, `yt-dlp-YTAgeGateBypass`, `yt-dlp-ChromeCookieUnlock`, `srt_fix`, `yt-dlp-replaygain`, `yt-dlp-FixupMtime`, `yt-dont-lock-p` | [references/08-automation-templates-python-api-and-plugins.md](references/08-automation-templates-python-api-and-plugins.md) |
| **Content Research, Audience & Comment Mining** | Zero-download competitor/channel auditing (`--flat-playlist` + `youtubetab:approximate_date`), reading comments (`--write-comments` across YouTube/Instagram/SoundCloud/Bilibili/Patreon + `comment_sort`/`max_comments`), date-sorted search URLs (`sp=CAI`), Shorts audio pivots, `heatmap` peaks, CSV/JSONL/Python research pipelines, Facebook Ad Library (`facebook:ads`), TikTok subtitles & metrics | [references/09-content-research-and-comment-mining.md](references/09-content-research-and-comment-mining.md) |
| **Chunked Streams, Mux & Non-Social Hosts** | Downloading & combining HLS (`.m3u8`), DASH (`.mpd`), ISM, F4M, RTMP, WebSocket chunks (`-N`, `--hls-split-discontinuity`, `--hls-use-mpegts`, `--fixup`), **Mux** (`stream.mux.com`, `<mux-player>`), **Cloudflare Stream**, **BunnyCDN**, **Wistia**, **JWPlatform**, **Brightcove**, **Kaltura**, **Kick**, **Rumble**, **Odysee**, **PeerTube**, **Nebula**, **Patreon**, **Udemy**, **MIT OCW**, **archive.org** | [references/10-streaming-protocols-chunk-assembly-and-cloud-hosts.md](references/10-streaming-protocols-chunk-assembly-and-cloud-hosts.md) |

---

## Step 3: Core Agent Execution Rules

1. **Inspect before downloading:** When unsure about available qualities, subtitles, or thumbnails, run non-destructive inspection flags first (`-F`, `--list-subs`, `--list-thumbnails`, `-J --flat-playlist`, or `-s`/`--simulate`).
2. **Respect container & codec compatibility:** Merging separate streams (`bv*+ba`) or cutting sections (`--download-sections`) requires `ffmpeg`. Without `--recode-video`, `--remux-video` only succeeds if the target container supports the source codecs.
3. **Never parse unstable human progress logs in automation:** Use `-j` / `-J`, `-O` / `--print [WHEN:]TEMPLATE`, `--print-to-file`, `--progress-template`, or the Python `YoutubeDL` API (`extract_info(..., download=False)` + `sanitize_info`).
4. **Mind JS runtime & PO Token requirements for YouTube:** Modern YouTube extraction relies on `yt-dlp-ejs` + an enabled JS runtime (`deno` by default; pass `--js-runtimes node` if using Node instead), and may require `--cookies-from-browser` or a PO Token provider plugin (`bgutil-ytdlp-pot-provider` / `yt-dlp-getpot-wpc`) on restricted/datacenter IPs.
5. **Know broken extractors:** Run `yt-dlp --list-extractors | grep "CURRENTLY BROKEN"` if a site fails immediately—for example, `instagram:user` and `tiktok:effect`/`tiktok:sound`/`tiktok:tag` are periodically marked broken upstream until patched, whereas single video/reel/post URLs work normally.
6. **Respect cookies, privacy & rate limits:** Use `-t sleep` (or `--sleep-requests` + `--sleep-interval` + `--max-sleep-interval`) for large playlists/channels, and treat `.info.json` and browser cookies as sensitive data (`--clean-info-json` is default; never expose user cookies).
7. **Verify outputs:** After running any download or extraction command, confirm the expected media/subtitle/thumbnail/JSON file exists and is non-empty.
