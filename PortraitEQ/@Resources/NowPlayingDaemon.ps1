# ============================================================================
# PortraitEQ - Windows GSMTC Now Playing Daemon
# Works with Spotify, Brave/YouTube Music, Chrome, Edge, Apple Music, VLC, etc.
# Runs silently with zero window flash and exits automatically when Rainmeter closes.
# ============================================================================
param(
    [string]$ResDir = "$PSScriptRoot"
)

$ErrorActionPreference = "SilentlyContinue"

# Single-instance mutex so multiple layouts/refreshes never spawn duplicate daemons
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\PortraitEQ_NowPlayingDaemon_v2", [ref]$createdNew)
if (-not $createdNew) {
    exit 0
}

Add-Type -AssemblyName System.Runtime.WindowsRuntime
Add-Type -AssemblyName System.Drawing

$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
})[0]
$asTaskGenericBool = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
})[0]

function Await($WinRtTask, $ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(3000) | Out-Null
    if ($netTask.IsCompleted -and -not $netTask.IsFaulted) {
        return $netTask.Result
    }
    return $null
}

$asStreamMethod = [System.IO.WindowsRuntimeStreamExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsStream' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IRandomAccessStream'
}

[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null
[Windows.Storage.Streams.IRandomAccessStreamWithContentType,Windows.Storage.Streams,ContentType=WindowsRuntime] | Out-Null

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$metaFile = Join-Path $ResDir "nowplaying.txt"
$metaTemp = Join-Path $ResDir "nowplaying.tmp"
$cmdFile  = Join-Path $ResDir "cmd.txt"

function Format-Time([double]$sec) {
    if ($sec -lt 0 -or [double]::IsNaN($sec)) { $sec = 0 }
    $ts = [TimeSpan]::FromSeconds([Math]::Floor($sec))
    if ($ts.TotalHours -ge 1) { return $ts.ToString("h\:mm\:ss") }
    return $ts.ToString("mm\:ss")
}

function Clean-Text([string]$s) {
    if ([string]::IsNullOrWhiteSpace($s)) { return "" }
    return ($s -replace "[\r\n\t]+", " ").Trim()
}

function Friendly-App([string]$id) {
    if ([string]::IsNullOrEmpty($id)) { return "MEDIA" }
    if ($id -match "Spotify") { return "SPOTIFY" }
    if ($id -match "Brave")   { return "BRAVE" }
    if ($id -match "Chrome")  { return "CHROME" }
    if ($id -match "Edge")    { return "EDGE" }
    if ($id -match "Firefox") { return "FIREFOX" }
    if ($id -match "Apple|iTunes") { return "APPLE MUSIC" }
    if ($id -match "VLC")     { return "VLC" }
    if ($id -match "TIDAL")   { return "TIDAL" }
    return "MEDIA"
}

function Make-FallbackCover([string]$circlePath, [string]$roundPath) {
    # Sleek minimal dark gradient vinyl disc placeholder
    foreach ($isCircle in @($true, $false)) {
        $size = 380
        $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $g.Clear([System.Drawing.Color]::Transparent)

        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        if ($isCircle) {
            $path.AddEllipse(2, 2, $size - 4, $size - 4)
        } else {
            $r = 44; $d = $r * 2
            $path.AddArc(2, 2, $d, $d, 180, 90)
            $path.AddArc($size - $d - 2, 2, $d, $d, 270, 90)
            $path.AddArc($size - $d - 2, $size - $d - 2, $d, $d, 0, 90)
            $path.AddArc(2, $size - $d - 2, $d, $d, 90, 90)
            $path.CloseFigure()
        }
        $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            (New-Object System.Drawing.Point(0, 0)),
            (New-Object System.Drawing.Point($size, $size)),
            [System.Drawing.Color]::FromArgb(255, 28, 32, 48),
            [System.Drawing.Color]::FromArgb(255, 16, 18, 28)
        )
        $g.FillPath($brush, $path)

        # Subtle vinyl grooves
        $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(28, 255, 255, 255), 1.5)
        foreach ($rad in @(150, 128, 106, 84)) {
            $off = ($size / 2) - $rad
            $g.DrawEllipse($pen, $off, $off, $rad * 2, $rad * 2)
        }
        # Center spindle circle
        $cBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, 168, 85, 247))
        $g.FillEllipse($cBrush, ($size/2 - 18), ($size/2 - 18), 36, 36)
        $innerBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 14, 16, 26))
        $g.FillEllipse($innerBrush, ($size/2 - 7), ($size/2 - 7), 14, 14)

        $target = if ($isCircle) { $circlePath } else { $roundPath }
        $bmp.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
        $cBrush.Dispose(); $innerBrush.Dispose(); $pen.Dispose(); $brush.Dispose(); $path.Dispose(); $g.Dispose(); $bmp.Dispose()
    }
}

function Save-MaskedCovers($srcImg, [string]$circlePath, [string]$roundPath) {
    $size = 380
    # Center-crop square source
    $minDim = [Math]::Min($srcImg.Width, $srcImg.Height)
    $sx = [int](($srcImg.Width - $minDim) / 2)
    $sy = [int](($srcImg.Height - $minDim) / 2)
    $srcRect = New-Object System.Drawing.Rectangle($sx, $sy, $minDim, $minDim)

    foreach ($isCircle in @($true, $false)) {
        $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.Clear([System.Drawing.Color]::Transparent)

        $path = New-Object System.Drawing.Drawing2D.GraphicsPath
        if ($isCircle) {
            $path.AddEllipse(2, 2, $size - 4, $size - 4)
        } else {
            $r = 44; $d = $r * 2
            $path.AddArc(2, 2, $d, $d, 180, 90)
            $path.AddArc($size - $d - 2, 2, $d, $d, 270, 90)
            $path.AddArc($size - $d - 2, $size - $d - 2, $d, $d, 0, 90)
            $path.AddArc(2, $size - $d - 2, $d, $d, 90, 90)
            $path.CloseFigure()
        }
        $g.SetClip($path)
        $dstRect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
        $g.DrawImage($srcImg, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        $g.ResetClip()

        # Subtle crisp glass edge highlight
        $borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(65, 255, 255, 255), 2.0)
        $g.DrawPath($borderPen, $path)

        $target = if ($isCircle) { $circlePath } else { $roundPath }
        $bmp.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
        $borderPen.Dispose(); $path.Dispose(); $g.Dispose(); $bmp.Dispose()
    }
}

# Create initial fallback covers
$fallbackC = Join-Path $ResDir "cover_fallback_circle.png"
$fallbackR = Join-Path $ResDir "cover_fallback_round.png"
Make-FallbackCover $fallbackC $fallbackR

$mgr = Await ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])

$lastKey = ""
$slot = 0
$curCircle = "cover_fallback_circle.png"
$curRound  = "cover_fallback_round.png"
$lastMetaTick = [DateTime]::MinValue

# Playback smooth estimation tracking
$lastReportedPos = 0.0
$lastReportedAt  = [DateTime]::UtcNow
$lastStatus = "Stopped"

while ($true) {
    # Auto-exit if Rainmeter is no longer running
    if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) {
        break
    }

    # 1. Process quick playback command from Rainmeter if present
    if (Test-Path $cmdFile) {
        $cmd = (Get-Content $cmdFile -Raw -ErrorAction SilentlyContinue)
        Remove-Item $cmdFile -Force -ErrorAction SilentlyContinue
        if ($cmd) {
            $cmd = $cmd.Trim().ToLower()
            $s = $mgr.GetCurrentSession()
            if ($s) {
                switch ($cmd) {
                    "toggle" { Await ($s.TryTogglePlayPauseAsync()) ([bool]) | Out-Null }
                    "next"   { Await ($s.TrySkipNextAsync()) ([bool]) | Out-Null }
                    "prev"   { Await ($s.TrySkipPreviousAsync()) ([bool]) | Out-Null }
                }
                $lastMetaTick = [DateTime]::MinValue # refresh immediately
            }
        }
    }

    # 2. Refresh GSMTC metadata every ~750ms
    $now = [DateTime]::UtcNow
    if (($now - $lastMetaTick).TotalMilliseconds -ge 750) {
        $lastMetaTick = $now
        $status = "Idle"
        $app = "MEDIA"
        $title = "Nothing Playing"
        $artist = "Start Spotify, YouTube Music, or any player"
        $album = ""
        $posSec = 0.0
        $durSec = 0.0
        $pct = 0.0
        $playIcon = "play"

        $sess = if ($mgr) { $mgr.GetCurrentSession() } else { $null }
        if ($sess) {
            $props = Await ($sess.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
            $info  = $sess.GetPlaybackInfo()
            $tl    = $sess.GetTimelineProperties()

            if ($info) {
                $status = "$($info.PlaybackStatus)"
                $playIcon = if ($status -eq "Playing") { "pause" } else { "play" }
            }
            $app = Friendly-App "$($sess.SourceAppUserModelId)"

            if ($props) {
                $t = Clean-Text $props.Title
                $a = Clean-Text $props.Artist
                $al = Clean-Text $props.AlbumTitle
                if ($t)  { $title = $t }
                if ($a)  { $artist = $a } else { $artist = $app }
                $album = $al
            }

            if ($tl) {
                $durSec = [Math]::Max(0, $tl.EndTime.TotalSeconds)
                $rawPos = [Math]::Max(0, $tl.Position.TotalSeconds)
                # Some apps (Spotify) update Position only on events; keep smooth elapsed time when Playing
                if ($status -eq "Playing") {
                    if ([Math]::Abs($rawPos - $lastReportedPos) -gt 0.2 -or $lastStatus -ne "Playing") {
                        $lastReportedPos = $rawPos
                        $lastReportedAt = $now
                    }
                    $posSec = $lastReportedPos + ($now - $lastReportedAt).TotalSeconds
                } else {
                    $lastReportedPos = $rawPos
                    $lastReportedAt = $now
                    $posSec = $rawPos
                }
                if ($durSec -gt 0 -and $posSec -gt $durSec) { $posSec = $durSec }
                if ($durSec -gt 0) { $pct = [Math]::Round(($posSec / $durSec) * 100.0, 2) }
            }
            $lastStatus = $status

            # Update album art ONLY when track actually changes
            $trackKey = "$title|$artist|$album"
            if ($trackKey -ne $lastKey) {
                $lastKey = $trackKey
                $saved = $false
                if ($props -and $props.Thumbnail) {
                    $stream = Await ($props.Thumbnail.OpenReadAsync()) ([Windows.Storage.Streams.IRandomAccessStreamWithContentType])
                    if ($stream) {
                        $netStream = $asStreamMethod.Invoke($null, @($stream))
                        if ($netStream) {
                            $srcImg = [System.Drawing.Image]::FromStream($netStream)
                            if ($srcImg) {
                                $nextSlot = 1 - $slot
                                $cName = "cover_circle_$nextSlot.png"
                                $rName = "cover_round_$nextSlot.png"
                                Save-MaskedCovers $srcImg (Join-Path $ResDir $cName) (Join-Path $ResDir $rName)
                                $slot = $nextSlot
                                $curCircle = $cName
                                $curRound  = $rName
                                $saved = $true
                                $srcImg.Dispose()
                            }
                            $netStream.Dispose()
                        }
                    }
                }
                if (-not $saved) {
                    $curCircle = "cover_fallback_circle.png"
                    $curRound  = "cover_fallback_round.png"
                }
            }
        } else {
            if ($lastKey -ne "__NONE__") {
                $lastKey = "__NONE__"
                $curCircle = "cover_fallback_circle.png"
                $curRound  = "cover_fallback_round.png"
            }
            $lastStatus = "Idle"
        }

        $posStr = Format-Time $posSec
        $durStr = Format-Time $durSec
        $payload = "<status>$status</status>`n<app>$app</app>`n<title>$title</title>`n<artist>$artist</artist>`n<album>$album</album>`n<pos>$posStr</pos>`n<dur>$durStr</dur>`n<pct>$pct</pct>`n<playicon>$playIcon</playicon>`n<coverc>$curCircle</coverc>`n<coverr>$curRound</coverr>`n"
        [System.IO.File]::WriteAllText($metaTemp, $payload, $utf8NoBom)
        Move-Item -Path $metaTemp -Destination $metaFile -Force
    }

    Start-Sleep -Milliseconds 150
}

$mutex.ReleaseMutex()
$mutex.Dispose()
