# MmmDays: генератор иконок — знак «4 точки, отмеченный день» (розовая палитра).
# Запуск: powershell -NoProfile -ExecutionPolicy Bypass -File scripts/make-icons.ps1 [-Verify]
param([switch]$Verify)

Add-Type -AssemblyName System.Drawing

$root = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root 'public/icons'
New-Item -ItemType Directory -Force $outDir | Out-Null

$Bg     = [System.Drawing.Color]::FromArgb(232, 154, 164)  # #E89AA4 фон иконки (акцент промо-палитры)
$Quiet  = [System.Drawing.Color]::FromArgb(244, 198, 204)  # #F4C6CC тихие точки
$Marked = [System.Drawing.Color]::FromArgb(245, 246, 247)  # #F5F6F7 отмеченный день (почти белый)
$Accent = [System.Drawing.Color]::FromArgb(232, 154, 164)  # #E89AA4 — для Draw-Mark (favicon, не меняется)
$Light  = [System.Drawing.Color]::FromArgb(244, 198, 204)  # #F4C6CC — для Draw-Mark (favicon, не меняется)

function New-Canvas([int]$size) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([System.Drawing.Color]::Transparent)
  [pscustomobject]@{ Bmp = $bmp; G = $g; Size = $size }
}

function Save-Canvas($c, [string]$name) {
  $path = Join-Path $outDir $name
  $c.G.Dispose()
  $c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $c.Bmp.Dispose()
  Write-Host "  $name"
}

function Get-RoundedRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2.0 * $r
  $p.AddArc($x,       $y,       $d, $d, 180, 90)
  $p.AddArc($x + $w - $d, $y,       $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d,   0, 90)
  $p.AddArc($x,       $y + $h - $d, $d, $d,  90, 90)
  $p.CloseFigure()
  $p
}

function Draw-Dot($g, $brush, [float]$cx, [float]$cy, [float]$r) {
  $g.FillEllipse($brush, [float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r))
}

# Знак «4 точки»: сетка 2×2 по центру, отмеченный день — нижняя правая,
# крупнее остальных и почти белый. Геометрия из утверждённого SVG-макета
# MDAYS-1 (viewBox 512): центры сетки по осям 189.5 и 322.5, тихие точки
# r=33, отмеченная r=62; у обычных иконок фон — скруглённый квадрат rx=140
# (27% стороны), у maskable/apple фон на всю площадь — форму обрежет лаунчер.
function Draw-FourDots($c, [bool]$fullBleed) {
  $g = $c.G; $s = [float]$c.Size
  $bgBrush = New-Object System.Drawing.SolidBrush($Bg)
  if ($fullBleed) {
    $g.FillRectangle($bgBrush, 0.0, 0.0, $s, $s)
  } else {
    $path = Get-RoundedRectPath 0.0 0.0 $s $s ((140.0 / 512.0) * $s)
    $g.FillPath($bgBrush, $path)
    $path.Dispose()
  }
  $c1 = (189.5 / 512.0) * $s
  $c2 = (322.5 / 512.0) * $s
  $rQuiet = (33.0 / 512.0) * $s
  $rMark  = (62.0 / 512.0) * $s
  $quietB  = New-Object System.Drawing.SolidBrush($Quiet)
  $markedB = New-Object System.Drawing.SolidBrush($Marked)
  Draw-Dot $g $quietB $c1 $c1 $rQuiet
  Draw-Dot $g $quietB $c2 $c1 $rQuiet
  Draw-Dot $g $quietB $c1 $c2 $rQuiet
  Draw-Dot $g $markedB $c2 $c2 $rMark
  $quietB.Dispose(); $markedB.Dispose(); $bgBrush.Dispose()
}

# «Кружок в кружочке» — фирменный знак промо-героя (favicon).
function Draw-Mark($c) {
  $g = $c.G; $s = [float]$c.Size
  $accentB = New-Object System.Drawing.SolidBrush($Accent)
  $path = Get-RoundedRectPath 0.0 0.0 $s $s (0.25 * $s)
  $g.FillPath($accentB, $path)
  $path.Dispose()
  $lightB = New-Object System.Drawing.SolidBrush($Light)
  $d = 0.38 * $s
  $cx = 0.69 * $s; $cy = 0.72 * $s  # как .icon::after на промо
  $g.FillEllipse($lightB, [float]($cx - $d / 2), [float]($cy - $d / 2), [float]$d, [float]$d)
  $accentB.Dispose(); $lightB.Dispose()
}

Write-Host 'MmmDays icons:'
$c = New-Canvas 512; Draw-FourDots $c $false; Save-Canvas $c 'icon-512.png'
$c = New-Canvas 192; Draw-FourDots $c $false; Save-Canvas $c 'icon-192.png'
$c = New-Canvas 512; Draw-FourDots $c $true;  Save-Canvas $c 'maskable-512.png'
$c = New-Canvas 180; Draw-FourDots $c $true;  Save-Canvas $c 'apple-touch-icon.png'
$c = New-Canvas 32;  Draw-Mark $c;            Save-Canvas $c 'favicon-32.png'

if ($Verify) {
  # выборочная проверка цветов icon-512.png под новую геометрию (viewBox 512)
  $bmp = New-Object System.Drawing.Bitmap((Join-Path $outDir 'icon-512.png'))
  function Sample([string]$label, [int]$x, [int]$y) {
    $p = $bmp.GetPixel($x, $y)
    '{0,-13} ({1,3},{2,3}) -> #{3:X2}{4:X2}{5:X2} a={6}' -f $label, $x, $y, $p.R, $p.G, $p.B, $p.A
  }
  Sample 'corner'     4   4    # за скруглением — прозрачно
  Sample 'bg'         256 10   # фон #E89AA4
  Sample 'quiet(tl)'  190 190  # тихая точка #F4C6CC
  Sample 'quiet(bl)'  190 322  # тихая точка #F4C6CC
  Sample 'marked(br)' 322 322  # отмеченный день #F5F6F7
  $bmp.Dispose()
}
