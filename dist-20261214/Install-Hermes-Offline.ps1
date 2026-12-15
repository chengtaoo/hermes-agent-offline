[CmdletBinding()]
param(
    [string]$PackageRoot = (Split-Path -Parent $MyInvocation.MyCommand.Path),
    [switch]$Uninstall
)
$ErrorActionPreference = 'Stop'
$PackageRoot = [IO.Path]::GetFullPath($PackageRoot)
$metadataPath = Join-Path $PackageRoot 'package.json'
if (-not (Test-Path -LiteralPath $metadataPath)) { throw "package.json not found under $PackageRoot" }
$metadata = Get-Content -LiteralPath $metadataPath -Raw -Encoding UTF8 | ConvertFrom-Json
$msix = $null
$temporaryMsix = $false
if ($metadata.packageFile) {
    $candidate = Join-Path $PackageRoot $metadata.packageFile
    if (Test-Path -LiteralPath $candidate -PathType Leaf) { $msix = $candidate }
}
if (-not $msix -and $metadata.parts) {
    $msix = Join-Path ([IO.Path]::GetTempPath()) ('HermesBundled-' + $metadata.release + '.msix')
    $temporaryMsix = $true
    $stream = [IO.File]::Open($msix, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        foreach ($part in $metadata.parts) {
            $partPath = Join-Path $PackageRoot $part.name
            if (-not (Test-Path -LiteralPath $partPath -PathType Leaf)) { throw "Missing package part: $($part.name)" }
            $partHash = (Get-FileHash -LiteralPath $partPath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($partHash -ne $part.sha256) { throw "Package part SHA256 mismatch: $($part.name)" }
            $input = [IO.File]::OpenRead($partPath)
            try { $input.CopyTo($stream) } finally { $input.Dispose() }
        }
    } finally { $stream.Dispose() }
}
if (-not $msix -or -not (Test-Path -LiteralPath $msix -PathType Leaf)) { throw 'The bundled MSIX or its package parts are missing.' }
if ($Uninstall) {
    $installed = @(Get-AppxPackage -Name $metadata.identityName -ErrorAction SilentlyContinue)
    if ($installed.Count) { $installed | Remove-AppxPackage }
    Write-Host "Removed $($metadata.identityName) for the current Windows user."
    exit 0
}
$actual = (Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $metadata.sha256) { throw "MSIX SHA256 mismatch. Expected $($metadata.sha256), got $actual." }
$arch = (Get-CimInstance Win32_OperatingSystem).OSArchitecture
if ($arch -notmatch '64') { throw 'This package targets Windows x64.' }
$build = [Environment]::OSVersion.Version
if ($build.Build -lt 22000) { throw 'This package requires Windows 11.' }
$before = @(Get-AppxPackage -Name $metadata.identityName -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Version)
Add-AppxPackage -Path $msix -ForceApplicationShutdown -ErrorAction Stop
$after = @(Get-AppxPackage -Name $metadata.identityName -ErrorAction SilentlyContinue)
if (-not $after) { throw 'Windows did not register the Hermes MSIX after installation.' }
Write-Host "Hermes Agent $($after[0].Version) installed for the current Windows user."
Write-Host 'The Start menu entry is registered by Windows App Installer.'
if ($before) { Write-Host "Previous package version: $($before -join ', ')" }
if ($temporaryMsix) { Remove-Item -LiteralPath $msix -Force -ErrorAction SilentlyContinue }
