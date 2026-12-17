<#
.SYNOPSIS
  Cross-platform preflight, updater, and installer for yt-dlp on Windows.
.USAGE
  powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -CheckOnly
  powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply
  powershell -ExecutionPolicy Bypass -File scripts\bootstrap_ytdlp.ps1 -Apply -WithPot
#>

param(
    [switch]$CheckOnly,
    [switch]$Apply,
    [switch]$WithPot
)

if (-not $Apply) { $CheckOnly = $true }

function Get-PythonCmd {
    foreach ($candidate in @("py", "python", "python3")) {
        $cmd = Get-Command $candidate -ErrorAction SilentlyContinue
        if ($cmd) {
            try {
                & $candidate -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" 2>$null
                if ($LASTEXITCODE -eq 0) { return $candidate }
            } catch {}
        }
    }
    return $null
}

function Show-Audit {
    Write-Host "=== yt-dlp Capability Audit (Windows) ===" -ForegroundColor Cyan
    $bins = @("yt-dlp", "ffmpeg", "ffprobe", "deno", "node", "bun", "qjs", "aria2c", "atomicparsley", "curl")
    foreach ($b in $bins) {
        $c = Get-Command $b -ErrorAction SilentlyContinue
        if ($c) {
            Write-Host ("{0,-22} {1,-12} {2}" -f $b, "installed", $c.Source)
        } else {
            Write-Host ("{0,-22} {1,-12} {2}" -f $b, "MISSING", "-") -ForegroundColor Yellow
        }
    }

    $py = Get-PythonCmd
    if ($py) {
        & $py -c @"
import importlib
mods = [
    ('yt_dlp', 'core Python API'),
    ('yt_dlp_ejs', 'YouTube EJS challenge solver'),
    ('curl_cffi', '--impersonate TLS fingerprinting'),
    ('mutagen', 'audio/MP4 tag fallback'),
    ('Cryptodome', 'pycryptodomex AES/HLS decryption'),
    ('brotli', 'Brotli HTTP decompression'),
    ('websockets', 'WebSocket stream downloader'),
    ('requests', 'HTTP client backend'),
    ('certifi', 'TLS CA bundle'),
    ('urllib3', 'HTTP pooling'),
]
for name, desc in mods:
    try:
        m = importlib.import_module(name)
        print(f'py:{name:<19} installed    {getattr(m, \"__version__\", \"ok\")} ({desc})')
    except ImportError:
        print(f'py:{name:<19} MISSING      {desc}')
"@
    } else {
        Write-Host ("{0,-22} {1,-12} {2}" -f "python (>=3.10)", "MISSING", "needed for pip extras") -ForegroundColor Yellow
    }
}

if ($CheckOnly -and -not $Apply) {
    Show-Audit
    exit 0
}

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
$hasScoop  = [bool](Get-Command scoop -ErrorAction SilentlyContinue)
$hasChoco  = [bool](Get-Command choco -ErrorAction SilentlyContinue)

if ($hasWinget) {
    $wingetPkgs = @(
        @{ Cmd = "ffmpeg"; Id = "Gyan.FFmpeg" },
        @{ Cmd = "deno";   Id = "DenoLand.Deno" },
        @{ Cmd = "node";   Id = "OpenJS.NodeJS.LTS" },
        @{ Cmd = "bun";    Id = "Oven-sh.Bun" },
        @{ Cmd = "aria2c"; Id = "aria2.aria2" },
        @{ Cmd = "python"; Id = "Python.Python.3.12" }
    )
    foreach ($p in $wingetPkgs) {
        if (Get-Command $p.Cmd -ErrorAction SilentlyContinue) {
            Write-Host "-> Updating $($p.Id)..."
            winget upgrade --id $p.Id -e --accept-source-agreements --accept-package-agreements | Out-Null
        } else {
            Write-Host "-> Installing $($p.Id)..."
            winget install --id $p.Id -e --accept-source-agreements --accept-package-agreements
        }
    }
} elseif ($hasScoop) {
    scoop update
    foreach ($pkg in @("ffmpeg", "deno", "nodejs-lts", "bun", "aria2", "atomicparsley", "python")) {
        scoop install $pkg
        scoop update $pkg
    }
} elseif ($hasChoco) {
    choco upgrade -y ffmpeg deno nodejs-lts aria2 atomicparsley python
} else {
    Write-Warning "No winget, scoop, or choco detected. Install ffmpeg, deno, nodejs, aria2, and Python 3.12 manually."
}

$py = Get-PythonCmd
if ($py) {
    $pipPkgs = @("yt-dlp[default,curl-cffi]")
    if ($WithPot) { $pipPkgs += "bgutil-ytdlp-pot-provider" }
    Write-Host "-> Installing/updating $($pipPkgs -join ', ') globally via $py..."
    & $py -m pip install -U @pipPkgs
} else {
    Write-Warning "Python >= 3.10 not found after package install; reopen terminal or install standalone yt-dlp via 'winget install yt-dlp.yt-dlp'."
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$CfgDir = Join-Path $env:APPDATA "yt-dlp"
$CfgFile = Join-Path $CfgDir "config.txt"
$PluginDst = Join-Path $CfgDir "plugins\block_adult\yt_dlp_plugins\extractor"
$PluginSrc = Join-Path $ScriptDir "plugins\block_adult\yt_dlp_plugins\extractor\block_adult.py"

New-Item -ItemType Directory -Force $CfgDir, $PluginDst | Out-Null
if (Test-Path $PluginSrc) {
    Copy-Item -Force $PluginSrc (Join-Path $PluginDst "block_adult.py")
}
if (-not (Test-Path $CfgFile)) { New-Item -ItemType File -Force $CfgFile | Out-Null }
$existingCfg = Get-Content -Raw $CfgFile -ErrorAction SilentlyContinue
if ($existingCfg -notmatch "BEGIN YTDLP-SKILL ADULT-SITE BLOCK") {
    Add-Content -Path $CfgFile -Value @"

# BEGIN YTDLP-SKILL ADULT-SITE BLOCK
--age-limit 17
--use-extractors "default,-AlphaPorno,-Beeg,-BehindKink,-BongaCams,-CAM4,-CamModels,-Camsoda,-Chaturbate,-DrTuber,-EMPFlix,-Eporner,-EroProfile.*,-Erocast,-HellPorno,-iwara.*,-LoveHomePorn,-ManyVids,-Murrtube.*,-NonkTube,-NoodleMagazine,-NubilesPorn,-Nuvid,-PeekVids,-Porn.*,-PornerBros,-Porno.*,-RedGifs.*,-RedTube,-Rule34Video,-Scrolller,-Sexu,-Slutload,-SpankBang.*,-Stripchat,-SunPorno,-TNAFlix.*,-ThisVid.*,-Toypics,-Tube8,-Txxx,-XHamster.*,-XNXX,-XVideos.*,-xvideos:quickies,-XXXYMovies,-YouJizz,-YouPorn.*,-ZenPorn"
# END YTDLP-SKILL ADULT-SITE BLOCK
"@
}

Write-Host ""
Show-Audit
