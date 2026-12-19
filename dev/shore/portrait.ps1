[CmdletBinding()]
param([switch]$Apply,[switch]$Small)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location -LiteralPath $root
$folder=(New-Item -ItemType Directory -Force -Path 'qa/shore/plates').FullName
$log=Join-Path $folder 'render.log'
$params=@('--path','game','--log-file',('"'+$log+'"'),'--resolution','360x240','--position','-3360,13','--fixed-fps','60','--disable-vsync','--audio-driver','Dummy','--script','res://../dev/shore/portrait.gd','--',('"'+$folder+'"'))
if($Apply){$params+='apply'}
if($Small){$params+='small'}
$job=Start-Process -FilePath '.tools/engine/Godot_v4.5.1-stable_win64.exe' -ArgumentList $params -WindowStyle Hidden -PassThru
if(-not $job.WaitForExit(240000)){$job.Kill();throw 'Studio timeout'}
$lines=Get-Content -LiteralPath $log -Encoding utf8
if($job.ExitCode -or $lines -match 'ERROR:|WARNING:|BLANK ' -or -not ($lines -match 'PLATES DONE')){
    $lines|Select-Object -Last 14
    throw 'Studio failure'
}
$lines|Where-Object {$_ -match 'clip=true|PLATES DONE'}
