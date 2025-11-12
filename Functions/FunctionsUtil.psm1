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
        
        # Ensure all required properties exist with defaults for each repository
        foreach ($repo in $config.Repos) {
            # Ensure git config exists
            if ($null -eq $repo.git) {
                $repo | Add-Member -MemberType NoteProperty -Name 'git' -Value @{
                    useComputerBranch = $false
                    autoSync = $true
                    worktrees = @{
                        enabled = $false
                        rootPath = ''
                    }
                } -Force
            }
            
            # Ensure plugins structure exists
            if ($null -eq $repo.plugins) {
                $repo | Add-Member -MemberType NoteProperty -Name 'plugins' -Value @{
                    enabled = @()
                    config = @{
                        copyPathMappings = @()
                    }
                } -Force
            }
            
            # Ensure arrays are properly typed
            if ($repo.plugins.enabled -isnot [array]) {
                $repo.plugins.enabled = @($repo.plugins.enabled)
            }
        }
    } else {
        # Default empty config with new structure
        $config = @{ 
            Repos = [System.Collections.ArrayList]@() 
        }
    }
    
    return $config
}
# Function to save configuration
function Save-Config {
    param (
        [Parameter(Mandatory=$true)]
        [pscustomobject]$config
    )
    
    # Create a deep copy to avoid modifying the original object
    $configToSave = @{
        Repos = @()
    }
    
    foreach ($repo in $config.Repos) {
        $repoCopy = @{
            Name = $repo.Name
            Path = $repo.Path
            git = @{
                useComputerBranch = $repo.git.useComputerBranch -eq $true
                autoSync = $repo.git.autoSync -eq $true
                worktrees = @{
                    enabled = $repo.git.worktrees.enabled -eq $true
                    rootPath = $repo.git.worktrees.rootPath
                }
            }
            plugins = @{
                enabled = @($repo.plugins.enabled | Where-Object { $_ -ne $null -and $_ -ne '' })
                config = @{
                    copyPathMappings = @($repo.plugins.config.copyPathMappings | Where-Object { $_ -ne $null })
                }
            }
        }
        
        $configToSave.Repos += $repoCopy
    }
    
    # Ensure the directory exists
    $configDir = [System.IO.Path]::GetDirectoryName($configFilePath)
    if (-not (Test-Path $configDir)) {
        New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    }
    
    # Save with pretty formatting and handle large files
    $json = $configToSave | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($configFilePath, $json)
}

Export-ModuleMember -Function Update-Log, Read-Config, Save-Config