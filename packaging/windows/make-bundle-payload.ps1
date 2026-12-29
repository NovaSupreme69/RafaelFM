# Packs a folder's files into the uncompressed payload consumed by `rafaelfm-bundle` (crates/rf-launcher/src/bundle.rs).
# Usage: pwsh packaging/windows/make-bundle-payload.ps1 -Source stage\RafaelFM-Windows-x64 -Output bundle-payload.bin
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Output
)

$ErrorActionPreference = 'Stop'
$sourceDir = (Resolve-Path $Source).Path
$outputPath = [System.IO.Path]::GetFullPath($Output)
$outputDir = [System.IO.Path]::GetDirectoryName($outputPath)
if ($outputDir) { New-Item -ItemType Directory -Force $outputDir | Out-Null }

$stream = [System.IO.File]::Create($outputPath)
$writer = [System.IO.BinaryWriter]::new($stream)
try {
    Get-ChildItem -LiteralPath $sourceDir -File | Sort-Object Name | ForEach-Object {
        $name = [System.Text.Encoding]::UTF8.GetBytes($_.Name)
        $bytes = [System.IO.File]::ReadAllBytes($_.FullName)
        $writer.Write([uint32]$name.Length)
        $writer.Write($name)
        $writer.Write([uint64]$bytes.Length)
        $writer.Write($bytes)
    }
}
finally {
    $writer.Dispose()
    $stream.Dispose()
}
Write-Host "Wrote $outputPath ($((Get-Item $outputPath).Length) bytes)"
