# 02 · Supported Platforms, Extractors & Built-in Search (`1,756` Extractors)

## Table of Contents
1. [How Extraction Works (Site Extractors vs. Generic vs. Plugins)](#1-how-extraction-works-site-extractors-vs-generic-vs-plugins)
2. [Major Platform Capabilities Matrix](#2-major-platform-capabilities-matrix)
3. [Built-in Search Prefixes (No URL Required)](#3-built-in-search-prefixes-no-url-required)
4. [Generic & HTML5 Extraction (Unlisted Websites)](#4-generic--html5-extraction-unlisted-websites)
5. [Inspecting Extractors & Handling `CURRENTLY BROKEN` Sites](#5-inspecting-extractors--handling-currently-broken-sites)
6. [Extractor Arguments (`--extractor-args`)](#6-extractor-arguments---extractor-args)

---

## 1. How Extraction Works (Site Extractors vs. Generic vs. Plugins)

Verified on `yt-dlp 2026.12.12`:
- **Total registered extractors:** `1,756`
- **Working extractors:** `1,622`
- **Marked `CURRENTLY BROKEN`:** `134` (upstream site changes awaiting patches)

When given a URL, `yt-dlp` matches extractors in order until a specialized extractor handles it. If none matches, it falls back to the `generic` / `html5` extractors to inspect `<video>`, `<audio>`, `.m3u8`, `.mpd`, JSON-LD, OpenGraph, and embedded players (e.g., embedded YouTube/Vimeo/SoundCloud iframes inside blog posts).

> **Adult / Pornographic Site Prohibition (All Languages):** All pornographic, sexually explicit, adult tube, cam, and hentai extractors and domains (in any language) are **strictly prohibited** by this skill, blocked by `scripts/safe_ytdlp.py`, excluded via `--use-extractors` + `--age-limit 17`, and rejected at extractor dispatch by the `block_adult` plugin.

---

## 2. Major Platform Capabilities Matrix

| Platform | Verified Extractors (Sample from `yt-dlp --list-extractors`) | What You Can Pull | Notes / Caveats |
|---|---|---|---|
| **YouTube** | `youtube`, `youtube:tab`, `youtube:playlist`, `youtube:clip`, `youtube:search`, `youtube:search_url`, `youtube:user`, `youtube:favorites`, `youtube:history`, `youtube:watchlater`, `youtube:subscriptions`, `youtube:recommended`, `youtube:notif`, `youtube:music:search_url`, `youtube:shorts:pivot:audio`, `YoutubeLivestreamEmbed`, `YoutubeYtBe` | 4K/8K AV1/VP9/H.264 video, Opus/AAC audio, Shorts, Shorts sound pivots, Clips, Playlists, Channel tabs (`/videos`, `/shorts`, `/streams`, `/playlists`, `/membership`, `/podcasts`, `/releases`, `/@handle/search?query=...`), Personal feeds (`history`/`watchlater`/`subscriptions`/`recommended`/`notif`), Livestreams + DVR, Subtitles + Auto-captions, Live Chat, Chapters, Heatmaps, Comments, Thumbnails, Storyboards | Requires JS runtime (`deno` recommended) + `yt-dlp-ejs`; `sp=` search URLs (`sp=CAI` for date sort); `youtubetab:approximate_date`; `youtube:lang=CODE` translated metadata; `youtube:player_skip`; age-gated/members/bot-walled requests use `--cookies-from-browser` or PO Token plugins |
| **Instagram** | `Instagram`, `instagram:story`, `instagram:tag`, `InstagramIOS`, *(`instagram:user` currently broken)* | Posts, Reels, Multi-slide carousels, Stories (`instagram:story`), Hashtag feeds (`instagram:tag`), **Comments** (`--write-comments`), engagement counts | Stories and many posts require logged-in browser cookies (`--cookies-from-browser`); tune via `--extractor-args "instagram:app_id=web\|ios"` |
| **TikTok & Douyin** | `TikTok`, `Douyin`, `TikTokVM`, `tiktok:user`, `tiktok:collection`, `tiktok:live`, *(`tiktok:effect`, `tiktok:sound`, `tiktok:tag` currently broken)* | Watermark-free/original videos, User profiles (`tiktok:user`), Collections, Livestreams (`tiktok:live`), Douyin videos, **Subtitles/captions** (`--write-subs`), engagement metrics (`view_count`, `like_count`, `repost_count`, `comment_count`) | Does not implement `_get_comments` (no comment text scraping); tune via `--extractor-args "tiktok:app_info=...;device_id=..."`; some endpoints need cookies or `--impersonate` |
| **X / Twitter** | `twitter`, `twitter:amplify`, `twitter:broadcast`, `twitter:card`, `twitter:event`, `twitter:shortener`, `twitter:spaces` | Tweets with video/GIFs, multi-video tweets, Twitter Spaces audio (`twitter:spaces`), Broadcasts, Subtitles | Use `--extractor-args "twitter:api=syndication"` or cookies if rate-limited / NSFW-gated |
| **Facebook** | `facebook`, `facebook:reel`, `facebook:ads`, `FacebookPluginsVideo`, `FacebookRedirectURL` | Public/private videos, Reels, Watch, **Ad Library videos** (`facebook:ads` for ad creative research), Subtitles | Private/group videos require `--cookies-from-browser` |
| **Reddit** | `Reddit` | `v.redd.it` DASH/HLS video+audio merged automatically, Subtitles, external embedded media | Pairs video & audio streams automatically via `ffmpeg` |
| **Twitch** | `twitch:stream`, `twitch:vod`, `twitch:clips`, `twitch:collection`, `twitch:videos`, `twitch:videos:clips`, `twitch:videos:collections` | Live streams (including `--live-from-start` experimental), VODs, Clips, Collections | Sub-only VODs require auth token / cookies via extractor args |
| **Vimeo** | `vimeo`, `vimeo:album`, `vimeo:channel`, `vimeo:event`, `vimeo:group`, `vimeo:likes`, `vimeo:ondemand`, `vimeo:pro`, `vimeo:review`, `vimeo:user`, `vimeo:watchlater` | Standard, 4K, password-protected (`--video-password`), unlisted/embed-only (pass `--referer`), events | Unlisted domain-restricted embeds need `--add-headers Referer:https://...` |
| **Audio & Podcasts** | `soundcloud*`, `Bandcamp*`, `apple:podcasts`, `apple:music:connect`, `mixcloud`, `audiomack`, `npr`, `bbc:sounds`, `spotify` (podcast shows/episodes metadata/preview—*note: DRM Spotify music is NOT supported*) | Lossless FLAC/WAV on Bandcamp, SoundCloud tracks/sets/likes/reposts/**related**/**trackstation**/**timed comments** (`--write-comments`), podcast RSS/Apple Podcasts episodes | Tune SoundCloud comments via `--extractor-args "soundcloud:comments_sort_by=..."`; `yt-dlp` does **not** bypass commercial DRM (Widevine/FairPlay) |
| **Chinese Social & Short Video** | `Douyin`, `XiaoHongShu` (RedNote), `Weibo`, `WeiboUser`, `WeiboVideo`, `Ixigua`, `toutiao`, `Meipai`, `Zhihu`, `BaiduVideo` | Douyin clips, Xiaohongshu/RedNote videos, Weibo posts & user feeds, Ixigua/Toutiao videos, Zhihu video answers | Often require `--cookies-from-browser`, `--impersonate`, or mainland China proxy (`--proxy`); Kuaishou is not natively included |
| **Chinese Long-Form, Live & Audio** | `BiliBili*` (28 classes incl. `BiliIntl`, `BiliLive`), `youku`, `youku:show`, `iqiyi`, `vqq:video`, `vqq:series`, `MangoTV`, `Sohu`, `SohuV`, `CCTV`, `AcFunVideo`, `AcFunBangumi`, `DouyuTV`, `DouyuShow`, `huya:live`, `huya:video`, `qqmusic*` (6 classes), `netease:*` (7 classes), `ximalaya*` *(note: `kuwo:*` currently broken)* | High-bitrate Bilibili/Bangumi/Cheese/Danmaku + **Comments** (`--write-comments`), Youku, iQIYI, Tencent Video (`vqq`), MangoTV, CCTV, AcFun, Douyu/Huya live & VODs, QQ Music, NetEase Cloud Music, Ximalaya podcasts/audiobooks | Geo-blocked/VIP content requires China `--proxy` / `--xff CN` and `--cookies-from-browser`; `--extractor-args "bilibili:prefer_multi_flv"` |
| **Japanese & Other Asian** | `niconico*` (12 classes incl. `NiconicoChannelPlus*`), `TVer`, `tver:olympic`, `AbemaTV`, `AbemaTVTitle`, `rutube`, `vk` | Niconico videos/series/live/comments, TVer (`--live-from-start` supported), AbemaTV, Rutube, VK | Niconico & TVer often require Japan `--proxy` / `--cookies` |
| **Professional & Social** | `LinkedIn`, `linkedin:events`, `linkedin:learning`, `linkedin:learning:course`, `Pinterest`, `PinterestCollection`, `dailymotion*` | LinkedIn Learning courses (with auth cookies), LinkedIn videos/events, Pinterest video pins & boards | Use `--cookies-from-browser` for LinkedIn Learning |
| **Cloud Video Hosts & Players** | `Mux`, `CloudflareStream`, `BunnyCdn`, `Wistia*`, `JWPlatform`, `Kaltura`, `brightcove*`, `SproutVideo`, `Streamable`, `loom` | Chunked HLS/DASH streams (`stream.mux.com`, `<mux-player>`, cloud embeds), captions, domain-restricted embeds (with `--referer`) | Automatically downloads & combines `.m3u8`/`.mpd` chunks via native fragment downloader + `ffmpeg` |
| **Independent Live & Creator** | `kick*`, `Rumble*`, `lbry*` (Odysee), `PeerTube*`, `nebula*`, `Dropout*`, `patreon*`, `Substack` | Live streams, VODs, clips, creator subscriptions, federated PeerTube, comments (Patreon) | Paid/subscriber platforms use `--cookies-from-browser` or `-u`/`-p` |
| **Education, Talks & Archives** | `udemy*`, `TeachableCourse`, `linkedin:learning*`, `khanacademy*`, `ocw.mit.edu`, `media.ccc.de`, `SlidesLive`, `Ted*`, `archive.org`, `UnitedNationsWebTv` | Full courses, lectures, conference talks, subtitles, slide/video streams | Course platforms require `--cookies-from-browser` / credentials |
| **Broadcast / TV / News** | `bbc`, `cnn`, `nbc`, `cbs`, `pbs`, `arte`, `zdf`, `ard`, `france.tv`, `svt`, `rai`, `cbc`, `twitch`, plus **430+ Adobe Pass MSO** cable providers | Catch-up TV episodes, news clips, subtitles | Cable-authenticated streams use `--ap-mso` + `--ap-username` / `--ap-password` |

---

## 3. Built-in Search Prefixes (No URL Required)

You can pass a search query directly instead of a URL:

| Prefix | Platform | Example |
|---|---|---|
| `ytsearch:` / `ytsearchN:` / `ytsearchall:` | YouTube videos | `yt-dlp "ytsearch5:ffmpeg tutorial"` |
| `gvsearch:` / `gvsearchN:` | Google Videos | `yt-dlp "gvsearch3:python asyncio"` |
| `scsearch:` / `scsearchN:` | SoundCloud tracks | `yt-dlp "scsearch10:lofi chill beats"` |
| `bilisearch:` / `bilisearchN:` | Bilibili | `yt-dlp "bilisearch5:blender"` |
| `nicosearch:` / `nicosearchdate:` | Niconico | `yt-dlp "nicosearch5:vocaloid"` |
| `yvsearch:` | Yahoo Video | `yt-dlp "yvsearch3:documentary"` |
| `rkfnsearch:` | Rokfin | `yt-dlp "rkfnsearch5:topic"` |
| `prxstories:` / `prxseries:` | PRX podcasts | `yt-dlp "prxstories:science"` |

Use `--default-search ytsearch` to treat plain text arguments as YouTube searches, or `--default-search auto` to auto-guess broken URLs vs. search terms.

---

## 4. Generic & HTML5 Extraction (Unlisted Websites)

When a site has no dedicated extractor:
1. `generic` scans the webpage HTML for:
   - Embedded players (YouTube, Vimeo, Dailymotion, Brightcove, JWPlayer, Kaltura, Wistia, etc.)
   - Direct `.mp4`, `.webm`, `.mp3`, `.m4a`, `.m3u8` (HLS), `.mpd` (DASH) URLs
   - OpenGraph (`og:video`, `og:audio`) and Twitter Card media tags
   - RSS / Atom podcast feeds and XSPF playlists
2. **Tips for stubborn generic pages:**
   - Pass `--referer "https://parent-site.com/"` or `--add-headers "Origin:https://..."`
   - Pass `--impersonate chrome` (requires `curl_cffi`) for Cloudflare / TLS-fingerprinted pages
   - Pass `--cookies-from-browser chrome` if the video sits behind a login wall
   - Exclude generic fallback when debugging extractor matching: `--use-extractors "default,-generic"`

---

## 5. Inspecting Extractors & Handling `CURRENTLY BROKEN` Sites

```bash
# List all 1,756 extractors
yt-dlp --list-extractors

# Search for a specific platform
yt-dlp --list-extractors | grep -i instagram

# List descriptions of extractors
yt-dlp --extractor-descriptions | grep -i tiktok

# List all 430+ supported US/global cable TV MSOs for Adobe Pass
yt-dlp --ap-list-mso

# Force or exclude specific extractors (supports regex, "all", "default", "end")
yt-dlp --use-extractors "youtube,end" "URL"
yt-dlp --use-extractors "default,-generic" "URL"
```

If an extractor shows `(CURRENTLY BROKEN)`:
1. Update `yt-dlp` to the latest `stable` or `nightly` build (`--update-to nightly` or `pip install -U --pre "yt-dlp[default,curl-cffi]"`).
2. Check if an individual item URL works even when a user/tag/feed extractor is marked broken (e.g., `Instagram` single post/reel URLs work even when `instagram:user` is broken).

---

## 6. Extractor Arguments (`--extractor-args`)

Fine-tune specific extractors using `--extractor-args "IE_KEY:ARG1=VAL1,VAL2;ARG2=VAL"`:

```bash
# YouTube: choose player client(s), supply PO token, or skip webpage
yt-dlp --extractor-args "youtube:player_client=tv,web_safari;formats=incomplete" "URL"
yt-dlp --extractor-args "youtube:po_token=web.gvs+TOKEN_HERE" "URL"

# YouTube: control comment sort & count (when used with --write-comments)
yt-dlp --write-comments --extractor-args "youtube:comment_sort=top;max_comments=100,20,10,5" "URL"

# YouTube: approximate upload dates in --flat-playlist tab scans + translated metadata language
yt-dlp --flat-playlist --extractor-args "youtubetab:approximate_date;youtube:lang=es" "https://www.youtube.com/@handle/videos"

# Instagram / TikTok / SoundCloud / X / Bilibili tuning
yt-dlp --extractor-args "instagram:app_id=web" --write-comments "INSTAGRAM_POST_URL"
yt-dlp --extractor-args "tiktok:app_info=..." "TIKTOK_URL"
yt-dlp --extractor-args "soundcloud:comments_sort_by=newest" --write-comments "SOUNDCLOUD_URL"
yt-dlp --extractor-args "twitter:api=syndication" "TWEET_URL"
yt-dlp --extractor-args "bilibili:prefer_multi_flv" "BILIBILI_URL"

# Generic: pass impersonation or referer behaviors / disable certain embeds
yt-dlp --extractor-args "generic:impersonate=true" "URL"
```
