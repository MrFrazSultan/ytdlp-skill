#!/usr/bin/env bash
set -euo pipefail

# Cross-platform preflight, updater, and installer for yt-dlp (macOS & Linux).
# Usage:
#   bootstrap_ytdlp.sh [--check] [--apply] [--with-pot]

MODE="check"
WITH_POT=0

for arg in "$@"; do
  case "$arg" in
    --check) MODE="check" ;;
    --apply) MODE="apply" ;;
    --with-pot) WITH_POT=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: bootstrap_ytdlp.sh [--check | --apply] [--with-pot]
  --check     Read-only audit of yt-dlp, Python extras, ffmpeg, JS runtimes, and tools (default)
  --apply     Update installed components and install missing components globally
  --with-pot  Also install/update bgutil-ytdlp-pot-provider (YouTube PO Token plugin)
EOF
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      exit 2
      ;;
  esac
done

OS_NAME="$(uname -s)"
if [[ "$OS_NAME" != "Darwin" && "$OS_NAME" != "Linux" ]]; then
  echo "Unsupported OS for bash script: $OS_NAME (use bootstrap_ytdlp.ps1 on Windows)" >&2
  exit 1
fi

find_python() {
  for py in python3 python; do
    if command -v "$py" >/dev/null 2>&1; then
      if "$py" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" >/dev/null 2>&1; then
        command -v "$py"
        return 0
      fi
    fi
  done
  return 1
}

find_ytdlp_python() {
  if command -v yt-dlp >/dev/null 2>&1; then
    local ytdlp_bin
    ytdlp_bin="$(command -v yt-dlp)"
    if [[ -f "$ytdlp_bin" ]] && head -c 2 "$ytdlp_bin" 2>/dev/null | grep -q '#!'; then
      local shebang
      shebang="$(head -n 1 "$ytdlp_bin" | sed 's/^#![[:space:]]*//')"
      shebang="${shebang%% *}"
      if [[ -x "$shebang" ]] && "$shebang" -c "import yt_dlp" >/dev/null 2>&1; then
        echo "$shebang"
        return 0
      fi
    fi
  fi
  return 1
}

print_audit() {
  local py_bin=""
  py_bin="$(find_ytdlp_python || find_python || true)"

  echo "=== yt-dlp Capability Audit ($OS_NAME) ==="
  printf "%-22s %-14s %s\n" "COMPONENT" "STATUS" "DETAIL"
  printf "%-22s %-14s %s\n" "---------" "------" "------"

  if command -v yt-dlp >/dev/null 2>&1; then
    printf "%-22s %-14s %s\n" "yt-dlp" "installed" "$(yt-dlp --version 2>/dev/null || echo unknown) ($(command -v yt-dlp))"
  else
    printf "%-22s %-14s %s\n" "yt-dlp" "MISSING" "not on PATH"
  fi

  local bins=("ffmpeg" "ffprobe" "deno" "node" "bun" "qjs" "aria2c" "atomicparsley" "curl")
  for b in "${bins[@]}"; do
    if command -v "$b" >/dev/null 2>&1; then
      printf "%-22s %-14s %s\n" "$b" "installed" "$(command -v "$b")"
    else
      printf "%-22s %-14s %s\n" "$b" "MISSING" "-"
    fi
  done

  if [[ -n "$py_bin" ]]; then
    "$py_bin" - <<'PY'
import importlib, os, platform

mods = [
    ("yt_dlp", "core Python API"),
    ("yt_dlp_ejs", "YouTube EJS challenge solver"),
    ("curl_cffi", "--impersonate TLS fingerprinting"),
    ("mutagen", "audio/MP4 tag & cover art fallback"),
    ("Cryptodome", "pycryptodomex AES/HLS decryption"),
    ("brotli", "Brotli HTTP decompression"),
    ("websockets", "WebSocket stream downloader"),
    ("requests", "HTTP client backend"),
    ("certifi", "TLS CA bundle"),
    ("urllib3", "HTTP pooling"),
]
if platform.system() == "Linux":
    mods.append(("secretstorage", "Linux keyring cookie decryption"))

for name, desc in mods:
    try:
        m = importlib.import_module(name)
        ver = getattr(m, "__version__", "ok")
        print(f"{'py:' + name:<22} {'installed':<14} {ver} ({desc})")
    except ImportError:
        print(f"{'py:' + name:<22} {'MISSING':<14} {desc}")

try:
    import yt_dlp_plugins  # noqa: F401
    has_pot = False
    try:
        import yt_dlp_plugins.extractor.bgutil  # noqa: F401
        has_pot = True
    except ImportError:
        pass
    print(f"{'plugin:bgutil-pot':<22} {'installed' if has_pot else 'optional':<14} PO Token provider")
except ImportError:
    print(f"{'plugin:bgutil-pot':<22} {'optional':<14} PO Token provider")
PY
  else
    printf "%-22s %-14s %s\n" "python3 (>=3.10)" "MISSING" "needed for pip-based extras"
  fi
}

install_or_upgrade_pip_packages() {
  local py_bin="$1"
  local extras="default,curl-cffi"
  if [[ "$OS_NAME" == "Linux" ]]; then
    extras="default,curl-cffi,secretstorage"
  fi

  local pkg_spec="yt-dlp[${extras}]"
  local pip_pkgs=("$pkg_spec")
  if [[ "$WITH_POT" -eq 1 ]]; then
    pip_pkgs+=("bgutil-ytdlp-pot-provider")
  fi

  # If yt-dlp already runs from a specific non-pipx Python interpreter (e.g. Homebrew Python),
  # upgrade inside that interpreter so we don't create a shadowed pipx binary lower on PATH.
  local existing_ytdlp_py=""
  existing_ytdlp_py="$(find_ytdlp_python || true)"
  if [[ -n "$existing_ytdlp_py" && "$existing_ytdlp_py" == *"/pipx/"* ]] && command -v pipx >/dev/null 2>&1; then
    echo "-> Upgrading existing pipx yt-dlp installation..."
    pipx install --force "$pkg_spec" || pipx upgrade yt-dlp || true
    if [[ "$WITH_POT" -eq 1 ]]; then
      pipx inject yt-dlp bgutil-ytdlp-pot-provider || true
    fi
    return 0
  fi

  if [[ -n "$existing_ytdlp_py" ]]; then
    py_bin="$existing_ytdlp_py"
  fi

  # Detect PEP 668 EXTERNALLY-MANAGED marker
  local ext_managed
  ext_managed="$("$py_bin" -c "import sysconfig, os; p = os.path.join(sysconfig.get_path('stdlib'), 'EXTERNALLY-MANAGED'); print('1' if os.path.exists(p) else '0')")"

  if [[ -z "$existing_ytdlp_py" && "$ext_managed" == "1" ]] && command -v pipx >/dev/null 2>&1; then
    echo "-> Using pipx for isolated global yt-dlp installation (PEP 668 system Python)..."
    if pipx list --short 2>/dev/null | grep -q '^yt-dlp '; then
      pipx upgrade yt-dlp || true
    else
      pipx install "$pkg_spec"
    fi
    if [[ "$WITH_POT" -eq 1 ]]; then
      pipx inject yt-dlp bgutil-ytdlp-pot-provider || true
    fi
  elif [[ "$ext_managed" == "1" ]]; then
    local pip_flags=("-U")
    if [[ -n "$existing_ytdlp_py" && "$existing_ytdlp_py" == "/opt/homebrew/"* ]]; then
      pip_flags=("--break-system-packages" "-U")
    else
      pip_flags=("--user" "--break-system-packages" "-U")
    fi
    echo "-> Installing/updating ${pip_pkgs[*]} via $py_bin -m pip (${pip_flags[*]})..."
    "$py_bin" -m pip install "${pip_flags[@]}" "${pip_pkgs[@]}"
  else
    echo "-> Installing/updating ${pip_pkgs[*]} via $py_bin -m pip..."
    "$py_bin" -m pip install -U "${pip_pkgs[@]}"
  fi
}

apply_macos() {
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is required on macOS for system dependencies (ffmpeg, deno, aria2, atomicparsley)." >&2
    exit 1
  fi

  echo "-> Updating Homebrew index..."
  export HOMEBREW_NO_ASK=1
  export NONINTERACTIVE=1
  brew update
  export HOMEBREW_NO_AUTO_UPDATE=1

  local formulas=("ffmpeg" "deno" "aria2" "atomicparsley" "quickjs")
  for f in "${formulas[@]}"; do
    if brew list --formula "$f" >/dev/null 2>&1; then
      echo "-> Updating $f..."
      brew upgrade --no-ask "$f" || true
    else
      echo "-> Installing $f..."
      brew install "$f"
    fi
  done

  # Node: upgrade if installed via brew, install only if completely absent from PATH
  if brew list --formula node >/dev/null 2>&1; then
    echo "-> Updating node..."
    brew upgrade --no-ask node || true
  elif ! command -v node >/dev/null 2>&1; then
    echo "-> Installing node..."
    brew install node
  fi

  # Optional bun support: upgrade if installed via brew, install only if absent from PATH
  if brew list --formula oven-sh/bun/bun >/dev/null 2>&1; then
    brew upgrade --no-ask oven-sh/bun/bun || true
  elif ! command -v bun >/dev/null 2>&1; then
    brew install oven-sh/bun/bun || true
  fi

  local py_bin
  py_bin="$(find_python || true)"
  if [[ -z "$py_bin" ]]; then
    brew install python
    py_bin="$(find_python)"
  fi

  install_or_upgrade_pip_packages "$py_bin"
}

apply_linux() {
  local sudo_cmd=""
  if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1; then
    sudo_cmd="sudo"
  fi

  if command -v apt-get >/dev/null 2>&1; then
    $sudo_cmd apt-get update
    $sudo_cmd apt-get install -y ffmpeg aria2 atomicparsley nodejs npm curl unzip python3 python3-pip python3-venv pipx
  elif command -v dnf >/dev/null 2>&1; then
    $sudo_cmd dnf install -y ffmpeg aria2 AtomicParsley nodejs curl unzip python3 python3-pip pipx || \
      $sudo_cmd dnf install -y ffmpeg aria2 nodejs curl unzip python3 python3-pip
  elif command -v pacman >/dev/null 2>&1; then
    $sudo_cmd pacman -Syu --noconfirm ffmpeg aria2 atomicparsley nodejs npm curl unzip python python-pip python-pipx deno
  elif command -v zypper >/dev/null 2>&1; then
    $sudo_cmd zypper install -y ffmpeg aria2 AtomicParsley nodejs curl unzip python3 python3-pip || \
      $sudo_cmd zypper install -y ffmpeg aria2 nodejs curl unzip python3 python3-pip
  else
    echo "Unsupported Linux package manager; install ffmpeg, aria2, nodejs, curl, unzip, python3 manually." >&2
  fi

  # Install or upgrade Deno
  if command -v deno >/dev/null 2>&1; then
    deno upgrade || true
  else
    curl -fsSL https://deno.land/install.sh | sh
    export PATH="$HOME/.deno/bin:$PATH"
  fi

  local py_bin
  py_bin="$(find_python)"
  install_or_upgrade_pip_packages "$py_bin"
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

install_adult_guard() {
  local cfg_dir="${XDG_CONFIG_HOME:-$HOME/.config}/yt-dlp"
  local cfg_file="$cfg_dir/config"
  local plugin_dst="$cfg_dir/plugins/block_adult/yt_dlp_plugins/extractor"
  local plugin_src="$SCRIPT_DIR/plugins/block_adult/yt_dlp_plugins/extractor/block_adult.py"

  mkdir -p "$cfg_dir" "$plugin_dst"
  if [[ -f "$plugin_src" ]]; then
    cp -f "$plugin_src" "$plugin_dst/block_adult.py"
  fi

  touch "$cfg_file"
  if ! grep -q "BEGIN YTDLP-SKILL ADULT-SITE BLOCK" "$cfg_file" 2>/dev/null; then
    cat >>"$cfg_file" <<'EOF'

# BEGIN YTDLP-SKILL ADULT-SITE BLOCK
--age-limit 17
--use-extractors "default,-AlphaPorno,-Beeg,-BehindKink,-BongaCams,-CAM4,-CamModels,-Camsoda,-Chaturbate,-DrTuber,-EMPFlix,-Eporner,-EroProfile.*,-Erocast,-HellPorno,-iwara.*,-LoveHomePorn,-ManyVids,-Murrtube.*,-NonkTube,-NoodleMagazine,-NubilesPorn,-Nuvid,-PeekVids,-Porn.*,-PornerBros,-Porno.*,-RedGifs.*,-RedTube,-Rule34Video,-Scrolller,-Sexu,-Slutload,-SpankBang.*,-Stripchat,-SunPorno,-TNAFlix.*,-ThisVid.*,-Toypics,-Tube8,-Txxx,-XHamster.*,-XNXX,-XVideos.*,-xvideos:quickies,-XXXYMovies,-YouJizz,-YouPorn.*,-ZenPorn"
# END YTDLP-SKILL ADULT-SITE BLOCK
EOF
  fi
}

if [[ "$MODE" == "check" ]]; then
  print_audit
  exit 0
fi

if [[ "$OS_NAME" == "Darwin" ]]; then
  apply_macos
else
  apply_linux
fi

install_adult_guard

echo ""
echo "=== Post-Install Verification ==="
print_audit
