$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$src = Join-Path $root "src"
$dist = Join-Path $root "dist"
$package = Join-Path $dist "veil-of-the-lantern.ipk3"

node (Join-Path $PSScriptRoot "generate-assets.mjs")
& (Join-Path $PSScriptRoot "generate-menu-text.ps1")

New-Item -ItemType Directory -Force -Path $dist | Out-Null
if (Test-Path -LiteralPath $package) {
	Remove-Item -LiteralPath $package -Force
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::Open(
	$package,
	[System.IO.Compression.ZipArchiveMode]::Create
)
$srcPrefix = $src.TrimEnd("\", "/") + [System.IO.Path]::DirectorySeparatorChar

try {
	Get-ChildItem -LiteralPath $src -Recurse -File | ForEach-Object {
		$relative = $_.FullName.Substring($srcPrefix.Length).Replace("\", "/")
		[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
			$zip,
			$_.FullName,
			$relative,
			[System.IO.Compression.CompressionLevel]::Optimal
		) | Out-Null
	}
}
finally {
	$zip.Dispose()
}

Write-Host "Built $package"
