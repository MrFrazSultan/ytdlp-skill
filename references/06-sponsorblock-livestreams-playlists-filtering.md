# 06 · SponsorBlock, Livestreams, Playlists, Filtering & Download Archives

## Table of Contents
1. [SponsorBlock Integration (YouTube)](#1-sponsorblock-integration-youtube)
2. [Livestreams, DVR & Scheduled Streams](#2-livestreams-dvr--scheduled-streams)
3. [Playlists, Channels & Batch Files](#3-playlists-channels--batch-files)
4. [Content Filtering (`--match-filters`, Dates, Sizes, Age)](#4-content-filtering---match-filters-dates-sizes-age)
5. [Incremental Sync & Deduplication (`--download-archive`)](#5-incremental-sync--deduplication---download-archive)

---

## 1. SponsorBlock Integration (YouTube)

`yt-dlp` integrates directly with the SponsorBlock API (`https://sponsor.ajay.app` by default, overrideable with `--sponsorblock-api`).

### Available Categories
`sponsor`, `intro`, `outro`, `selfpromo`, `preview`, `filler`, `interaction`, `music_offtopic`, `hook`, `poi_highlight`, `chapter`, `all`, `default`

- For `--sponsorblock-mark`: `default` = `all`.
- For `--sponsorblock-remove`: `default` = `all,-filler` (`poi_highlight` and `chapter` cannot be removed).
- Exclude categories with `-`, e.g., `all,-preview,-filler`.

```bash
# Mark all SponsorBlock segments as chapters (keeps full video, lets players skip)
yt-dlp --sponsorblock-mark all "URL"

# Remove sponsor reads, self-promos, and interaction reminders from video/audio
yt-dlp --sponsorblock-remove sponsor,selfpromo,interaction "URL"

# Customize chapter titles created by SponsorBlock
yt-dlp --sponsorblock-mark all --sponsorblock-chapter-title "[SB] %(category_names)l" "URL"

# Disable SponsorBlock when configured globally
yt-dlp --no-sponsorblock "URL"
```

*(Note: `--sponsorblock-remove` takes precedence over `--sponsorblock-mark` if a category is in both.)*

---

## 2. Livestreams, DVR & Scheduled Streams

```bash
# Capture livestream from the very beginning (YouTube, Twitch, TVer, mellow-fan, WhoWatch)
yt-dlp --live-from-start "LIVE_URL"

# Wait for an upcoming premiere/scheduled stream (check every 30-60 seconds)
yt-dlp --wait-for-video 30-60 "SCHEDULED_URL"

# Use MPEG-TS container for HLS streams (resilient if interrupted; default on live streams)
yt-dlp --hls-use-mpegts "URL"

# Split HLS playlists at ad-break discontinuities into separate formats
yt-dlp --hls-split-discontinuity "URL"

# Ignore dynamic DASH manifests if problematic
yt-dlp --ignore-dynamic-mpd "URL"
```

---

## 3. Playlists, Channels & Batch Files

- **Item slicing (`-I` / `--playlist-items`):** Uses `[START]:[STOP][:STEP]` (1-indexed, negative indices count from the end, negative step reverses order).
  ```bash
  # Items 1 to 3, item 7, and every 2nd item from 5th-to-last to end
  yt-dlp -I "1:3,7,-5::2" "PLAYLIST_URL"

  # Download newest 5 videos of a channel
  yt-dlp -I "1:5" "https://www.youtube.com/@handle/videos"

  # Download playlist in reverse order (oldest first)
  yt-dlp -I "::-1" "PLAYLIST_URL"
  ```
- **Playlist modes & performance:**
  - `--no-playlist`: Download only the single video if a URL has both `?v=...` and `&list=...`.
  - `--yes-playlist`: Download the whole playlist.
  - `--flat-playlist`: Fast enumeration of playlist entries without fetching each video page.
  - `--lazy-playlist`: Start downloading entries as pages arrive (disables `n_entries`, `--playlist-random`, `--playlist-reverse`).
  - `--playlist-random`: Randomize download order.
  - `--skip-playlist-after-errors N`: Abort remaining playlist after `N` failures.
- **Batch files (`-a` / `--batch-file`):**
  - One URL per line; lines starting with `#`, `;`, or `]` are comments. Pass `-a -` to read URLs from `stdin`.

---

## 4. Content Filtering (`--match-filters`, Dates, Sizes, Age)

Combine metadata predicates with `&` (AND), repeat `--match-filters` for OR, or use `--break-match-filters` to stop immediately when an item fails (ideal for date-sorted channel feeds):

```bash
# Skip livestreams and require >1,000 views and duration under 30 minutes
yt-dlp --match-filters "!is_live & view_count>?1000 & duration<=1800" "CHANNEL_URL"

# Interactive prompt per video ("--match-filters -")
yt-dlp --match-filters - "PLAYLIST_URL"

# Date filtering (YYYYMMDD or relative [now|today|yesterday][-N[day|week|month|year]])
yt-dlp --dateafter today-2weeks --datebefore today "CHANNEL_URL"

# Break early on reverse-chronological channels once hitting older videos
yt-dlp --break-match-filters "upload_date>=20260101" "CHANNEL_URL"

# Filesize & age limits
yt-dlp --min-filesize 5M --max-filesize 500M --age-limit 18 "URL"
```

---

## 5. Incremental Sync & Deduplication (`--download-archive`)

Maintain a persistent archive file recording downloaded `<extractor> <id>` pairs:

```bash
# Mirror a channel incrementally without re-downloading previously fetched videos
yt-dlp --download-archive archive.txt "CHANNEL_URL"

# Stop scanning as soon as the first already-archived video is hit (very fast cron sync)
yt-dlp --download-archive archive.txt --break-on-existing "CHANNEL_URL"

# Reset --max-downloads / --break-on-existing / --break-match-filters per input URL
yt-dlp --download-archive archive.txt --break-on-existing --break-per-input -a channels.txt

# Populate archive without downloading (useful when migrating existing folders)
yt-dlp --simulate --force-write-archive --download-archive archive.txt "PLAYLIST_URL"
```
