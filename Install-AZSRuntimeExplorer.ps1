param(
    [string]$GameRoot = "D:\oldgame\wow3\1"
)

$ErrorActionPreference = "Stop"
$GameRoot = [System.IO.Path]::GetFullPath($GameRoot)
$AddonSource = Join-Path $PSScriptRoot "Interface\AddOns\AZSRuntimeExplorer"
$AddonTarget = Join-Path $GameRoot "Interface\AddOns\AZSRuntimeExplorer"
$AddOnsRoot = Join-Path $GameRoot "WTF\Account"

if (!(Test-Path $GameRoot)) { throw "Game directory not found: $GameRoot" }
if (!(Test-Path $AddonSource)) { throw "AddOn source folder not found: $AddonSource" }

New-Item -ItemType Directory -Path (Split-Path $AddonTarget -Parent) -Force | Out-Null
if (Test-Path $AddonTarget) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backup = "$AddonTarget.backup-$stamp"
    Copy-Item $AddonTarget $backup -Recurse
    Write-Host "Existing AddOn backed up to: $backup"
}
Copy-Item $AddonSource $AddonTarget -Recurse -Force
Write-Host "Installed AddOn files: $AddonTarget"

$files = @(Get-ChildItem $AddOnsRoot -Filter "AddOns.txt" -Recurse -File -ErrorAction SilentlyContinue)
if ($files.Count -eq 0) {
    Write-Warning "No character AddOns.txt files were found. AddOn files were copied, but enable state could not be updated."
    exit 0
}

$changed = 0
foreach ($file in $files) {
    $raw = [System.IO.File]::ReadAllText($file.FullName)
    if ($raw -match '(?im)^\s*AZSRuntimeExplorer\s*:') {
        if ($raw -match '(?im)^\s*AZSRuntimeExplorer\s*:\s*enabled\s*$') {
            Write-Host "Already enabled: $($file.FullName)"
            continue
        }
        $raw = [regex]::Replace($raw, '(?im)^\s*AZSRuntimeExplorer\s*:\s*[^\r\n]*', 'AZSRuntimeExplorer: enabled')
    } else {
        if ($raw.Length -gt 0 -and !$raw.EndsWith("`n")) { $raw += [Environment]::NewLine }
        $raw += "AZSRuntimeExplorer: enabled" + [Environment]::NewLine
    }

    $backupFile = "$($file.FullName).bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $file.FullName $backupFile -Force
    [System.IO.File]::WriteAllText($file.FullName, $raw, (New-Object System.Text.UTF8Encoding($false)))
    $changed++
    Write-Host "Enabled in: $($file.FullName)"
}
Write-Host "Finished. Updated $changed AddOns.txt file(s)."
Write-Host "No MPQ archives or existing AddOn source files were modified."
