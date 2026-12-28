$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$src = Join-Path $root "src"
$dist = Join-Path $root "dist"
$package = Join-Path $dist "veil-of-the-lantern.ipk3"

node (Join-Path $PSScriptRoot "generate-assets.mjs")
if ($LASTEXITCODE) { throw "Asset generation failed" }
node (Join-Path $PSScriptRoot "bestiary.mjs")
if ($LASTEXITCODE) { throw "Sprite extraction failed" }
& (Join-Path $PSScriptRoot "generate-menu-text.ps1")

New-Item -ItemType Directory -Force -Path $dist | Out-Null
if (Test-Path -LiteralPath $package) {
	try {
		Remove-Item -LiteralPath $package -Force
	}
	catch [System.IO.IOException] {
		$package = Join-Path $dist "veil-of-the-lantern-preview.ipk3"
		$index = 1
		while (Test-Path -LiteralPath $package) {
			try {
				Remove-Item -LiteralPath $package -ErrorAction Stop
			}
			catch [System.IO.IOException] {
				$package = Join-Path $dist "veil-of-the-lantern-preview-$index.ipk3"
				$index++
			}
		}
		Write-Warning "Main package in use. Building $package"
	}
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::Open(
	$package,
	[System.IO.Compression.ZipArchiveMode]::Create
)
$srcPrefix = $src.TrimEnd("\", "/") + [System.IO.Path]::DirectorySeparatorChar

try {
    Get-ChildItem -LiteralPath "$root/build/painted/sprites" -Filter '*.png' | ForEach-Object {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip, $_.FullName, "sprites/" + $_.Name,
            [System.IO.Compression.CompressionLevel]::NoCompression
        ) | Out-Null
    }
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
