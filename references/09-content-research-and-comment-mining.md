# 09 · Content Research, Audience Intelligence & Comment Mining

## Table of Contents
1. [Zero-Download Research Principles](#1-zero-download-research-principles)
2. [Reading & Mining Comments Across Platforms (`--write-comments`)](#2-reading--mining-comments-across-platforms---write-comments)
3. [YouTube Content Research Capabilities](#3-youtube-content-research-capabilities)
4. [Social Network Research Capabilities (Instagram, TikTok, X, Facebook, SoundCloud, Bilibili, LinkedIn, Twitch, Pinterest)](#4-social-network-research-capabilities)
5. [Viewer Retention (`heatmap`), Transcripts & Engagement Datasets](#5-viewer-retention-heatmap-transcripts--engagement-datasets)
6. [Python Research Pipeline (`YoutubeDL.extract_info`)](#6-python-research-pipeline-youtubedlextract_info)

---

## 1. Zero-Download Research Principles

`yt-dlp` extracts full page metadata, engagement counts, captions, chapters, heatmaps, and comments **without downloading video or audio streams**:

- `--skip-download`: Writes requested sidecar files (`.info.json`, `.description`, `.srt`/`.vtt`, thumbnails) while skipping media.
- `-s` / `--simulate`: Skips writing files too; pair with `-j`, `-J`, or `-O` / `--print` to stream data to stdout or `--print-to-file` to append to CSV/JSONL.
- `--flat-playlist`: Enumerates channels, playlists, and search results in seconds without fetching each individual video page.
- `--ignore-no-formats-error`: Still extracts metadata even if streams are unavailable/geo-blocked.

---

## 2. Reading & Mining Comments Across Platforms (`--write-comments`)

Verified directly from `yt_dlp/extractor/` (`_get_comments` implementations in `yt-dlp 2026.12.12`):

| Platform | Comments Supported? | Comment Controls / Notes |
|---|---|---|
| **YouTube** (`youtube`) | **Yes** | Full threaded comments (`id`, `text`, `author`, `author_id`, `like_count`, `timestamp`, `parent`, `is_favorited`, `author_is_uploader`). Controlled via `comment_sort` and 5-part `max_comments`. |
| **Instagram** (`Instagram`) | **Yes** | Extracts post/Reel comments into `comments` when `--write-comments` is passed (logged-in cookies often required). |
| **SoundCloud** (`soundcloud`) | **Yes** | Extracts timestamped track comments. Supports `--extractor-args "soundcloud:comments_sort_by=..."`. |
| **Bilibili** (`BiliBili*`) | **Yes** | Extracts video & episode comments plus comment replies. |
| **Patreon** (`patreon`) | **Yes** | Extracts post comments (authenticated cookies for patron-only posts). |
| **Rokfin / Niconico Channel+ / GameJolt / Mixch / BannedVideo / PiaLive** | **Yes** | Native `_get_comments` support in their extractors. |
| **TikTok / X (Twitter) / Reddit / Facebook / Twitch / LinkedIn / Pinterest** | **No** *(comment text)* | `yt-dlp` does **not** implement `_get_comments` on these extractors (though TikTok/others still expose `comment_count` as an engagement metric). |

### YouTube Comment Extraction Recipes
```bash
# 1. Save full .info.json including top 200 parent comments + max 5 replies each (no video download)
yt-dlp --skip-download --write-comments --write-info-json \
  --extractor-args "youtube:comment_sort=top;max_comments=all,200,all,5,2" "URL"

# 2. Export ONLY the comments JSON array directly to a file (no .info.json clutter)
yt-dlp --skip-download --write-comments \
  --extractor-args "youtube:comment_sort=top;max_comments=100,100,0,0,1" \
  --print-to-file "%(comments)#j" "%(id)s.comments.json" "URL"

# 3. Fetch newest comments (useful for monitoring recent audience questions/feedback)
yt-dlp --skip-download --write-comments \
  --extractor-args "youtube:comment_sort=new;max_comments=100,100,0,0,1" \
  -j "URL"
```

**`max_comments` tuple syntax:** `max-comments,max-parents,max-replies,max-replies-per-thread,max-depth` (use `all` for unlimited; `max-depth=1` discards replies).

---

## 3. YouTube Content Research Capabilities

- **Channel Tab Auditing (`youtube:tab`):** Target `/videos`, `/shorts`, `/streams`, `/playlists`, `/podcasts`, `/releases`, `/featured`, `/live`, `/membership` (members-only with cookies), or channel-scoped search (`https://www.youtube.com/@handle/search?query=TOPIC`).
- **Approximate Dates in Flat Mode:** Passing `--extractor-args "youtubetab:approximate_date"` populates approximate upload timestamps during fast `--flat-playlist` channel scans without opening each video.
- **Date-Sorted & Filtered Search (`youtube:search_url`):** Pass YouTube search URLs with the `sp=` parameter (e.g. `sp=CAI` sorts by upload date, replacing the deprecated `ytsearchdate` prefix):
  ```bash
  yt-dlp --flat-playlist -I "1:50" \
    --print "%(id)s | %(view_count)s | %(duration)s | %(title)s" \
    "https://www.youtube.com/results?search_query=ai+agents&sp=CAI"
  ```
- **Shorts Audio / Sound Trend Research:** Pass a Shorts sound pivot URL (`youtube:shorts:pivot:audio`) to discover Shorts using a trending audio track.
- **Translated Metadata Inspection:** `--extractor-args "youtube:lang=es"` pulls translated title/description metadata for a given language code.
- **Faster Metadata-Only Extraction:** `--extractor-args "youtube:player_skip=js,configs"` skips JS/config fetches when only fast metadata is needed (note: format URLs may be incomplete).
- **Personal Account Research Feeds (with `--cookies-from-browser`):** Extract your `youtube:history`, `youtube:watchlater`, `youtube:favorites`, `youtube:subscriptions`, `youtube:recommended`, or `youtube:notif` feeds.
- **Dislikes & Non-Clickbait Titles (Community Plugins):** Pair with `yt-dlp-returnyoutubedislike` (adds dislike counts) and `yt-dlp-dearrow` (adds crowd-sourced DeArrow titles).

---

## 4. Social Network Research Capabilities

- **Instagram:**
  - Pull posts, Reels, multi-slide carousels, Stories (`instagram:story`), and Hashtag feeds (`instagram:tag`) alongside **comments** (`--write-comments`), captions/descriptions, `like_count`, `comment_count`, `uploader`, and `timestamp`.
  - Tune API client header via `--extractor-args "instagram:app_id=web"` (or `ios` / numeric ID).
  - *(Note: `instagram:user` is periodically marked `CURRENTLY BROKEN` upstream; individual post/Reel/tag/story URLs still work.)*
- **TikTok & Douyin:**
  - Extract videos, full user profiles (`tiktok:user`), curated collections (`tiktok:collection`), livestreams (`tiktok:live`), and **Douyin** videos.
  - Extract **native captions/subtitles** (`--write-subs --skip-download`), audio/music metadata (`track`, `artist`), and engagement metrics (`view_count`, `like_count`, `repost_count`, `comment_count`, `timestamp`).
  - Tune client params via `--extractor-args "tiktok:app_info=...;device_id=..."`.
- **X / Twitter:**
  - Extract tweet videos/GIFs, multi-video posts, **Spaces audio** (`twitter:spaces`), Broadcasts, Events, Cards, and captions.
  - Switch API backend via `--extractor-args "twitter:api=syndication"` when GraphQL rate-limits occur.
- **Facebook:**
  - Extract Reels (`facebook:reel`), Watch videos, **Facebook Ad Library** (`facebook:ads` — competitor creative & ad-copy research), captions, and embedded videos.
- **SoundCloud & Bandcamp:**
  - SoundCloud: tracks, sets, user profiles/likes/reposts, **related tracks** (`soundcloud:related`), **track stations** (`soundcloud:trackstation`), search (`scsearchN:`), and **timed comments** (`--write-comments`).
  - Bandcamp: artist catalogs, albums, `Bandcamp:weekly`, lossless audio, tags, and release dates.
- **Chinese & East Asian Platforms (Douyin, Xiaohongshu / RedNote, Weibo, Bilibili, Zhihu, Douyu, Huya, NetEase, QQ Music, Ximalaya):**
  - **Douyin, Xiaohongshu (`XiaoHongShu`), Weibo (`WeiboUser`, `WeiboVideo`), Ixigua, Toutiao, Zhihu:** Extract posts, user feeds (Weibo), engagement/metadata, and video streams (use `--cookies-from-browser`, `--impersonate`, or CN proxy when region/login gated).
  - **Bilibili & Niconico:** Full space videos/audio, collections, series, favorites, dynamics, Danmaku/subtitles, **comments + replies** (`--write-comments`), `bilisearchN:`, `nicosearchN:` / `nicosearchdate:`.
  - **Youku, iQIYI, Tencent Video (`vqq`), MangoTV, Douyu, Huya, AcFun, QQ Music, NetEase Cloud Music, Ximalaya:** Video/live/music/podcast metadata & streams (`--xff CN` or proxy for geo-blocked titles).
- **Twitch, Reddit, LinkedIn, Pinterest:**
  - Twitch: channel `/videos`, `/clips`, `/collections` tabs, VODs, Clips, live status.
  - Reddit: `v.redd.it` video + captions (`subtitles`).
  - LinkedIn: posts, events (`linkedin:events`), Learning courses (`linkedin:learning:course` + transcripts with cookies).
  - Pinterest: video pins and boards/collections (`PinterestCollection`).

---

## 5. Viewer Retention (`heatmap`), Transcripts & Engagement Datasets

```bash
# 1. Export YouTube "Most Replayed" retention heatmap to JSON (no video download)
yt-dlp --skip-download --print-to-file "%(heatmap)#j" "%(id)s.heatmap.json" "URL"

# 2. Export a clean CSV competitor benchmark across a channel's latest 50 videos
yt-dlp --flat-playlist -I "1:50" \
  --extractor-args "youtubetab:approximate_date" \
  --print-to-file "%(id)s,%(upload_date,timestamp>%Y-%m-%d|NA)s,%(duration|0)s,%(view_count|0)s,%(title)q" \
  "channel_audit.csv" "https://www.youtube.com/@handle/videos"

# 3. Export full JSONL research dataset (metadata + chapters + heatmap + auto-transcripts)
yt-dlp --skip-download --write-auto-subs --sub-langs "en.*" --convert-subs srt \
  -I "1:20" -j "https://www.youtube.com/@handle/videos" > research.jsonl
```

---

## 6. Python Research Pipeline (`YoutubeDL.extract_info`)

```python
from yt_dlp import YoutubeDL

def research_video(url: str, max_top_comments: int = 100) -> dict:
    opts = {
        "quiet": True,
        "no_warnings": True,
        "skip_download": True,
        "getcomments": True,
        "extractor_args": {
            "youtube": {
                "comment_sort": ["top"],
                "max_comments": [f"{max_top_comments},{max_top_comments},0,0,1"],
            }
        },
    }
    with YoutubeDL(opts) as ydl:
        info = ydl.sanitize_info(ydl.extract_info(url, download=False))

    # Top 5 most-replayed segments if YouTube heatmap is present
    heatmap = sorted(info.get("heatmap") or [], key=lambda h: h.get("value", 0), reverse=True)[:5]

    return {
        "id": info.get("id"),
        "title": info.get("title"),
        "channel": info.get("channel"),
        "subscribers": info.get("channel_follower_count"),
        "views": info.get("view_count"),
        "likes": info.get("like_count"),
        "comment_count": info.get("comment_count"),
        "duration": info.get("duration"),
        "tags": info.get("tags"),
        "chapters": info.get("chapters"),
        "top_heatmap_peaks": heatmap,
        "comments_sample": [
            {"author": c.get("author"), "likes": c.get("like_count"), "text": c.get("text")}
            for c in (info.get("comments") or [])[:20]
        ],
    }
```
