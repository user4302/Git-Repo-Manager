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
# Function to load configuration with support for new nested structure
function Read-Config {
    if (Test-Path $configFilePath) {
        $config = Get-Content $configFilePath | ConvertFrom-Json
        if (-not ($config.Repos -is [System.Collections.ArrayList])) {
            $config.Repos = [System.Collections.ArrayList]$config.Repos
        }
        
        # Process each repository
        foreach ($repo in $config.Repos) {
            # Migrate from old flat structure to new nested structure if needed
            if ($null -eq $repo.git) {
                # Create new nested structure
                $gitConfig = @{
                    useComputerBranch = $repo.useComputerBranch -eq $true
                    autoSync = $true
                    worktrees = @{
                        enabled = $repo.useWorktrees -eq $true
                        rootPath = $repo.worktreesRoot
                    }
                }
                
                # Remove old properties
                $repo.PSObject.Properties.Remove('useComputerBranch') | Out-Null
                $repo.PSObject.Properties.Remove('useWorktrees') | Out-Null
                $repo.PSObject.Properties.Remove('worktreesRoot') | Out-Null
                
                # Add new structure
                $repo | Add-Member -MemberType NoteProperty -Name 'git' -Value $gitConfig -Force
            }
            
            # Ensure plugins structure exists
            if ($null -eq $repo.plugins) {
                $plugins = @{
                    enabled = @()
                    config = @{
                        copyPathMappings = @()
                    }
                }
                
                # Migrate old pluginScript if it exists
                if ($null -ne $repo.pluginScript -and $repo.pluginScript -ne '') {
                    $plugins.enabled = @($repo.pluginScript)
                }
                
                # Migrate copyMappings if they exist at the root
                if ($null -ne $repo.copyMappings) {
                    $plugins.config.CopyPaths.copyMappings = $repo.copyMappings
                    $repo.PSObject.Properties.Remove('copyMappings') | Out-Null
                }
                
                # Remove old pluginScript property if it exists
                $repo.PSObject.Properties.Remove('pluginScript') | Out-Null
                
                # Add new plugins structure
                $repo | Add-Member -MemberType NoteProperty -Name 'plugins' -Value $plugins -Force
            }
            
            # Ensure all required properties exist with defaults
            if ($null -eq $repo.git.autoSync) {
                $repo.git | Add-Member -MemberType NoteProperty -Name 'autoSync' -Value $true -Force
            }
            
            if ($null -eq $repo.git.worktrees) {
                $repo.git | Add-Member -MemberType NoteProperty -Name 'worktrees' -Value @{
                    enabled = $false
                    rootPath = ''
                } -Force
            }
            
            if ($null -eq $repo.plugins.config.CopyPaths) {
                $repo.plugins.config | Add-Member -MemberType NoteProperty -Name 'CopyPaths' -Value @{
                    copyMappings = @()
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
                    CopyPaths = @{
                        copyMappings = @($repo.plugins.config.CopyPaths.copyMappings | Where-Object { $_ -ne $null })
                    }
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