[CmdletBinding()]
param(
    [string]$Package,
    [string]$Output='qa/shore/release',
    [switch]$Render,
    [switch]$OnlyRender
)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root
$outputPath=(New-Item -ItemType Directory -Force -Path $Output).FullName
$buildPath=(Resolve-Path -LiteralPath 'build/windows').Path
$target=$buildPath
if($Package){
    $target=Join-Path $outputPath 'standalone'
    if(Test-Path -LiteralPath $target){
        throw 'The unpack directory already exists. Use -Output with a fresh folder.'
    }
    Expand-Archive -LiteralPath $Package -DestinationPath $target
    foreach($item in (Get-ChildItem -LiteralPath $buildPath -Recurse -File)){
        $part=$item.FullName.Substring($buildPath.Length+1)
        if($part -notin @('UNDERTOW.exe','UNDERTOW.pck','PLAY.txt') -and -not $part.StartsWith('licenses\')){continue}
        $to=Join-Path $target $part
        if((Get-FileHash -LiteralPath $item.FullName).Hash -ne (Get-FileHash -LiteralPath $to).Hash){throw "Archive mismatch in $part"}
    }
}
$exe=Join-Path $target 'UNDERTOW.exe'
function Start-UndertowCheck {
    param([string]$Label,[string[]]$GameArgs,[string[]]$DisplayArgs,[string]$Expected)
    $logPath=Join-Path $outputPath "$Label.log"
    $argList=@('--log-file',('"' + $logPath + '"'),'--audio-driver','Dummy')
    $argList+=$DisplayArgs
    $argList+=@('--',('"dir='+$outputPath+'"'))
    $argList+=$GameArgs
    $job=Start-Process -FilePath $exe -WorkingDirectory $target -WindowStyle Hidden -ArgumentList $argList -PassThru
    return [PSCustomObject]@{ Process=$job; Log=$logPath; Marker=$Expected; Name=$Label }
}
function Wait-UndertowCheck {
    param([object]$Check)
    $p=$Check.Process
    if(-not $p.WaitForExit(240000)){
        $p.Kill()
        throw "Timed out in $($Check.Name)"
    }
    $log=Get-Content -LiteralPath $Check.Log -Raw -Encoding utf8
    $ok=$p.ExitCode -eq 0 -and $log -match $Check.Marker -and $log -cnotmatch 'ERROR:|SCRIPT ERROR|SHADER ERROR|WARNING:|STALLED|TIMEOUT|DEFEAT|^FAIL '
    if(-not $ok){
        Get-Content -LiteralPath $Check.Log -Tail 14
        throw "Failed $($Check.Name) with code $($p.ExitCode), see $($Check.Log)"
    }
    Write-Output ("{0} PASS" -f $Check.Name)
    Get-Content -LiteralPath $Check.Log -Encoding utf8 | Select-String 'STORY CLEAR|AUDIT |SURVIVAL PASS|PERF |GPU ms'
}
if(-not $OnlyRender){
    $display=@('--headless','--fixed-fps','90','--quit-after','29900')
    $cases=@(
        @('audit','audit','AUDIT 66 errors=0'),
        @('campaign','verify','secret=false'),
        @('secret','verify collect reverse moderate seed=163','secret=true'),
        @('endless','verify survival','SURVIVAL PASS rounds=6'),
        @('story','verify easy drift reverse seed=409','secret=false'),
        @('standard','verify drift seed=192','secret=false'),
        @('storm','verify hard drift seed=337','secret=false'),
        @('storm-secret','verify hard collect reverse seed=7','secret=true')
    )
    $pending=@()
    foreach($case in $cases){
        $pending+=Start-UndertowCheck $case[0] ($case[1].Split(' ')) $display $case[2]
        if($pending.Count -ge 4){
            foreach($item in $pending){Wait-UndertowCheck $item}
            $pending=@()
        }
    }
    foreach($item in $pending){Wait-UndertowCheck $item}
    # These three laps share one scratch profile, so run them serially.
    Wait-UndertowCheck (Start-UndertowCheck 'no-dash' @('verify','night','clean') $display 'NIGHT 6 errors=0')
    Wait-UndertowCheck (Start-UndertowCheck 'sprint' @('verify','night','boost') $display 'NIGHT 6 errors=0')
    Wait-UndertowCheck (Start-UndertowCheck 'night' @('verify','night') $display 'NIGHT 16 errors=0')
}
if($Render -or $OnlyRender){
    $display=@('--resolution','1920x1080','--position','-2350,30','--quit-after','19000')
    Wait-UndertowCheck (Start-UndertowCheck 'tour' @('tour') ($display+@('--fixed-fps','60')) 'CAPTURE success .* 0')
    Wait-UndertowCheck (Start-UndertowCheck 'epilogue' @('tour','epilogue') ($display+@('--fixed-fps','60')) 'CAPTURE arrival .* 0')
    Wait-UndertowCheck (Start-UndertowCheck 'night-tour' @('tour','night') ($display+@('--fixed-fps','60')) 'NIGHT 6 errors=0')
    Wait-UndertowCheck (Start-UndertowCheck 'breach' @('tour','breach') ($display+@('--fixed-fps','60')) 'PASSAGE true active=false')
    Wait-UndertowCheck (Start-UndertowCheck 'echo' @('tour','echo') ($display+@('--fixed-fps','60')) 'ECHO hits=')
    Wait-UndertowCheck (Start-UndertowCheck 'perf' @('benchmark') $display 'PERF 4')
    Wait-UndertowCheck (Start-UndertowCheck 'night-perf' @('benchmark','night','boost') $display 'NIGHT PERF samples=')
}
