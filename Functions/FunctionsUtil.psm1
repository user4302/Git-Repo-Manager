# Path to the GitRepoManager config directory in the user's document folder
$gitRepoManagerConfigPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"
# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerConfigPath + "\reposConfig.json"
# Path to the log folder within the GitRepoManager config directory in the documents folder
$logFolderPath = Join-Path -Path $gitRepoManagerConfigPath -ChildPath "logs"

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
        # Ensure all repos have expected properties (backwards compatibility)
        foreach ($repo in $config.Repos) {
            if (-not $repo.PSObject.Properties['pluginScript']) {
                $repo | Add-Member -MemberType NoteProperty -Name "pluginScript" -Value "" -Force
            }
            if (-not $repo.PSObject.Properties['useComputerBranch']) {
                $repo | Add-Member -MemberType NoteProperty -Name "useComputerBranch" -Value $false -Force
            }
            if (-not $repo.PSObject.Properties['useWorktrees']) {
                $repo | Add-Member -MemberType NoteProperty -Name "useWorktrees" -Value $false -Force
            }
            if (-not $repo.PSObject.Properties['worktreesRoot']) {
                $repo | Add-Member -MemberType NoteProperty -Name "worktreesRoot" -Value "" -Force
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