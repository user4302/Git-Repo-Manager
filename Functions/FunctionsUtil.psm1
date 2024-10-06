# Path to the GitRepoManager directory in the user's document folder
$gitRepoManagerPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"
# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerPath + "\reposConfig.json"
# Path to the log folder within the GitRepoManager directory in the documents folder
$logFolderPath = Join-Path -Path $gitRepoManagerPath -ChildPath "logs"

# Function to log messages
function Log-Message {
    param (
        [string]$message
    )
    $logFilePath = "$logFolderPath\$(Get-Date -Format 'yyyy-MM-dd').log"
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $formattedMessage = "$timestamp - $message"
    $formattedMessage | Out-File -Append -FilePath $logFilePath
}
# Function to load configuration
function Load-Config {
    if (Test-Path $configFilePath) {
        $config = Get-Content $configFilePath | ConvertFrom-Json
        if (-not ($config.Repos -is [System.Collections.ArrayList])) {
            $config.Repos = [System.Collections.ArrayList]$config.Repos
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

Export-ModuleMember -Function Log-Message, Load-Config, Save-Config