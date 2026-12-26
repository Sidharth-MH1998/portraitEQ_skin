# ============================================================================
# PortraitEQ Suite - Weather & AQI Daemon (Open-Meteo + Windows Auto-Location)
# Uses Windows Location Service when WeatherAutoLocation=1 (works even on VPN!),
# falling back to WeatherCity / WeatherLat / WeatherLon in Variables.inc.
# Exits automatically if Rainmeter closes.
# ============================================================================
param([string]$ResDir = "$PSScriptRoot")
$ErrorActionPreference = "SilentlyContinue"

$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\PortraitEQ_WeatherDaemon_v2", [ref]$createdNew)
if (-not $createdNew) { exit 0 }

Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
})[0]
function Await($WinRtTask, $ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(6000) | Out-Null
    if ($netTask.IsCompleted -and -not $netTask.IsFaulted) { return $netTask.Result }
    return $null
}
[Windows.Devices.Geolocation.Geolocator,Windows.Devices.Geolocation,ContentType=WindowsRuntime] | Out-Null
[Windows.Devices.Geolocation.Geoposition,Windows.Devices.Geolocation,ContentType=WindowsRuntime] | Out-Null

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$outFile  = Join-Path $ResDir "weather.txt"
$tmpFile  = Join-Path $ResDir "weather.tmp"
$varsFile = Join-Path $ResDir "Variables.inc"

function Read-Var([string]$key, [string]$defaultVal) {
    if (Test-Path $varsFile) {
        $m = Select-String -Path $varsFile -Pattern "^\s*$key\s*=\s*(.+)$" | Select-Object -First 1
        if ($m) { return $m.Matches[0].Groups[1].Value.Trim() }
    }
    return $defaultVal
}

function Get-AutoLocation {
    try {
        $loc = New-Object Windows.Devices.Geolocation.Geolocator
        $pos = Await ($loc.GetGeopositionAsync()) ([Windows.Devices.Geolocation.Geoposition])
        if ($pos) {
            $lat = [Math]::Round($pos.Coordinate.Point.Position.Latitude, 4)
            $lon = [Math]::Round($pos.Coordinate.Point.Position.Longitude, 4)
            $city = ""
            try {
                $rev = Invoke-RestMethod -Uri "https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=10" -Headers @{ "User-Agent"="PortraitEQ-Rainmeter/2.0" } -TimeoutSec 6
                $city = if ($rev.address.city) { $rev.address.city } elseif ($rev.address.town) { $rev.address.town } elseif ($rev.address.village) { $rev.address.village } else { $rev.address.state }
            } catch {}
            return @{ lat="$lat"; lon="$lon"; city=$city }
        }
    } catch {}
    return $null
}

function Wind-Dir([double]$deg) {
    $dirs = @("N","NE","E","SE","S","SW","W","NW")
    $idx = [int]([Math]::Round($deg / 45.0)) % 8
    return $dirs[$idx]
}

function Wmo-Info([int]$code, [int]$isDay) {
    switch ($code) {
        0  { return @{ text="Clear Sky";      short="CLEAR";  anim=$(if ($isDay -eq 1) {"clear_day"} else {"clear_night"}) } }
        1  { return @{ text="Mostly Clear";   short="CLEAR";  anim=$(if ($isDay -eq 1) {"clear_day"} else {"clear_night"}) } }
        2  { return @{ text="Partly Cloudy";  short="CLOUDY"; anim="cloudy" } }
        3  { return @{ text="Overcast";       short="CLOUDY"; anim="cloudy" } }
        { $_ -in 45,48 } { return @{ text="Foggy"; short="FOG"; anim="fog" } }
        { $_ -in 51,53,55,56,57 } { return @{ text="Drizzle"; short="DRIZZLE"; anim="rain" } }
        { $_ -in 61,63,65,66,67,80,81,82 } { return @{ text="Rain"; short="RAIN"; anim="rain" } }
        { $_ -in 71,73,75,77,85,86 } { return @{ text="Snow"; short="SNOW"; anim="snow" } }
        { $_ -in 95,96,99 } { return @{ text="Thunderstorm"; short="STORM"; anim="storm" } }
        default { return @{ text="Cloudy"; short="CLOUDY"; anim="cloudy" } }
    }
}

function Aqi-Label([int]$eu) {
    if ($eu -le 20) { return @{ label="Good";      color="52,211,153" } }
    if ($eu -le 40) { return @{ label="Fair";      color="163,230,53" } }
    if ($eu -le 60) { return @{ label="Moderate";  color="251,191,36" } }
    if ($eu -le 80) { return @{ label="Poor";      color="251,146,60" } }
    return @{ label="Very Poor"; color="248,113,113" }
}

$lastFetch = [DateTime]::MinValue

while ($true) {
    if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { break }

    $now = [DateTime]::UtcNow
    if (($now - $lastFetch).TotalMinutes -ge 10 -or -not (Test-Path $outFile)) {
        $autoLoc = Read-Var "WeatherAutoLocation" "1"
        $city = Read-Var "WeatherCity" "Berlin"
        $lat  = Read-Var "WeatherLat"  "52.5200"
        $lon  = Read-Var "WeatherLon"  "13.4050"
        $overrideAnim = (Read-Var "WeatherAnimOverride" "auto").ToLower()

        if ($autoLoc -eq "1") {
            $detected = Get-AutoLocation
            if ($detected) {
                $lat = $detected.lat
                $lon = $detected.lon
                if ($detected.city) { $city = $detected.city }
            }
        }

        try {
            $wUrl = "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,wind_speed_10m,wind_direction_10m&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto&forecast_days=7"
            $aUrl = "https://air-quality-api.open-meteo.com/v1/air-quality?latitude=$lat&longitude=$lon&current=european_aqi,us_aqi,pm2_5&timezone=auto"
            $w = Invoke-RestMethod -Uri $wUrl -TimeoutSec 10
            $aq = Invoke-RestMethod -Uri $aUrl -TimeoutSec 10

            $temp  = [int][Math]::Round($w.current.temperature_2m)
            $feels = [int][Math]::Round($w.current.apparent_temperature)
            $hum   = [int][Math]::Round($w.current.relative_humidity_2m)
            $wind  = [int][Math]::Round($w.current.wind_speed_10m)
            $wdir  = Wind-Dir $w.current.wind_direction_10m
            $isDay = [int]$w.current.is_day
            $wmo   = Wmo-Info ([int]$w.current.weather_code) $isDay
            $anim  = if ($overrideAnim -and $overrideAnim -ne "auto") { $overrideAnim } else { $wmo.anim }

            $aqiVal = if ($null -ne $aq.current.european_aqi) { [int][Math]::Round($aq.current.european_aqi) } else { 0 }
            $pm25   = if ($null -ne $aq.current.pm2_5) { [Math]::Round($aq.current.pm2_5, 1) } else { 0 }
            $aqiInfo = Aqi-Label $aqiVal

            $sb = New-Object System.Text.StringBuilder
            [void]$sb.AppendLine("<city>$($city.ToUpper())</city>")
            [void]$sb.AppendLine("<temp>$temp</temp>")
            [void]$sb.AppendLine("<feels>$feels</feels>")
            [void]$sb.AppendLine("<cond>$($wmo.text)</cond>")
            [void]$sb.AppendLine("<anim>$anim</anim>")
            [void]$sb.AppendLine("<wind>$wind km/h $wdir</wind>")
            [void]$sb.AppendLine("<hum>$hum%</hum>")
            [void]$sb.AppendLine("<aqi>$aqiVal</aqi>")
            [void]$sb.AppendLine("<aqilbl>$($aqiInfo.label)</aqilbl>")
            [void]$sb.AppendLine("<aqicol>$($aqiInfo.color)</aqicol>")
            [void]$sb.AppendLine("<pm25>$pm25</pm25>")

            for ($i = 0; $i -lt 7; $i++) {
                $dt = [DateTime]::Parse($w.daily.time[$i])
                $dayName = if ($i -eq 0) { "TODAY" } else { $dt.ToString("ddd").ToUpper() }
                $dInfo = Wmo-Info ([int]$w.daily.weather_code[$i]) 1
                $hi = [int][Math]::Round($w.daily.temperature_2m_max[$i])
                $lo = [int][Math]::Round($w.daily.temperature_2m_min[$i])
                $rain = if ($null -ne $w.daily.precipitation_probability_max[$i]) { [int]$w.daily.precipitation_probability_max[$i] } else { 0 }
                [void]$sb.AppendLine("<d${i}n>$dayName</d${i}n><d${i}c>$($dInfo.short)</d${i}c><d${i}h>$hi</d${i}h><d${i}l>$lo</d${i}l><d${i}r>$rain%</d${i}r>")
            }

            [System.IO.File]::WriteAllText($tmpFile, $sb.ToString(), $utf8NoBom)
            Move-Item -Path $tmpFile -Destination $outFile -Force
            $lastFetch = $now
        } catch {
            $lastFetch = $now.AddMinutes(-9)
        }
    }

    Start-Sleep -Seconds 5
}

$mutex.ReleaseMutex()
$mutex.Dispose()
