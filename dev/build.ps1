[CmdletBinding()]
param([switch] $Bootstrap, [switch] $Archive)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root
$engine=Join-Path $root '.tools/engine/Godot_v4.5.1-stable_win64_console.exe'
$rc=Join-Path $root '.tools/rcedit.exe'
$release=Join-Path $root 'build/windows'
$reports=Join-Path $root 'build/logs'
$target=Join-Path $release 'UNDERTOW.exe'
if(Get-Process -Name 'UNDERTOW' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $target }){
    throw "The game is running from $release. Build into a separate source checkout or exit it first."
}
$rcDigest='3E7801DB1A5EDBEC91B49A24A094AAD776CB4515488EA5A4CA2289C400EADE2A'
function Assert-ReleaseDependency {
    param([string]$File,[string]$Expected)
    if((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $Expected){throw "Unexpected dependency hash for $File"}
}
if($Bootstrap){
    python dev/engine.py
    if($LASTEXITCODE -ne 0){throw 'Godot bootstrap failed'}
    if(-not (Test-Path -LiteralPath $rc)){
        $download=$rc+'.download'
        curl.exe -fsSL --connect-timeout 15 --max-time 215 --retry 4 'https://github.com/electron/rcedit/releases/download/v2.0.0/rcedit-x64.exe' -o $download
        if($LASTEXITCODE -ne 0){throw 'Unable to obtain rcedit'}
        Assert-ReleaseDependency $download $rcDigest
        Move-Item -LiteralPath $download -Destination $rc
    }
}
Assert-ReleaseDependency $rc $rcDigest
Assert-ReleaseDependency '.tools/templates/windows_release_x86_64.exe' '78CCC576E8F8BFFD7EF6AD6F36EBD72A41E609A1052225A55B3407C96EA84065'
# This is a project-local editor. Keep its preferences and import state away
# from any version of Godot the developer already uses on this PC.
$portable = Join-Path (Split-Path -Parent $engine) '_sc_'
if (-not (Test-Path -LiteralPath $portable)) {
    New-Item -ItemType File -Path $portable | Out-Null
}
New-Item -ItemType Directory -Path $release,$reports -Force | Out-Null
function Invoke-GameBuildStep {
    param([string]$Name,[string[]]$Options)
    $log=Join-Path $reports "$Name.log"
    $pattern='ERROR:|SCRIPT ERROR|SHADER ERROR'
    & $engine --headless --path game @Options *> $log
    $result=$LASTEXITCODE
    $issues=Select-String -LiteralPath $log -CaseSensitive -Pattern $pattern
    # A cold editor can stop partway through a parallel import. Retry once
    # only when no engine error was reported. Never retry an asset diagnostic.
    if($Name -eq 'import' -and $result -ne 0 -and -not $issues){
        $first=Join-Path $reports ("import-interrupted-{0}.log" -f [DateTime]::UtcNow.Ticks)
        Copy-Item -LiteralPath $log -Destination $first
        Write-Warning "Import exited with code $result. Saved $first. Retrying the import with verbose logging."
        & $engine --headless --verbose --path game @Options *> $log
        $result=$LASTEXITCODE
        $issues=Select-String -LiteralPath $log -CaseSensitive -Pattern $pattern
    }
    if($result -ne 0 -or $issues){
        if($issues){$issues | Select-Object -First 10 | ForEach-Object {Write-Host $_.Line}}
        Get-Content -LiteralPath $log -Tail 20
        throw "Failed to run $Name (exit $result), see $log"
    }
}
function Assert-GameImports {
    $project=(Resolve-Path -LiteralPath 'game').Path
    $count=0
    foreach($sidecar in (Get-ChildItem -LiteralPath $project -Recurse -File -Filter '*.import')){
        $data=[IO.File]::ReadAllText($sidecar.FullName)
        $outputs=[regex]::Matches($data,'(?m)^path(?:\.[\w.]+)?="res://(\.godot/imported/[^"]+)"')
        foreach($file in $outputs){
            $cache=Join-Path $project $file.Groups[1].Value
            if(-not [IO.File]::Exists($cache) -or (Get-Item -LiteralPath $cache).Length -eq 0){
                throw "Missing imported resource $cache, source $($sidecar.FullName)"
            }
            $count++
        }
    }
    if($count -eq 0){throw 'No imported resources were found.'}
    Write-Host "Verified $count non-empty imported resources."
}
Invoke-GameBuildStep 'import' @('--import')
Assert-GameImports
Invoke-GameBuildStep 'icon' @('--script','res://../dev/icon.gd')
Invoke-GameBuildStep 'export' @('--export-release','Windows Desktop',$target)
$exe=Join-Path $release 'UNDERTOW.exe'
& $rc $exe --set-icon '.tools/UNDERTOW.ico' --set-file-version '2.0.0.0' --set-product-version '2.0.0.0' --set-version-string 'ProductName' 'UNDERTOW - Far Shore' --set-version-string 'CompanyName' 'PELAGIC / 07' --set-version-string 'FileDescription' 'UNDERTOW - Far Shore' --set-version-string 'OriginalFilename' 'UNDERTOW.exe' --set-version-string 'LegalCopyright' 'UNDERTOW | Godot Engine, MIT'
if($LASTEXITCODE -ne 0){throw 'Unable to set application icon'}
Copy-Item -LiteralPath 'licenses' -Destination $release -Recurse -Force
Copy-Item -LiteralPath 'docs/PLAY.txt' -Destination (Join-Path $release 'PLAY.txt') -Force
$pack=Join-Path $release 'UNDERTOW.pck'
$parts=@($exe,$pack,(Join-Path $release 'PLAY.txt'),(Join-Path $release 'licenses'))
if($Archive){
    Compress-Archive -LiteralPath $parts -DestinationPath 'build/UNDERTOW-FarShore-Windows-x64.zip' -CompressionLevel Optimal -Force
    Get-Item -LiteralPath 'build/UNDERTOW-FarShore-Windows-x64.zip' | Format-Table Name,Length
}
Get-Item -LiteralPath $exe,$pack | Format-Table Name,Length
