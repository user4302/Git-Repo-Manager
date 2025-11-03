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

    $index = 0
    $groupNumber = 1
    foreach ($file in $allFiles) {
        if ($index % $size -eq 0) {
            $folderName = '{0:D3}' -f $groupNumber
            $targetDir = Join-Path $RepoPath $folderName
            if (-not (Test-Path $targetDir)) { New-Item -ItemType Directory -Path $targetDir | Out-Null }
            $groupNumber++
        }
        Move-Item -LiteralPath $file.FullName -Destination $targetDir -Force
        $index++
    }

    Write-Host "Grouped $index files into $($groupNumber-1) folders at $RepoPath"
    Update-Log "GroupFiles: grouped $index files into $($groupNumber-1) folders for $RepoName (size=$size)"
}
catch {
    Write-Host "GroupFiles plugin error: $($_.Exception.Message)" -ForegroundColor Red
    Update-Log "GroupFiles plugin error: $($_.Exception.Message)"
}
