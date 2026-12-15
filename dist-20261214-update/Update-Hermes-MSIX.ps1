[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$PackagePath = '',
    [string]$PackageRoot = (Split-Path -Parent $MyInvocation.MyCommand.Path),
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$PackageRoot = [IO.Path]::GetFullPath($PackageRoot)
$metaFile = Join-Path $PackageRoot 'update.json'
if (-not (Test-Path -LiteralPath $metaFile)) { throw "update.json not found under $PackageRoot" }
$meta = Get-Content -LiteralPath $metaFile -Raw -Encoding UTF8 | ConvertFrom-Json
$installed = @(Get-AppxPackage -Name $meta.identityName -ErrorAction SilentlyContinue)
if (-not $installed) {
    $legacy = @(Get-ChildItem (Join-Path $env:ProgramFiles 'HermesOffline') -Filter 'offline-build.json' -Recurse -ErrorAction SilentlyContinue)
    if ($legacy) { throw 'A legacy Hermes Offline installation was found. This minimal updater only updates the same MSIX family; use the complete MSIX migration package once.' }
    throw "Target MSIX is not installed: $($meta.identityName)"
}
$current = $installed | Sort-Object Version -Descending | Select-Object -First 1
if ([version]$current.Version -ge [version]$meta.targetVersion) {
    Write-Host "Already current: $($current.Version)"
    exit 0
}
if (-not $PackagePath) { $PackagePath = Join-Path $PackageRoot $meta.packageFile }
if (-not (Test-Path -LiteralPath $PackagePath -PathType Leaf)) { throw "Target MSIX is missing. Supply -PackagePath from the internal update share." }
$hash = (Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($hash -ne $meta.sha256) { throw "Target MSIX SHA256 mismatch. Expected $($meta.sha256), got $hash." }
Write-Host "Installed: $($current.Version); target: $($meta.targetVersion)"
if ($CheckOnly) { Write-Host 'Preflight passed; no files were changed.'; exit 0 }
if ($PSCmdlet.ShouldProcess($PackagePath, 'Register MSIX update')) {
    Add-AppxPackage -Path $PackagePath -ForceApplicationShutdown -ErrorAction Stop
    $after = @(Get-AppxPackage -Name $meta.identityName -ErrorAction SilentlyContinue | Sort-Object Version -Descending)
    if (-not $after -or [version]$after[0].Version -lt [version]$meta.targetVersion) { throw 'Windows did not register the requested MSIX version.' }
    Write-Host "Updated to $($after[0].Version). User data was not modified."
}
