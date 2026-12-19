param(
    [string]$Engine = "",
    [switch]$Apply,
    [int]$First = 0,
    [int]$Last = 12
)
$ErrorActionPreference = "Stop"
$base = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$gallery = (New-Item -ItemType Directory -Force -Path (Join-Path $base 'qa/shore/postcards')).FullName
if (-not $Engine) { $Engine = Join-Path $base '.tools/engine/Godot_v4.5.1-stable_win64.exe' }
if (-not $Apply) {
    $argv = @('--path', ('"' + (Join-Path $base 'game') + '"'), '--disable-vsync', '--fixed-fps','60',
              '--resolution','2560x1440','--position','-4200,19','--audio-driver','Dummy','--log-file',
              ('"' + (Join-Path $gallery 'frames.log') + '"'),'--quit-after','3600',
              '--script','res://../dev/shore/postcards.gd','--',('"' + $gallery + '"'), $First, $Last)
    $job = Start-Process -FilePath $Engine -ArgumentList $argv -PassThru -WindowStyle Hidden
    $job.WaitForExit()
    if ($job.ExitCode) { throw "Postcard capture exited $($job.ExitCode)" }
    $lines=Get-Content -LiteralPath (Join-Path $gallery 'frames.log') -Encoding utf8
    if (($lines -match 'ERROR:|WARNING:') -or !($lines -match 'CARDS DONE')) { throw ($lines -join [Environment]::NewLine) }
    Write-Output "Captured $(($lines -match '^CARD ').Count) real frames"
} else {
    $picks = @(0,6,13,4,2,0,1,0,0,1,1,12,20)
    foreach ($i in $First..$Last) {
        $inputFile = Join-Path $gallery ("{0:00}.jpg" -f ($i*20+$picks[$i]))
        $target=Join-Path $base "game/shore/pictures/coast_$i.jpg"
        Copy-Item -LiteralPath $inputFile -Destination $target
    }
}
