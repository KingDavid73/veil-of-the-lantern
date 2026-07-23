$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$gzdoom = Join-Path $root "tools\gzdoom-4-14-2\gzdoom.exe"
$package = Join-Path $root "dist\veil-of-the-lantern.ipk3"

if (!(Test-Path -LiteralPath $gzdoom)) {
	throw "GZDoom was not found at $gzdoom"
}

if (!(Test-Path -LiteralPath $package)) {
	& (Join-Path $PSScriptRoot "build.ps1")
}

$savedir = Join-Path $root "build\saves"
$config = Join-Path $root "build\gzdoom-test.ini"
New-Item -ItemType Directory -Force -Path $savedir | Out-Null

function Set-IniValue {
	param(
		[string[]]$Lines,
		[string]$Section,
		[string]$Key,
		[string]$Value
	)

	$sectionHeader = "[$Section]"
	$sectionIndex = [Array]::IndexOf($Lines, $sectionHeader)
	if ($sectionIndex -lt 0) {
		return @($Lines + "" + $sectionHeader + "$Key=$Value")
	}

	$nextSection = $Lines.Length
	for ($i = $sectionIndex + 1; $i -lt $Lines.Length; $i++) {
		if ($Lines[$i] -match '^\[.+\]$') {
			$nextSection = $i
			break
		}
	}

	for ($i = $sectionIndex + 1; $i -lt $nextSection; $i++) {
		if ($Lines[$i] -match ("^{0}=" -f [Regex]::Escape($Key))) {
			$Lines[$i] = "$Key=$Value"
			return $Lines
		}
	}

	if ($nextSection -ge $Lines.Length) {
		return @($Lines + "$Key=$Value")
	}

	return @($Lines[0..($nextSection - 1)] + "$Key=$Value" + $Lines[$nextSection..($Lines.Length - 1)])
}

if (!(Test-Path -LiteralPath $config)) {
	New-Item -ItemType File -Force -Path $config | Out-Null
}

$lines = @(Get-Content -LiteralPath $config)
$bindings = [ordered]@{
	w = "+forward"
	s = "+back"
	a = "+moveleft"
	d = "+moveright"
	space = "+jump"
	e = "+use"
	x = "crouch"
	shift = "+speed"
	"1" = "slot 1"
	"2" = "slot 2"
	mouse1 = "+attack"
	mouse2 = "+altattack"
	tab = "togglemap"
}

foreach ($binding in $bindings.GetEnumerator()) {
	$lines = @(Set-IniValue -Lines $lines -Section "VeilLantern.Bindings" -Key $binding.Key -Value $binding.Value)
}

Set-Content -LiteralPath $config -Value $lines
$arguments = '-iwad "{0}" -savedir "{1}" -config "{2}" +map MAP01' -f $package, $savedir, $config

Start-Process -FilePath $gzdoom -ArgumentList $arguments -WindowStyle Normal
