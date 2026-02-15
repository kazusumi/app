param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$ZipPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

try {
    $resolvedZip = (Resolve-Path -LiteralPath $ZipPath).Path
} catch {
    Write-Host "ZIP file not found: $ZipPath"
    exit 1
}

if ([System.IO.Path]::GetExtension($resolvedZip).ToLowerInvariant() -ne ".zip") {
    Write-Host "Not a .zip file: $resolvedZip"
    exit 1
}

$baseDir = Split-Path -Parent $resolvedZip
$baseName = [System.IO.Path]::GetFileNameWithoutExtension($resolvedZip)
$targetDir = Join-Path $baseDir $baseName

if (Test-Path -LiteralPath $targetDir) {
    $index = 1
    do {
        $candidate = Join-Path $baseDir ("{0} ({1})" -f $baseName, $index)
        $index++
    } while (Test-Path -LiteralPath $candidate)
    $targetDir = $candidate
}

New-Item -ItemType Directory -Path $targetDir | Out-Null
Expand-Archive -LiteralPath $resolvedZip -DestinationPath $targetDir -Force

Write-Host "Extracted:"
Write-Host "  $resolvedZip"
Write-Host "to"
Write-Host "  $targetDir"
