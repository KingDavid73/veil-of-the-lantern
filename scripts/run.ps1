param([ValidateSet("MAP01","MAP02","MAP03","MAP04","CMP01","CMP02","CMP03","CMP04","CMP05","CMP06","CMP07","CMP08","CMP09","CMP10","CMP11","CMP12","CMP13","CMP14","CMP15","CMP16","CMP17","CMP18","CMP19","CMP20","CMP21","CMP22")][string]$Map = "CMP01")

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

$package = (Get-ChildItem (Join-Path $root "dist") -Filter "veil-of-the-lantern*.ipk3" |
	Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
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
	"3" = "slot 3"
	"4" = "slot 4"
	"5" = "slot 5"
	"6" = "slot 6"
	mouse1 = "+attack"
	mouse2 = "+altattack"
	tab = "togglemap"
}

foreach ($binding in $bindings.GetEnumerator()) {
	$lines = @(Set-IniValue -Lines $lines -Section "VeilLantern.Bindings" -Key $binding.Key -Value $binding.Value)
}

Set-Content -LiteralPath $config -Value $lines
$arguments = '-iwad "{0}" -savedir "{1}" -config "{2}" +map {3}' -f $package, $savedir, $config, $Map

# Direct playtest starts inherit earlier chapters, never the current puzzle.
if ($Map.StartsWith("CMP")) {
    $stage = [int]$Map.Substring(3)
    if ($stage -ge 4) { $arguments += ' +give SluiceKey' }
    if ($stage -ge 5) { $arguments += ' +give MillRestored +give WitnessLantern' }
    if ($stage -ge 6) { $arguments += ' +give GroveStill' }
    if ($stage -ge 9) { $arguments += ' +give DockReady +give OarMount' }
    if ($stage -ge 10) { $arguments += ' +give ClampFree +give FerryHome +give TideBell' }
    if ($stage -ge 14) { $arguments += ' +give StormStill +give GroundRod +give GunQuiet +give GuardQuiet' }
    if ($stage -ge 16) { $arguments += ' +give StreetWet +give EmberVessel' }
    if ($stage -ge 17) { $arguments += ' +give ConvoySafe +give RampFixed +give CoverFixed' }
    if ($stage -ge 19) { $arguments += ' +give TraySeen' }
    if ($stage -ge 20) { $arguments += ' +give TrayFree +give ShelterPattern' }
    if ($stage -ge 21) { $arguments += ' +give OathEnded' }
}
Start-Process -FilePath $gzdoom -ArgumentList $arguments -WindowStyle Normal
