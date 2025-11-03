# Path to the GitRepoManager directory in the user's document folder
$gitRepoManagerPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"
# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerPath + "\reposConfig.json"
# Path to the log folder within the GitRepoManager directory in the documents folder
$logFolderPath = Join-Path -Path $gitRepoManagerPath -ChildPath "logs"

# Function to log messages
function Update-Log {
    param (
        [string]$message
    )
    $logFilePath = "$logFolderPath\$(Get-Date -Format 'yyyy-MM-dd').log"
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $formattedMessage = "$timestamp - $message"
    $formattedMessage | Out-File -Append -FilePath $logFilePath
}
# Function to load configuration
function Read-Config {
    if (Test-Path $configFilePath) {
        $config = Get-Content $configFilePath | ConvertFrom-Json
        if (-not ($config.Repos -is [System.Collections.ArrayList])) {
            $config.Repos = [System.Collections.ArrayList]$config.Repos
        }
        # Ensure all repos have config flags (backwards compatibility)
        foreach ($repo in $config.Repos) {
            if (-not $repo.PSObject.Properties['useComputerBranch']) {
                $repo | Add-Member -MemberType NoteProperty -Name "useComputerBranch" -Value $false -Force
            }
            if (-not $repo.PSObject.Properties['copySyncthing']) {
                $repo | Add-Member -MemberType NoteProperty -Name "copySyncthing" -Value $false -Force
            }
            if (-not $repo.PSObject.Properties['backupWifi']) {
                $repo | Add-Member -MemberType NoteProperty -Name "backupWifi" -Value $false -Force
            }
        }
    } else {
        $config = @{ Repos = [System.Collections.ArrayList]@() }
    }
    return $config
}
# Function to save configuration
function Save-Config {
    param (
        [Parameter(Mandatory=$true)]
        [pscustomobject]$config
    )
    $configToSave = @{
        "Repos" = $config.Repos
    }
    $configToSave | ConvertTo-Json -Depth 10 | Set-Content $configFilePath
}

Export-ModuleMember -Function Update-Log, Read-Config, Save-Config