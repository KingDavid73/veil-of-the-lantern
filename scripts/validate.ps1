$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$gzdoom = Join-Path $root "tools\gzdoom-4-14-2\gzdoom.exe"
$package = Join-Path $root "dist\veil-of-the-lantern.ipk3"
$log = Join-Path $root "build\validate.log"

& (Join-Path $PSScriptRoot "build.ps1")
New-Item -ItemType Directory -Force -Path (Split-Path $log) | Out-Null
if (Test-Path -LiteralPath $log) {
	Remove-Item -LiteralPath $log -Force
}

& $gzdoom -iwad $package -savedir (Join-Path $root "build\saves") -config (Join-Path $root "build\gzdoom-test.ini") -nosound -nomusic +logfile $log +map MAP01 +quit

if (Test-Path -LiteralPath $log) {
	Get-Content -LiteralPath $log
}

