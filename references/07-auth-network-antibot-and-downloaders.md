# 07 · Authentication, Network Controls, Anti-Bot Bypass & External Downloaders

## Table of Contents
1. [Browser Cookies & Cookie Files](#1-browser-cookies--cookie-files)
2. [Account Credentials, `.netrc`, Passwords & Cable TV (Adobe Pass)](#2-account-credentials-netrc-passwords--cable-tv-adobe-pass)
3. [TLS Fingerprint Impersonation (`--impersonate` + `curl_cffi`)](#3-tls-fingerprint-impersonation---impersonate--curl_cffi)
4. [Proxies, Geo-Bypass & Custom Headers](#4-proxies-geo-bypass--custom-headers)
5. [Speed, Concurrency, Retries, Rate Limits & Sleep Jitter](#5-speed-concurrency-retries-rate-limits--sleep-jitter)
6. [External Downloaders (`aria2c`, `curl`, `ffmpeg`, `wget`, `axel`, `httpie`)](#6-external-downloaders-aria2c-curl-ffmpeg-wget-axel-httpie)
7. [Stream Repair (`--fixup`) & Debug Diagnostics](#7-stream-repair---fixup--debug-diagnostics)

---

## 1. Browser Cookies & Cookie Files

Access private, age-gated, members-only, Instagram Stories, LinkedIn Learning, or authenticated streams:

- **Direct browser import (`--cookies-from-browser`):**
  `BROWSER[+KEYRING][:PROFILE][::CONTAINER]`
  - **Supported browsers:** `brave`, `chrome`, `chromium`, `edge`, `firefox`, `opera`, `safari`, `vivaldi`, `whale`.
  - **Linux keyrings:** `basictext`, `gnomekeyring`, `kwallet`, `kwallet5`, `kwallet6` (requires `secretstorage` for encrypted keyrings).
  - **Windows note:** Chromium browsers lock their SQLite cookie DB while running—either close the browser, export cookies to Netscape `cookies.txt`, or use `yt-dlp-ChromeCookieUnlock` / Firefox.
  - **macOS note:** Terminal/agent app needs Full Disk Access (or Keychain prompt approval) to read Safari/Chrome cookies.
- **Netscape cookie jar (`--cookies cookies.txt`):** Reads from and writes updated session cookies to `cookies.txt`.

```bash
# Use default Chrome profile cookies
yt-dlp --cookies-from-browser chrome "URL"

# Use specific Firefox profile and container
yt-dlp --cookies-from-browser "firefox:default-release::Personal" "URL"

# Use exported Netscape cookie file
yt-dlp --cookies /path/to/cookies.txt "URL"
```

---

## 2. Account Credentials, `.netrc`, Passwords & Cable TV (Adobe Pass)

- **Username / Password / 2FA:** `-u USER -p PASS -2 CODE` (prompts interactively if `-p` omitted).
- **`.netrc` & dynamic credential commands:** `-n` / `--netrc`, `--netrc-location PATH`, `--netrc-cmd "op item get ..."` (execute a CLI command/password manager to supply credentials dynamically).
- **Video-specific passwords:** `--video-password SECRET` (e.g., password-protected Vimeo videos).
- **Adobe Pass MSO (US/global cable TV authentication):**
  ```bash
  yt-dlp --ap-list-mso   # Lists 430+ supported TV providers
  yt-dlp --ap-mso MSO_ID --ap-username USER --ap-password PASS "TV_EPISODE_URL"
  ```
- **Mutual TLS Client Certificates:** `--client-certificate CERT.pem --client-certificate-key KEY.pem --client-certificate-password PASS`.

---

## 3. TLS Fingerprint Impersonation (`--impersonate` + `curl_cffi`)

Requires `curl_cffi` (installed via `pip install "yt-dlp[default,curl-cffi]"` or official binary). Defeats Cloudflare and JA3/JA4 TLS fingerprinting:

```bash
# List available impersonation targets on this machine
yt-dlp --list-impersonate-targets

# Impersonate Chrome / Safari / Firefox / Edge / Tor
yt-dlp --impersonate chrome "URL"
yt-dlp --impersonate safari "URL"
yt-dlp --impersonate "" "URL"   # Impersonate any available target automatically
```
*(Avoid forcing `--impersonate` globally in config unless needed—yt-dlp warns it can reduce speed/stability on sites that do not need it.)*

---

## 4. Proxies, Geo-Bypass & Custom Headers

- **Proxies (`--proxy`):** Supports `http://`, `https://`, `socks4://`, `socks5://` (`--proxy ""` forces direct connection overriding env vars).
- **Geo-verification proxy (`--geo-verification-proxy URL`):** Uses the proxy only for geo-IP check, then downloads directly at full speed.
- **X-Forwarded-For spoofing (`--xff VALUE`):** `default`, `never`, CIDR block, or 2-letter ISO 3166-2 country code (e.g., `--xff US` or `--xff GB`).
- **IP stack & custom headers:** `-4` (`--force-ipv4`), `-6` (`--force-ipv6`), `--source-address IP`, `--add-headers "Referer:https://example.com"`, `--legacy-server-connect`, `--no-check-certificates`, `--prefer-insecure`, `--enable-file-urls` (disabled by default for security).

---

## 5. Speed, Concurrency, Retries, Rate Limits & Sleep Jitter

```bash
# Download 8 DASH/HLS fragments concurrently
yt-dlp -N 8 "URL"

# Cap bandwidth to 5 MB/s; re-extract automatically if throttled below 100 KB/s
yt-dlp -r 5M --throttled-rate 100K "URL"

# Chunked HTTP requests (experimental bandwidth-throttle bypass)
yt-dlp --http-chunk-size 10M "URL"

# Exponential/linear retry backoff for HTTP, fragments, file access, and extractors
yt-dlp -R 10 --fragment-retries 10 --extractor-retries 5 \
  --retry-sleep "http:exp=1:30" --retry-sleep "fragment:linear=1::2" "URL"

# Built-in polite sleep preset (-t sleep expands to sleep-subtitles 5, sleep-requests 0.75, sleep-interval 10..20)
yt-dlp -t sleep "PLAYLIST_URL"
```

Keep or discard intermediate fragments with `--keep-fragments` / `--no-keep-fragments`, resume partial files with `-c` (`--continue`, default) and `.part` files (`--part`, default), or ignore missing DASH/HLS segments with `--skip-unavailable-fragments` (default) vs `--abort-on-unavailable-fragments`.

---

## 6. External Downloaders (`aria2c`, `curl`, `ffmpeg`, `wget`, `axel`, `httpie`)

Delegate downloads globally or per protocol (`http`, `ftp`, `m3u8`, `dash`, `rtmp`):

```bash
# Use aria2c with 16 connections per server for HTTP/FTP, native for DASH/HLS
yt-dlp --downloader aria2c --downloader "dash,m3u8:native" \
  --downloader-args "aria2c:-x 16 -s 16 -k 1M" "URL"

# Use ffmpeg as downloader (useful for certain live/HLS edge cases)
yt-dlp --downloader ffmpeg --downloader-args "ffmpeg_i:-reconnect 1 -reconnect_streamed 1" "URL"
```

---

## 7. Stream Repair (`--fixup`) & Debug Diagnostics

- **`--fixup POLICY`:** `detect_or_warn` (default), `never`, `warn`, `force`. Automatically repairs malformed AAC/M4A containers (`FixupM4a`), M3U8 timestamps (`FixupM3u8`), stretched aspect ratios (`FixupStretched`), timestamps (`FixupTimestamp`), and durations (`FixupDuration`).
- **Diagnostics:** `-v` (`--verbose`), `--dump-pages` (base64 intermediary pages), `--write-pages` (save HTML/API responses to disk), `--print-traffic` (full HTTP traffic log), `--rm-cache-dir` (clear cached extractor signatures/client IDs).
