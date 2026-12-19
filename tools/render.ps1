param(
  [string]$Mode = "png",
  [string]$Src = "design/screens/home.html",
  [string]$Out = "design/png/home.png",
  [int]$W = 390,
  [int]$H = 844,
  [int]$Scale = 2
)
$ErrorActionPreference = "Stop"
$root = (Get-Location).Path
$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
if (-not (Test-Path $chrome)) { throw "Chrome tidak ditemukan di $chrome" }
$srcPath = Join-Path $root $Src
$outPath = Join-Path $root $Out
New-Item -ItemType Directory -Force -Path (Split-Path $outPath) | Out-Null
$uri = ([System.Uri]($srcPath)).AbsoluteUri
$profile = Join-Path $root ".builder/chrome-profile"
$args = @("--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run",
  "--user-data-dir=$profile", "--force-device-scale-factor=$Scale", "--window-size=$W,$H")
if ($Mode -eq "png") {
  $args += "--screenshot=$outPath"
} else {
  $args += "--no-pdf-header-footer", "--print-to-pdf=$outPath"
}
$args += $uri
& $chrome @args 2>$null | Out-Null
if (-not (Test-Path $outPath)) { throw "Render gagal: $outPath" }
Write-Output "OK $outPath"
