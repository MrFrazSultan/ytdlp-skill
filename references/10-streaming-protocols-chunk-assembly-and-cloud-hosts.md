# 10 · Chunked Streaming Protocols, Auto-Assembly & Non-Social Platforms

## Table of Contents
1. [How `yt-dlp` Downloads & Combines Chunked Streams Automatically](#1-how-yt-dlp-downloads--combines-chunked-streams-automatically)
2. [Supported Segmented & Live Streaming Protocols](#2-supported-segmented--live-streaming-protocols)
3. [Direct Manifest Capture (`.m3u8`, `.mpd`, `stream.mux.com`)](#3-direct-manifest-capture-m3u8-mpd-streammuxcom)
4. [Cloud Video Hosts & Embedded Streaming Players](#4-cloud-video-hosts--embedded-streaming-players)
5. [Independent Streaming, Creator Memberships, Education & Archives](#5-independent-streaming-creator-memberships-education--archives)
6. [Chunk Speed, Retries, Ad-Break Splitting & Container Repair](#6-chunk-speed-retries-ad-break-splitting--container-repair)

---

## 1. How `yt-dlp` Downloads & Combines Chunked Streams Automatically

Modern streaming sites rarely serve a single `.mp4` file. Instead, they split video and audio into hundreds or thousands of small chunks (`.ts`, `.m4s`, `.fmp4`) described by a manifest (`.m3u8`, `.mpd`, `.ism`, `.f4m`). `yt-dlp` handles the entire pipeline automatically:

1. **Manifest & Embed Detection:** Extracts the manifest URL from a specialized extractor (e.g., `Mux`, `CloudflareStream`, `BunnyCdn`, `Twitch`, `Kick`) or scans page HTML/embeds (`<mux-player>`, `<video>`, iframes) via `generic`.
2. **Quality & Stream Selection:** Picks the highest (or `-f`/`-S` selected) video and audio playlists inside the manifest.
3. **Concurrent Chunk Fetching:** Downloads chunks in parallel (`-N` / `--concurrent-fragments`), decrypts AES-128 HLS segments automatically via `pycryptodomex`, and retries/resumes failed chunks.
4. **Automatic Reassembly & Repair:** Joins chunks seamlessly, muxes separate video + audio streams via `ffmpeg` (`--merge-output-format mp4/mkv`), and runs stream fixups (`FixupM3u8`, `FixupTimestamp`, `FixupDuration`, `FixupM4a`) so the final output is one clean playable file.

---

## 2. Supported Segmented & Live Streaming Protocols

Verified in `yt_dlp/downloader/`:

| Protocol / Downloader | Format / Manifest | Capabilities |
|---|---|---|
| **HLS** (`hls.py`) | `.m3u8` (`.ts` / `.fmp4` chunks) | VOD & live streams, AES-128 key decryption (`pycryptodomex`), concurrent chunk downloads (`-N`), `--hls-use-mpegts`, `--hls-split-discontinuity`, `FixupM3u8` |
| **MPEG-DASH** (`dash.py`) | `.mpd` (`.m4s` chunks) | Static & dynamic live MPD (`--allow-dynamic-mpd`), multi-track video+audio muxing via `ffmpeg`, concurrent fragments (`-N`) |
| **Smooth Streaming** (`ism.py`) | `.ism` / `Manifest` | Microsoft Smooth Streaming chunk download & reassembly |
| **Adobe HDS** (`f4m.py`) | `.f4m` | Legacy Flash HTTP Dynamic Streaming fragment assembly |
| **RTMP / RTMPE** (`rtmp.py`) | `rtmp://`, `rtmps://`, `rtmpe://` | Stream capture (delegated to `ffmpeg` or `rtmpdump`) |
| **WebSocket Streams** (`websocket.py`) | `wss://` / `ws://` | Live/chunked WebSocket media capture (uses `websockets`) |
| **Direct HTTP(S) / Range** (`http.py`, `external.py`) | `.mp4`, `.webm`, `.mkv`, `.mp3`, `.m4a` | Resumable `.part` downloads, optional `--http-chunk-size` or external `aria2c`/`curl`/`wget` |
| **MHTML Storyboards** (`mhtml.py`) | `.mhtml` | Storyboard sprite sheet extraction |

*(Note: `yt-dlp` supports AES-128 clear-key HLS streams; it does **not** bypass commercial DRM such as Widevine, PlayReady, or FairPlay.)*

---

## 3. Direct Manifest Capture (`.m3u8`, `.mpd`, `stream.mux.com`)

When a website loads a video player that isn't directly recognized, you can pass the page URL (so `generic` finds the embed/manifest) **or** pass the raw `.m3u8` / `.mpd` / `stream.mux.com` URL directly:

```bash
# 1. Direct HLS (.m3u8) or MPEG-DASH (.mpd) manifest with 8 concurrent chunk workers
yt-dlp -N 8 --merge-output-format mp4 "https://cdn.example.com/path/master.m3u8"

# 2. Protected CDN embed requiring Referer / Origin / Cookie / Browser TLS impersonation
yt-dlp -N 8 \
  --add-headers "Referer:https://example.com/" \
  --add-headers "Origin:https://example.com" \
  --impersonate chrome \
  "https://stream.mux.com/PLAYBACK_ID.m3u8"

# 3. Inspect all bitrates/resolutions & audio tracks inside a manifest first
yt-dlp -F "https://cdn.example.com/path/manifest.mpd"
```

---

## 4. Cloud Video Hosts & Embedded Streaming Players

Dedicated extractors verified in `yt-dlp --list-extractors`:

| Host / Player | Extractors | What `yt-dlp` Handles |
|---|---|---|
| **Mux** | `Mux` | `player.mux.com/<id>`, `stream.new/v/<id>`, and embedded `<mux-player>` / `<mux-video>` HTML tags (including `playback-token` & `metadata-video-title`), pulling `stream.mux.com/<id>.m3u8` chunks + subtitles automatically |
| **Cloudflare Stream** | `CloudflareStream` | Embedded and direct Cloudflare Stream HLS/DASH manifests + subtitles |
| **Bunny Stream / CDN** | `BunnyCdn` | BunnyCDN video embeds & chunked HLS playlists |
| **Wistia** | `Wistia`, `WistiaChannel`, `WistiaPlaylist` | Embedded marketing/course videos, channels, playlists (supports `--referer` for domain locks) |
| **JWPlayer** | `JWPlatform` | Embedded JWPlayer manifests and subtitles |
| **Brightcove** | `brightcove:legacy`, `brightcove:new` | Enterprise media/news embeds and multi-rendition HLS/DASH |
| **Kaltura** | `Kaltura` | University/enterprise Kaltura embeds & multi-stream media |
| **SproutVideo** | `SproutVideo` | Private/business hosted video embeds (supports `--video-password` / `--referer`) |
| **Vimeo** | `vimeo` + 10 sub-extractors | 4K, events, channels, albums, password-protected & domain-locked embeds |
| **Loom & Streamable** | `loom`, `Streamable` | Async screen recordings (`loom`, *note: `loom:folder` currently broken*) & quick-share clips |

---

## 5. Independent Streaming, Creator Memberships, Education & Archives

Beyond YouTube, TikTok, Instagram, Facebook, and X, `yt-dlp` supports:

- **Independent & Live Video Platforms:**
  - **Twitch** (`twitch:stream`, `twitch:vod`, `twitch:clips`, `twitch:collection`, `twitch:videos*`)
  - **Kick** (`kick:live`, `kick:vod`, `kick:clip`, `kick:clips`, `kick:videos`)
  - **Rumble** (`Rumble`, `RumbleChannel`, `RumbleEmbed`)
  - **Odysee / LBRY** (`lbry`, `lbry:channel`, `lbry:playlist`)
  - **PeerTube** (`PeerTube`, `PeerTube:Playlist` — federated instances)
  - **Dailymotion** (`dailymotion`, `dailymotion:playlist`, `dailymotion:user`, `dailymotion:search`)
- **Creator Subscription & Indie Streaming Services:**
  - **Nebula** (`nebula:video`, `nebula:channel`, `nebula:season`, `nebula:media`, `nebula:subscriptions`)
  - **Dropout** (`Dropout`, `DropoutSeason`)
  - **Patreon** (`patreon`, `patreon:campaign` — including comments & patron posts with cookies)
  - **Substack** (`Substack` — embedded video/podcast posts)
- **Education, Conferences & Public Archives:**
  - **Udemy** (`udemy`, `udemy:course`), **LinkedIn Learning** (`linkedin:learning`, `linkedin:learning:course`), **Teachable** (`TeachableCourse`), **Khan Academy** (`khanacademy`, `khanacademy:unit`)
  - **MIT OpenCourseWare & TechTV** (`ocw.mit.edu`, `techtv.mit.edu`)
  - **CCC Media** (`media.ccc.de`, `media.ccc.de:lists`), **SlidesLive** (`SlidesLive`), **TED** (`TedTalk`, `TedPlaylist`, `TedSeries`, `TedEmbed`)
  - **Internet Archive** (`archive.org`), **United Nations Web TV** (`UnitedNationsWebTv`)
  - **Podcast RSS/Atom feeds, Apple Podcasts, Bandcamp, SoundCloud, & 430+ Adobe Pass TV MSOs**

---

## 6. Chunk Speed, Retries, Ad-Break Splitting & Container Repair

```bash
# Fast parallel chunk download with exponential retry backoff
yt-dlp -N 12 --fragment-retries 15 --retry-sleep "fragment:exp=1:20" "M3U8_OR_MPD_URL"

# Live/unstable HLS: write MPEG-TS so partial file remains playable if interrupted
yt-dlp --hls-use-mpegts "LIVE_M3U8_URL"

# Split HLS stream into separate formats at ad-break discontinuities (#EXT-X-DISCONTINUITY)
yt-dlp --hls-split-discontinuity "URL"

# Delegate chunked/live HLS to ffmpeg downloader when native downloader struggles
yt-dlp --downloader ffmpeg --downloader-args "ffmpeg_i:-reconnect 1 -reconnect_streamed 1" "URL"

# Keep raw chunk files on disk for debugging instead of deleting after merge
yt-dlp --keep-fragments "URL"

# Abort instead of skipping if any chunk returns 404/error
yt-dlp --abort-on-unavailable-fragments "URL"
```
