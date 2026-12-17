# 01 · Cross-Platform Environment Setup, Dependencies & Global Configuration

## Table of Contents
1. [Complete Dependency Matrix (Why Each Component Exists)](#1-complete-dependency-matrix-why-each-component-exists)
2. [Automated Preflight, Update & Install Scripts](#2-automated-preflight-update--install-scripts)
3. [Manual Installation & Updates by OS](#3-manual-installation--updates-by-os)
4. [Global Configuration Files (`config`)](#4-global-configuration-files-config)
5. [JavaScript Runtimes & `yt-dlp-ejs` (YouTube Support)](#5-javascript-runtimes--yt-dlp-ejs-youtube-support)
6. [Updating `yt-dlp` Channels (`stable`, `nightly`, `master`)](#6-updating-yt-dlp-channels-stable-nightly-master)

---

## 1. Complete Dependency Matrix (Why Each Component Exists)

| Component | Category | Required? | Capabilities Unlocked |
|---|---|---|---|
| `yt-dlp` | Core CLI & Python lib | **Required** | 1,756+ extractors, CLI flags, `yt_dlp.YoutubeDL` Python API |
| `ffmpeg` + `ffprobe` | Media processing | **Strongly Recommended** | Stream merging (`bv*+ba`), `-x` audio extraction, `--download-sections`, `--split-chapters`, `--remove-chapters`, `--remux-video`, `--recode-video`, `--embed-subs`, `--embed-metadata`, `--embed-chapters`, `--embed-thumbnail`, `--convert-thumbnails`, SponsorBlock cuts, `--fixup` |
| `deno` | JS Runtime (default) | **Strongly Recommended** | Default JS runtime for `yt-dlp-ejs` YouTube challenge solving (`--js-runtimes deno`) |
| `node` / `bun` / `quickjs` | JS Runtimes (alt) | Optional | Alternative JS runtimes via `--js-runtimes node` / `quickjs` / `bun` (`bun` is lowest-priority/deprecated fallback) |
| `yt-dlp-ejs` | Python/JS solver | **Strongly Recommended** | Companion JS challenge-solver package for YouTube (`pip install "yt-dlp[default]"` includes it; must match `yt-dlp` version) |
| `curl_cffi` | HTTP/TLS impersonation | **Recommended** | Unlocks `--impersonate` (Chrome, Safari, Firefox, Edge, Tor TLS fingerprinting for anti-bot sites like Cloudflare-fronted sites) |
| `mutagen` | Python audio/MP4 tagger | **Recommended** | Metadata & thumbnail embedding fallback when FFmpeg cannot write specific container tags (e.g. certain MP4/OGG/Opus/FLAC cover art paths) |
| `pycryptodomex` | Crypto (`Cryptodome`) | **Recommended** | Decrypts AES-128 encrypted HLS streams (`#EXT-X-KEY`), certain DRM-free encrypted manifests, and extractor signatures |
| `brotli` / `brotlicffi` | HTTP compression | **Recommended** | Decompresses Brotli (`br`) HTTP responses (CPython uses `brotli`; PyPy uses `brotlicffi`) |
| `websockets` | Network transport | **Recommended** | Required for WebSocket livestreams/extractors (e.g. `websocket.py` downloader) |
| `requests` + `urllib3` + `certifi` | HTTP & TLS CA bundle | **Recommended** | Modern HTTP backend and up-to-date root certificates |
| `secretstorage` | Linux keyring | Linux only | Decrypts Chromium-based browser cookies on Linux (`gnomekeyring` / `kwallet`) when using `--cookies-from-browser` |
| `xattr` / `pyxattr` | Extended attributes | Optional (Linux/macOS) | Writes Dublin Core / XDG metadata into filesystem extended attributes (`--xattrs`); macOS uses built-in `xattr` tool/stdlib when available |
| `aria2` (`aria2c`) | External downloader | Optional | Multi-connection segmented HTTP/FTP download acceleration (`--downloader aria2c`) |
| `atomicparsley` | Legacy MP4 tagger | Optional | Legacy fallback for embedding thumbnails/metadata into `.mp4`/`.m4a` when FFmpeg/Mutagen is not preferred |

---

## 2. Automated Preflight, Update & Install Scripts

This skill ships two self-contained scripts that **check** every dependency above, **update** anything already installed, and **install** anything missing:

- **macOS & Linux:** [`scripts/bootstrap_ytdlp.sh`](../scripts/bootstrap_ytdlp.sh)
  - Audit only: `bash scripts/bootstrap_ytdlp.sh --check`
  - Update existing + install missing: `bash scripts/bootstrap_ytdlp.sh --apply`
  - Also install PO Token plugin (`bgutil-ytdlp-pot-provider`): `bash scripts/bootstrap_ytdlp.sh --apply --with-pot`
- **Windows (PowerShell):** [`scripts/bootstrap_ytdlp.ps1`](../scripts/bootstrap_ytdlp.ps1)
  - Audit only: `powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -CheckOnly`
  - Update existing + install missing: `powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply`
  - Also install PO Token plugin: `powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply -WithPot`

---

## 3. Manual Installation & Updates by OS

### macOS
1. **Option 1 — Python (`pip`) + Homebrew system tools (matches existing `/opt/homebrew` Python setup):**
   ```bash
   brew update
   brew install ffmpeg deno node aria2 atomicparsley quickjs || true
   brew upgrade ffmpeg deno node aria2 atomicparsley quickjs || true
   python3 -m pip install -U "yt-dlp[default,curl-cffi]"
   ```
   *(Note: If your Python has an `EXTERNALLY-MANAGED` marker, use `pipx install "yt-dlp[default,curl-cffi]"` or `pipx upgrade yt-dlp` or a dedicated venv instead of forcing `--break-system-packages`.)*
2. **Option 2 — Pure Homebrew (`brew install yt-dlp`):**
   ```bash
   brew install yt-dlp ffmpeg aria2 atomicparsley
   brew upgrade yt-dlp ffmpeg aria2 atomicparsley
   ```
   *(Homebrew's `yt-dlp` formula already depends on `deno`, `curl-impersonate`, `certifi`, and `cffi`.)*

### Linux (Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE)
1. **System packages (`ffmpeg`, `aria2`, `atomicparsley`, `nodejs`, `curl`, `python3-pip`):**
   - **Debian / Ubuntu:**
     ```bash
     sudo apt-get update && sudo apt-get install -y ffmpeg aria2 atomicparsley nodejs npm curl unzip python3-pip python3-venv
     ```
   - **Fedora / RHEL:**
     ```bash
     sudo dnf install -y ffmpeg aria2 AtomicParsley nodejs curl unzip python3-pip
     ```
   - **Arch Linux:**
     ```bash
     sudo pacman -Syu --noconfirm ffmpeg aria2 atomicparsley nodejs npm curl unzip python-pip deno
     ```
   - **openSUSE:**
     ```bash
     sudo zypper install -y ffmpeg aria2 AtomicParsley nodejs curl unzip python3-pip
     ```
2. **Deno (if not installed via distro package):**
   ```bash
   curl -fsSL https://deno.land/install.sh | sh
   ```
3. **yt-dlp + all Python extras (`default`, `curl-cffi`, `secretstorage` for Linux browser cookies):**
   ```bash
   # Using pipx (recommended on modern Ubuntu/Debian/Arch with PEP 668):
   pipx install "yt-dlp[default,curl-cffi,secretstorage]" || pipx upgrade yt-dlp
   # Or inside user/venv pip:
   python3 -m pip install --user -U "yt-dlp[default,curl-cffi,secretstorage]"
   ```

### Windows (10 / 11)
1. **System tools via `winget` (built into Windows 10/11) or `scoop`:**
   ```powershell
   winget install --id Gyan.FFmpeg -e
   winget install --id DenoLand.Deno -e
   winget install --id OpenJS.NodeJS.LTS -e
   winget install --id Oven-sh.Bun -e
   winget install --id aria2.aria2 -e
   winget install --id Python.Python.3.12 -e
   ```
   *(Or via `scoop install ffmpeg deno nodejs bun aria2 atomicparsley python`.)*
2. **yt-dlp + full Python extras (global user install):**
   ```powershell
   py -m pip install -U "yt-dlp[default,curl-cffi]"
   ```
   *(Alternatively, standalone `yt-dlp.exe` via `winget install yt-dlp.yt-dlp` bundles `curl_cffi` and `yt-dlp-ejs`.)*

---

## 4. Global Configuration Files (`config`)

`yt-dlp` reads global defaults from OS-specific config paths unless `--ignore-config` is passed:

| OS | User Config Paths (checked in order) | System Config Path |
|---|---|---|
| **macOS / Linux** | `${XDG_CONFIG_HOME}/yt-dlp/config`, `~/.config/yt-dlp/config`, `~/.config/yt-dlp.conf`, `~/.yt-dlp/config` | `/etc/yt-dlp.conf` |
| **Windows** | `%APPDATA%\yt-dlp\config`, `%APPDATA%\yt-dlp\config.txt`, `%USERPROFILE%\yt-dlp.conf`, `%USERPROFILE%\yt-dlp\config.txt` | — |
| **Portable** | `yt-dlp.conf` in the same directory as the binary | — |

Recommended global `config` starter (safe defaults, preserves compatibility):
```ini
# Keep filenames clean across OSes if syncing folders
# --windows-filenames

# Prefer modern JS runtime fallback if deno isn't on PATH
--js-runtimes deno
--js-runtimes node

# Embed chapters & metadata by default when appropriate (optional)
# --embed-chapters
```
Load an alternate profile config explicitly with `--config-locations /path/to/profile.conf` or disable all configs with `--ignore-config`.

---

## 5. JavaScript Runtimes & `yt-dlp-ejs` (YouTube Support)

Modern YouTube extraction requires solving player JS challenges using `yt-dlp-ejs` + an external JavaScript runtime:
- **Priority order:** `deno` (enabled by default) → `node` → `quickjs` → `bun` (lowest priority).
- **Important rule:** Only `deno` is enabled automatically. To use `node` when `deno` is not installed (or as fallback), pass:
  ```bash
  yt-dlp --js-runtimes node "URL"
  # Or specify an explicit binary path:
  yt-dlp --js-runtimes "deno:/opt/homebrew/bin/deno" --js-runtimes "node:/usr/local/bin/node" "URL"
  ```
- **Remote components:** Official standalone binaries and `yt-dlp[default]` (`yt-dlp-ejs`) ship the solver scripts locally. Only pass `--remote-components ejs:github` or `--remote-components ejs:npm` if your environment lacks `yt-dlp-ejs`.
- **Version lock warning:** When upgrading `yt-dlp` via `pip`, always upgrade `yt-dlp[default]` together so `yt-dlp-ejs` stays matched to `yt-dlp`.

---

## 6. Updating `yt-dlp` Channels (`stable`, `nightly`, `master`)

If `yt-dlp` was installed via official release binary:
```bash
yt-dlp -U                     # Update on current channel
yt-dlp --update-to nightly    # Switch to nightly builds (fastest YouTube/site fixes)
yt-dlp --update-to stable     # Return to stable releases
yt-dlp --update-to master     # Track bleeding-edge master
```
If installed via `pip` / `pipx` / `brew`, update using the package manager (`pip install -U "yt-dlp[default,curl-cffi]"` or `brew upgrade yt-dlp`), or for nightly via pip:
```bash
python3 -m pip install -U --pre "yt-dlp[default,curl-cffi]"
```
