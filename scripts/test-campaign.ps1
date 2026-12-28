$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    & "$PSScriptRoot/build.ps1"
    node scripts/check-campaign.mjs
    if ($LASTEXITCODE) { throw "Map validation failed" }
    $pkg = (Get-ChildItem dist/veil-of-the-lantern*.ipk3 |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1).Name
    $test = "build/campaign-" + [guid]::NewGuid().ToString("N")
    New-Item -ItemType Directory -Path $test | Out-Null
    $argsList = "-iwad ./dist/$pkg -file ./scripts/playtest -noautoload -nosound -nojoy " +
        "-savedir ./$test -config ./$test/test.ini +i_pauseinbackground 0 +disableautosave 2 " +
        "+logfile ./$test/progression.log +map CMP01 +exec scripts/playtest.cfg"
    $game = Start-Process ./tools/gzdoom-4-14-2/gzdoom.exe -ArgumentList $argsList -WindowStyle Hidden -PassThru
    if (!$game.WaitForExit(240000)) {
        $game.Kill()
        throw "Campaign test timed out. See $test/progression.log"
    }
    $log = Get-Content "$test/progression.log" -Raw
    $steps = [regex]::Matches($log,'TEST (\d+) map (\d+) hp (\d+)')
    $maps = @($steps | ForEach-Object { $_.Groups[2].Value } | Sort-Object -Unique)
    if ($game.ExitCode -ne 0 -or $steps.Count -ne 57 -or $maps.Count -ne 22 -or
        $log -notmatch 'TEST COMPLETE' -or $log -match 'FAIL|VM execution aborted|Script error|Unknown texture') {
        throw "Campaign test failed. See $test/progression.log"
    }
    Write-Host "57 checkpoints passed across 22 maps. Log: $test/progression.log"
}
finally {
    Pop-Location
}
