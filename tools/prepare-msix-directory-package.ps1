param(
    [Parameter(Mandatory=$true)][string]$PackagePath,
    [Parameter(Mandatory=$true)][string]$ReleaseDirectory,
    [Parameter(Mandatory=$true)][string]$ReleaseTag,
    [Parameter(Mandatory=$true)][string]$Commit,
    [string]$IdentityName = 'NousResearch.HermesBundled',
    [string]$Architecture = 'x64',
    [int]$MinWindowsBuild = 22621
)
$ErrorActionPreference = 'Stop'
$msix = [IO.Path]::GetFullPath($PackagePath)
$release = [IO.Path]::GetFullPath($ReleaseDirectory)
$payload = Join-Path $release 'payload'
New-Item -ItemType Directory -Force $payload | Out-Null
$partSize = 95MB
$source = [IO.File]::OpenRead($msix)
$parts = @()
$index = 0
try {
    while ($source.Position -lt $source.Length) {
        $name = ('payload/part-{0:D2}.msix.part' -f $index)
        $path = Join-Path $release $name.Replace('/','\')
        $output = [IO.File]::Open($path, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None)
        try {
            $remaining = [Math]::Min([int64]$partSize, $source.Length - $source.Position)
            $buffer = New-Object byte[] (4MB)
            while ($remaining -gt 0) {
                $read = $source.Read($buffer, 0, [Math]::Min($buffer.Length, $remaining))
                if ($read -le 0) { throw 'Unexpected end of MSIX while splitting.' }
                $output.Write($buffer, 0, $read)
                $remaining -= $read
            }
        } finally { $output.Dispose() }
        $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
        $parts += [ordered]@{ name=$name; bytes=(Get-Item $path).Length; sha256=$hash }
        $index++
    }
} finally { $source.Dispose() }
$fullHash = (Get-FileHash -LiteralPath $msix -Algorithm SHA256).Hash.ToLowerInvariant()
$metadata = [ordered]@{
    schema=1; product='Hermes Agent'; release=$ReleaseTag; commit=$Commit;
    architecture=$Architecture; minWindowsBuild=$MinWindowsBuild; identityName=$IdentityName;
    packageFile=$null; bytes=(Get-Item $msix).Length; sha256=$fullHash; parts=$parts
}
$metadata | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $release 'package.json') -Encoding UTF8
Write-Output ($metadata | ConvertTo-Json -Depth 5)
