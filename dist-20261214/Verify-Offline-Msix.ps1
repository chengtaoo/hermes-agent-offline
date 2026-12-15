$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$meta = Get-Content (Join-Path $root 'package.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($meta.parts) {
    foreach ($part in $meta.parts) {
        $file = Join-Path $root $part.name
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing $($part.name)" }
        $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($hash -ne $part.sha256) { throw "SHA256 mismatch: $($part.name)" }
        Write-Output "OK  $($part.name)"
    }
} else {
    $file = Join-Path $root $meta.packageFile
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw "Missing $($meta.packageFile)" }
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -ne $meta.sha256) { throw "SHA256 mismatch: $hash" }
    Write-Output "OK  $($meta.packageFile)"
}
Write-Output "Verified official bundled MSIX $($meta.release)."
