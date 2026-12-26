$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$version = '3.0'
$skinRoot = Join-Path $PSScriptRoot 'PortraitEQ'
$layoutFile = Join-Path $PSScriptRoot 'Layouts/PortraitEQ/Rainmeter.ini'
$outputDirectory = Join-Path $PSScriptRoot 'dist'
$outputFile = Join-Path $outputDirectory "PortraitEQ_$version.rmskin"
New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

$temporaryFile = Join-Path $outputDirectory ([Guid]::NewGuid().ToString() + '.tmp')
$options = @"
[rmskin]
Name=PortraitEQ
Author=PortraitEQ
Version=$version
MinimumRainmeter=4.5.28
VariableFiles=PortraitEQ\@Resources\Variables.inc
"@

try {
    $package = [IO.Compression.ZipFile]::Open($temporaryFile, 'Create')
    try {
        $entry = $package.CreateEntry('RMSKIN.ini')
        $writer = [IO.StreamWriter]::new($entry.Open(), [Text.Encoding]::Unicode)
        try { $writer.WriteLine($options) } finally { $writer.Dispose() }

        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $package, $layoutFile, 'Layouts/PortraitEQ/Rainmeter.ini') | Out-Null

        foreach ($file in Get-ChildItem -LiteralPath $skinRoot -Recurse -File) {
            $relativePath = $file.FullName.Substring($skinRoot.Length + 1).Replace('\', '/')
            if ($relativePath -match '^@Resources/(?:nowplaying\.txt|telemetry\.txt|weather\.txt|[^/]+\.tmp|cover_(?:circle|round)_[01]\.png)$') {
                continue
            }
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $package, $file.FullName, "Skins/PortraitEQ/$relativePath") | Out-Null
        }
    } finally { $package.Dispose() }

    # Rainmeter's package footer contains the ZIP size, a flags byte, and a null-terminated signature.
    $stream = [IO.File]::Open($temporaryFile, 'Append')
    $footer = [IO.BinaryWriter]::new($stream)
    try {
        $footer.Write([long]$stream.Length)
        $footer.Write([byte]0)
        $footer.Write([Text.Encoding]::ASCII.GetBytes("RMSKIN`0"))
    } finally { $footer.Dispose() }

    Move-Item -LiteralPath $temporaryFile -Destination $outputFile -Force
    Get-Item -LiteralPath $outputFile
} finally {
    if (Test-Path -LiteralPath $temporaryFile) { Remove-Item -LiteralPath $temporaryFile }
}
