param(
    [Parameter(Mandatory=$true)] [string]$RepoPath,
    [Parameter(Mandatory=$true)] [string]$RepoName,
    [Parameter(Mandatory=$true)] [string]$ComputerName,
    [Parameter(Mandatory=$true)] $Config
)

function Copy-Folder {
    param([string]$source,[string]$destination)
    if (-not (Test-Path -Path $source)) {
        Write-Host "Source folder not found: $source"
        return
    }
    if (-not (Test-Path -Path $destination)) {
        New-Item -Path $destination -ItemType Directory -Force | Out-Null
    }
    Write-Host "Copying contents from $source to $destination"
    Copy-Item -Path (Join-Path $source '*') -Destination $destination -Recurse -Force
}

try {
    $syncthingSource = "$env:LOCALAPPDATA\Syncthing"
    $syncTrayzorLocalSource = "$env:LOCALAPPDATA\SyncTrayzor"
    $syncTrayzorRoamingSource = "$env:APPDATA\SyncTrayzor"

    $syncthingTarget = Join-Path $RepoPath (Join-Path $ComputerName 'Local_Syncthing')
    $syncTrayzorLocalTarget = Join-Path $RepoPath (Join-Path $ComputerName 'Local_SyncTrayzor')
    $syncTrayzorRoamingTarget = Join-Path $RepoPath (Join-Path $ComputerName 'Roaming_SyncTrayzor')

    Copy-Folder -source $syncthingSource -destination $syncthingTarget
    Copy-Folder -source $syncTrayzorLocalSource -destination $syncTrayzorLocalTarget
    Copy-Folder -source $syncTrayzorRoamingSource -destination $syncTrayzorRoamingTarget

    Write-Host "All folders have been copied to their respective repo locations.`n"
    Update-Log "Syncthing plugin completed for $RepoName"
}
catch {
    Write-Host "Syncthing plugin error: $($_.Exception.Message)" -ForegroundColor Red
    Update-Log "Syncthing plugin error: $($_.Exception.Message)"
}
