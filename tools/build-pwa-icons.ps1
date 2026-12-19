# Membuat ulang seluruh ikon PWA + splash screen iPhone dari base 1024px.
# Pemakaian (dari root project):
#   powershell -ExecutionPolicy Bypass -File tools/build-pwa-icons.ps1
param(
  [string]$Base = ".builder/pwa/icon-1024.png",
  [string]$MaskableBase = ".builder/pwa/icon-maskable-1024.png",
  [string]$WebDir = "app/web"
)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

function Resolve-Full([string]$p) {
  return (Resolve-Path -LiteralPath $p).Path
}

function Save-Resized([string]$src, [string]$dst, [int]$w, [int]$h) {
  $img = [System.Drawing.Image]::FromFile((Resolve-Full $src))
  try {
    $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $g.DrawImage($img, 0, 0, $w, $h)
    $g.Dispose()
    $dir = Split-Path -Parent $dst
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
  } finally { $img.Dispose() }
}

function New-RoundedLogo([string]$src, [int]$size, [string]$dst) {
  $img = [System.Drawing.Image]::FromFile((Resolve-Full $src))
  try {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $r = [single]($size * 0.215)
    $d = [single]($r * 2)
    $s = [single]$size
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc(0, 0, $d, $d, 180, 90)
    $path.AddArc($s - $d, 0, $d, $d, 270, 90)
    $path.AddArc($s - $d, $s - $d, $d, $d, 0, 90)
    $path.AddArc(0, $s - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $g.SetClip($path)
    $g.DrawImage($img, 0, 0, $size, $size)
    $g.ResetClip()
    $g.Dispose()
    $path.Dispose()
    $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
  } finally { $img.Dispose() }
}

function New-Splash([string]$logo, [string]$dst, [int]$w, [int]$h) {
  $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
  $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#F5F7FB"))

  $logoSize = [int]($w * 0.30)
  $block = [int]($w * 0.56)
  $top = [int](($h - $block) / 2)
  $logoImg = [System.Drawing.Image]::FromFile((Resolve-Full $logo))
  try {
    $g.DrawImage($logoImg, [int](($w - $logoSize) / 2), $top, $logoSize, $logoSize)
  } finally { $logoImg.Dispose() }

  $namePx = [single]($w * 0.088)
  $tagPx = [single]($w * 0.038)
  $nameFont = New-Object System.Drawing.Font("Segoe UI", $namePx, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $tagFont = New-Object System.Drawing.Font("Segoe UI", $tagPx, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
  $nameBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml("#0F172A"))
  $tagBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml("#7C8AA0"))
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Near
  $sf.FormatFlags = [System.Drawing.StringFormatFlags]::NoWrap

  $ny = $top + $logoSize + [int]($w * 0.075)
  $nameRect = New-Object System.Drawing.RectangleF(0, [single]$ny, [single]$w, [single]($namePx * 1.35))
  $g.DrawString("Langgananku", $nameFont, $nameBrush, $nameRect, $sf)
  $ty = $ny + [int]($namePx * 1.34)
  $tagRect = New-Object System.Drawing.RectangleF(0, [single]$ty, [single]$w, [single]($tagPx * 1.5))
  $g.DrawString("Pelacak langganan digital", $tagFont, $tagBrush, $tagRect, $sf)

  $g.Dispose(); $nameFont.Dispose(); $tagFont.Dispose(); $nameBrush.Dispose(); $tagBrush.Dispose(); $sf.Dispose()
  $dir = Split-Path -Parent $dst
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

$icons = Join-Path $WebDir "icons"
$splash = Join-Path $WebDir "splash"
New-Item -ItemType Directory -Force -Path $icons, $splash | Out-Null

# Ikon PWA / Android / favicon
Save-Resized $Base (Join-Path $icons "Icon-192.png") 192 192
Save-Resized $Base (Join-Path $icons "Icon-512.png") 512 512
Save-Resized $MaskableBase (Join-Path $icons "Icon-maskable-192.png") 192 192
Save-Resized $MaskableBase (Join-Path $icons "Icon-maskable-512.png") 512 512
Save-Resized $Base (Join-Path $icons "Icon-1024.png") 1024 1024
Save-Resized $Base (Join-Path $WebDir "favicon.png") 32 32

# apple-touch-icon (iOS memakai yang 180; varian lain untuk perangkat lama)
Save-Resized $Base (Join-Path $icons "apple-touch-icon-180.png") 180 180
Save-Resized $Base (Join-Path $icons "apple-touch-icon-167.png") 167 167
Save-Resized $Base (Join-Path $icons "apple-touch-icon-152.png") 152 152
Save-Resized $Base (Join-Path $icons "apple-touch-icon-120.png") 120 120

# Logo rounded untuk splash
$logo = ".builder/pwa/splash-logo.png"
New-RoundedLogo $Base 512 $logo
Copy-Item (Join-Path $icons "Icon-512.png") "docs/screenshots/ikon-pwa.png" -Force

# Splash screen iPhone (portrait): lebar x tinggi piksel
$sizes = @(
  @(1320, 2868), @(1206, 2622), @(1290, 2796), @(1179, 2556),
  @(1284, 2778), @(1170, 2532), @(1125, 2436), @(1242, 2688),
  @(828, 1792), @(1242, 2208), @(750, 1334)
)
foreach ($s in $sizes) {
  $w = [int]$s[0]; $h = [int]$s[1]
  New-Splash $logo (Join-Path $splash "apple-splash-$w-$h.png") $w $h
}

$all = Get-ChildItem $icons, $splash -File
Write-Output ("OK: {0} file ikon/splash, total {1} KB" -f $all.Count, [math]::Round(($all | Measure-Object Length -Sum).Sum / 1KB))
$all | Select-Object Name, @{n = 'KB'; e = { [math]::Round($_.Length / 1KB, 1) } } | Format-Table -AutoSize
