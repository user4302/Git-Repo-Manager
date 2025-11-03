param(
    [Parameter(Mandatory=$true)] [string]$RepoPath,
    [Parameter(Mandatory=$true)] [string]$RepoName,
    [Parameter(Mandatory=$true)] [string]$ComputerName,
    [Parameter(Mandatory=$true)] $Config
)

try {
    $wifiProfiles = @(netsh wlan show profiles)
    if (-not $wifiProfiles -or $wifiProfiles.Count -eq 0) {
        Write-Error "No WiFi profiles found."
        return
    }
    $backupPath = Join-Path -Path $RepoPath -ChildPath "Profiles"
    netsh wlan export profile folder="$backupPath" key=clear | Out-Null
    Write-Output "WiFi profiles backed up to $backupPath"
    Write-Output "Successfully backed up $($wifiProfiles.Count) WiFi profiles.`n"
    Update-Log "WinWifi plugin exported WiFi profiles for $RepoName"
}
catch {
    Write-Error "Failed to backup WiFi profiles: $($_.Exception.Message)"
    Update-Log "WinWifi plugin error: $($_.Exception.Message)"
}
