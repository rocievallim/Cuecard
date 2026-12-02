param([Parameter(Mandatory = $true)][string]$Payload)
$ErrorActionPreference = 'Stop'
$source = (Resolve-Path -LiteralPath $Payload).Path
$destination = Join-Path $env:LOCALAPPDATA 'Programs\Cuecard'
$sourceApp = Join-Path $source 'Cuecard.exe'
if (-not (Test-Path -LiteralPath $sourceApp)) { throw 'The Cuecard executable is missing.' }
$info = [Diagnostics.FileVersionInfo]::GetVersionInfo($sourceApp)
if ($info.ProductName -ne 'Cuecard' -or $info.CompanyName -ne 'Rocieval') { throw 'Unexpected executable metadata.' }
if ([IO.Path]::GetFullPath($source).TrimEnd('\') -eq [IO.Path]::GetFullPath($destination).TrimEnd('\')) {
    throw 'Run the installer from the extracted release folder.'
}
$oldExe = Join-Path $destination 'Cuecard.exe'
if (Test-Path -LiteralPath $oldExe) {
    $oldInfo = [Diagnostics.FileVersionInfo]::GetVersionInfo($oldExe)
    if ($oldInfo.ProductName -ne 'Cuecard' -or $oldInfo.CompanyName -ne 'Rocieval') { throw 'Another program occupies the install folder.' }
}

$stage = Join-Path ([IO.Path]::GetTempPath()) ('Cuecard-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
$backup = $null
$replaced = $false
try {
    foreach ($name in @('Cuecard.exe', 'Cuecard.exe.config', 'uninstall-cuecard.cmd')) {
        Copy-Item -LiteralPath (Join-Path $source $name) -Destination $stage
    }
    # Request an orderly shutdown so edits can be saved before the executable changes.
    $session = (Get-Process -Id $PID).SessionId
    $active = @(Get-Process -Name Cuecard -ErrorAction SilentlyContinue |
        Where-Object {
            if ($_.SessionId -ne $session -or -not $_.Path) { return $false }
            $runningInfo = [Diagnostics.FileVersionInfo]::GetVersionInfo($_.Path)
            $runningInfo.ProductName -eq 'Cuecard' -and $runningInfo.CompanyName -eq 'Rocieval'
        })
    if ($active.Count -gt 0) {
        Start-Process -FilePath (Join-Path $stage 'Cuecard.exe') -ArgumentList '--quit' -Wait
        foreach ($process in $active) {
            if (-not $process.WaitForExit(12000)) { throw 'Cuecard could not save and quit. Close it from the tray menu and try again.' }
        }
    }
    if (Test-Path -LiteralPath $destination) {
        $backup = $destination + '.previous-' + [guid]::NewGuid().ToString('N')
        Move-Item -LiteralPath $destination -Destination $backup
    }
    New-Item -ItemType Directory -Path $destination | Out-Null
    Copy-Item -Path (Join-Path $stage '*') -Destination $destination
    $replaced = $true
    $shell = New-Object -ComObject WScript.Shell
    $programs = [Environment]::GetFolderPath('Programs')
    $shortcut = $shell.CreateShortcut((Join-Path $programs 'Cuecard.lnk'))
    $shortcut.TargetPath = $oldExe
    $shortcut.WorkingDirectory = $destination
    $shortcut.IconLocation = $oldExe
    $shortcut.Save()
    if ($backup) { Remove-Item -LiteralPath $backup -Recurse -Force; $backup = $null }
    Start-Process -FilePath $oldExe
    Write-Host "Installed $destination"
    Write-Host 'Click the Cuecard icon in the notification area. It may be inside the ^ overflow.'
} catch {
    if ($backup -and (Test-Path -LiteralPath $backup)) {
        if (Test-Path -LiteralPath $destination) { Remove-Item -LiteralPath $destination -Recurse -Force }
        Move-Item -LiteralPath $backup -Destination $destination
    } elseif (-not $replaced -and (Test-Path -LiteralPath $destination) -and -not (Test-Path -LiteralPath $oldExe)) {
        Remove-Item -LiteralPath $destination -Recurse -Force
    }
    throw
} finally {
    Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
}
