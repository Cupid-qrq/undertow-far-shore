[CmdletBinding()]
param([string]$Name='mixproof')
$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$outputPath=(New-Item -Path "qa/shore/$Name" -ItemType Directory -Force).FullName
$encoder=if(Test-Path -LiteralPath '.tools/ffmpeg.exe'){(Resolve-Path -LiteralPath '.tools/ffmpeg.exe').Path}else{(Get-Command ffmpeg.exe -ErrorAction Stop).Source}
$movie=Join-Path $outputPath 'capture.avi'
$log=Join-Path $outputPath 'engine.log'
$step=(Resolve-Path 'dev/shore/listen.gd').Path
$params=@('--path','game','--log-file',('"' + $log + '"'),'--resolution','384x216','--position','-2600,0','--disable-vsync','--fixed-fps','60','--quit-after','3510','--write-movie',('"'+$movie+'"'),'--script',('"'+$step+'"'))
$job=Start-Process -FilePath '.tools/engine/Godot_v4.5.1-stable_win64.exe' -WindowStyle Hidden -ArgumentList $params -PassThru
$job.WaitForExit()
$contents=Get-Content -LiteralPath $log -Raw -Encoding utf8
if($job.ExitCode -ne 0 -or $contents -cmatch 'ERROR:|WARNING:|SCRIPT ERROR' -or $contents -notmatch 'LISTEN DONE'){throw "Invalid recording, see $log"}
& $encoder -hide_banner -loglevel error -y -i $movie -vn -ac 2 -ar 36000 (Join-Path $outputPath 'out.wav')
if($LASTEXITCODE -ne 0){throw "Audio extraction failed"}
python -X utf8 dev/shore/check_audio.py $outputPath
if($LASTEXITCODE -ne 0){throw "Audio analysis failed"}
