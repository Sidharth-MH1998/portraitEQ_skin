# ============================================================================
# PortraitEQ Suite - PC Telemetry Daemon (GPU % / Temp / VRAM + CPU Temp)
# Uses nvidia-smi for NVIDIA GPUs and LibreHardwareMonitor/OpenHardwareMonitor/ACPI for CPU Temp.
# Exits automatically if Rainmeter closes.
# ============================================================================
param([string]$ResDir = "$PSScriptRoot")
$ErrorActionPreference = "SilentlyContinue"

$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\PortraitEQ_TelemetryDaemon_v1", [ref]$createdNew)
if (-not $createdNew) { exit 0 }

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$outFile = Join-Path $ResDir "telemetry.txt"
$tmpFile = Join-Path $ResDir "telemetry.tmp"

$nvsmi = (Get-Command nvidia-smi -ErrorAction SilentlyContinue).Source

while ($true) {
    if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { break }

    $gpuUtil = 0
    $gpuTemp = "--"
    $vramUsedGB = "0.0"
    $vramTotGB  = "4.0"

    if ($nvsmi) {
        $line = & $nvsmi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>$null | Select-Object -First 1
        if ($line) {
            $parts = $line -split ","
            if ($parts.Count -ge 4) {
                $gpuUtil    = [int][Math]::Round([double]$parts[0].Trim())
                $gpuTemp    = "$([int][Math]::Round([double]$parts[1].Trim()))"
                $vramUsedGB = "{0:N1}" -f ([double]$parts[2].Trim() / 1024.0)
                $vramTotGB  = "{0:N1}" -f ([double]$parts[3].Trim() / 1024.0)
            }
        }
    }

    # Try LibreHardwareMonitor -> OpenHardwareMonitor -> ACPI for CPU temperature
    $cpuTemp = "--"
    foreach ($ns in @("root/LibreHardwareMonitor", "root/OpenHardwareMonitor")) {
        $s = Get-CimInstance -Namespace $ns -ClassName Sensor -ErrorAction SilentlyContinue |
             Where-Object { $_.SensorType -eq "Temperature" -and $_.Name -match "Core|Package|Tdie|Tctl|CPU" } |
             Select-Object -First 1
        if ($s -and $s.Value -gt 0) {
            $cpuTemp = "$([int][Math]::Round($s.Value))"
            break
        }
    }
    if ($cpuTemp -eq "--") {
        $tz = Get-CimInstance -Namespace root/WMI -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($tz -and $tz.CurrentTemperature -gt 2732) {
            $cpuTemp = "$([int][Math]::Round(($tz.CurrentTemperature - 2732) / 10.0))"
        }
    }

    $cpuTempStr = if ($cpuTemp -eq "--") { "6C / 12T" } else { "$cpuTemp°C" }
    $gpuTempStr = if ($gpuTemp -eq "--") { "--" } else { "$gpuTemp°C" }

    $payload = "<gpuutil>$gpuUtil</gpuutil>`n<gputemp>$gpuTempStr</gputemp>`n<vram>$vramUsedGB / $vramTotGB GB</vram>`n<cputemp>$cpuTempStr</cputemp>`n"
    [System.IO.File]::WriteAllText($tmpFile, $payload, $utf8NoBom)
    Move-Item -Path $tmpFile -Destination $outFile -Force

    Start-Sleep -Seconds 2
}

$mutex.ReleaseMutex()
$mutex.Dispose()
