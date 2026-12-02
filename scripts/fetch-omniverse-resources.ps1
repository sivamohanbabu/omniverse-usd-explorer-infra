<#
.SYNOPSIS
    Fetch official NVIDIA Omniverse repositories into .\upstream\ on Windows.
.DESCRIPTION
    Clones or updates NVIDIA-Omniverse/kit-app-template (containing USD Explorer and USD Composer
    templates) and optional companion repositories into the git-ignored upstream\ folder.
#>
[CmdletBinding()]
param(
    [switch]$WebViewer,
    [switch]$Examples,
    [switch]$All,
    [switch]$SkipGpuCheck
)

$ErrorActionPreference = "Stop"

if ($All) {
    $WebViewer = $true
    $Examples = $true
}

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$UpstreamDir = Join-Path $RepoRoot "upstream"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is required but not installed."
}

if (-not $SkipGpuCheck) {
    Write-Host "==> Running GPU & driver preflight check..."
    if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
        $gpuInfo = & nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>$null
        if ($gpuInfo) {
            Write-Host "Detected GPU(s):"
            $gpuInfo | ForEach-Object { Write-Host "  - $_" }
            if ($gpuInfo -match '\b(A100|A800|A30|H100|H200|H800)\b') {
                Write-Warning "Compute-only GPU detected. USD Explorer and USD Composer require an RTX GPU with hardware RT Cores."
            }
        }
    } else {
        Write-Warning "nvidia-smi not found. Ensure an NVIDIA RTX GPU and driver (>= 551.78 on Windows) are installed."
    }
}

New-Item -ItemType Directory -Force -Path $UpstreamDir | Out-Null

function Sync-OmniRepo {
    param(
        [string]$Name,
        [string]$Url,
        [string]$Branch = ""
    )
    $Target = Join-Path $UpstreamDir $Name
    if (Test-Path (Join-Path $Target ".git")) {
        Write-Host "==> Updating $Name..."
        git -C $Target fetch --tags --prune
        git -C $Target pull --ff-only
    } else {
        Write-Host "==> Cloning $Name..."
        if ($Branch) {
            git clone --branch $Branch --depth 1 $Url $Target
        } else {
            git clone --depth 1 $Url $Target
        }
    }
}

Sync-OmniRepo -Name "kit-app-template" -Url "https://github.com/NVIDIA-Omniverse/kit-app-template.git"

if ($WebViewer) {
    Sync-OmniRepo -Name "web-viewer-sample" -Url "https://github.com/NVIDIA-Omniverse/web-viewer-sample.git" -Branch "1.5.2"
}

if ($Examples) {
    Sync-OmniRepo -Name "USD-Tutorials-And-Examples" -Url "https://github.com/NVIDIA-Omniverse/USD-Tutorials-And-Examples.git"
    Sync-OmniRepo -Name "OpenUSD-Code-Samples" -Url "https://github.com/NVIDIA-Omniverse/OpenUSD-Code-Samples.git"
    Sync-OmniRepo -Name "deep-dive-into-microservices" -Url "https://github.com/NVIDIA-Omniverse/deep-dive-into-microservices.git"
}

Write-Host ""
Write-Host "Done! Upstream Omniverse resources are available under: $UpstreamDir"
Write-Host "Next steps:"
Write-Host "  1. cd `"$UpstreamDir\kit-app-template`""
Write-Host "  2. .\repo.bat template new   # Choose USD Explorer or USD Composer"
Write-Host "  3. .\repo.bat build"
Write-Host "  4. .\repo.bat launch"
