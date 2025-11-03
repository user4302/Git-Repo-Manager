param(
    [Parameter(Mandatory=$true)] [string]$RepoPath,
    [Parameter(Mandatory=$true)] [string]$RepoName,
    [Parameter(Mandatory=$true)] [string]$ComputerName,
    [Parameter(Mandatory=$true)] $Config
)

try {
    $size = if ($Config.PSObject.Properties['groupFilesSize']) { [int]$Config.groupFilesSize } else { 100 }
    if ($size -lt 1) { $size = 100 }

    # Only files directly under repo root (not in subfolders)
    $allFiles = Get-ChildItem -Path $RepoPath -File -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.DirectoryName -ne (Join-Path $RepoPath '.git') }

    if (-not $allFiles -or $allFiles.Count -eq 0) {
        Write-Host "No files to group in repo root: $RepoPath"
        return
    }

    # Find existing numbered folders (001, 002, ...)
    $existingGroups = Get-ChildItem -Path $RepoPath -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^[0-9]{3}$' } |
        Sort-Object { [int]$_.Name }

    $nextGroupNumber = 1
    $currentTargetDir = $null
    $currentFillCount = 0

    if ($existingGroups -and $existingGroups.Count -gt 0) {
        # Use the highest numbered folder as current group
        $lastGroup = $existingGroups[-1]
        $currentTargetDir = $lastGroup.FullName
        $currentFillCount = (Get-ChildItem -Path $currentTargetDir -File -Force -ErrorAction SilentlyContinue | Measure-Object).Count
        if ($currentFillCount -ge $size) {
            # Need to start a new group
            $nextGroupNumber = ([int]$lastGroup.Name) + 1
            $currentTargetDir = $null
            $currentFillCount = 0
        } else {
            # Continue filling this group
            $nextGroupNumber = ([int]$lastGroup.Name) + 1
        }
    }

    $moved = 0
    foreach ($file in $allFiles) {
        if (-not $currentTargetDir) {
            $folderName = '{0:D3}' -f $nextGroupNumber
            $currentTargetDir = Join-Path $RepoPath $folderName
            if (-not (Test-Path $currentTargetDir)) { New-Item -ItemType Directory -Path $currentTargetDir | Out-Null }
            $currentFillCount = (Get-ChildItem -Path $currentTargetDir -File -Force -ErrorAction SilentlyContinue | Measure-Object).Count
            if ($currentFillCount -ge $size) {
                # Edge case: folder exists and already full, move to a new one
                $nextGroupNumber++
                $folderName = '{0:D3}' -f $nextGroupNumber
                $currentTargetDir = Join-Path $RepoPath $folderName
                if (-not (Test-Path $currentTargetDir)) { New-Item -ItemType Directory -Path $currentTargetDir | Out-Null }
                $currentFillCount = (Get-ChildItem -Path $currentTargetDir -File -Force -ErrorAction SilentlyContinue | Measure-Object).Count
            }
        }

        Move-Item -LiteralPath $file.FullName -Destination $currentTargetDir -Force
        $moved++
        $currentFillCount++

        if ($currentFillCount -ge $size) {
            # Start a new group for the next file
            $nextGroupNumber++
            $currentTargetDir = $null
            $currentFillCount = 0
        }
    }

    $groupsUsed = if ($existingGroups -and $existingGroups.Count -gt 0) { ([int]$existingGroups[-1].Name) } else { 0 }
    if ($currentTargetDir) { $groupsUsed = [math]::Max($groupsUsed, [int]([System.IO.Path]::GetFileName($currentTargetDir))) }

    Write-Host "Grouped $moved files into folders (size=$size) at $RepoPath"
    Update-Log "GroupFiles: moved $moved files into numbered folders for $RepoName (size=$size)"
}
catch {
    Write-Host "GroupFiles plugin error: $($_.Exception.Message)" -ForegroundColor Red
    Update-Log "GroupFiles plugin error: $($_.Exception.Message)"
}
