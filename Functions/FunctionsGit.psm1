# Function to check the status of all repositories
function Get-Status {
    $config = Read-Config
    $repoStatusList = @()
    $sortedRepos = $config.Repos | Sort-Object Name
    $prevName = ""
    $prevPath = ""

    foreach ($repo in $sortedRepos) {
        Write-Host "Checking status of repository: $($repo.Path)"
        Update-Log "Checking status of repository: $($repo.Path)"
        Set-Location $repo.Path
        $status = git status --short
        if ($status) {
            Update-Log "[Git] status output: $status"
            $statusLines = $status -split "`n"
            foreach ($line in $statusLines) {
                $repoStatus = [PSCustomObject]@{
                    Name   = if ($repo.Name -ne $prevName) { $repo.Name } else { "" }
                    Path   = if ($repo.Path -ne $prevPath) { $repo.Path } else { "" }
                    Status = $line
                }
                $repoStatusList += $repoStatus
                $prevName = $repo.Name
                $prevPath = $repo.Path
            }
        }
        else {
            $repoStatus = [PSCustomObject]@{
                Name   = $repo.Name
                Path   = $repo.Path
                Status = "No changes"
            }
            $repoStatusList += $repoStatus
            $prevName = $repo.Name
            $prevPath = $repo.Path
        }
    }

    # Display the status information in a table
    $repoStatusList | Format-Table -AutoSize -Property Name, Path, Status

    $reposWithChanges = @($repoStatusList | Where-Object { $_.Status -ne "No changes" -and $_.Path -ne "" -and $_.Name -ne "" } | Select-Object -Property Path, Name)
    
    if ($reposWithChanges.Count -gt 0) {
        $choice = Read-Host "Do you want to sync the repositories with changes? (y/n)"
        Update-Log "User input for Get-Status sync choice: $choice"
        if ($choice -eq "y") {
            Sync-All -reposToSync $reposWithChanges
        }
    }
    else {
        Write-Host "No repositories with changes." -ForegroundColor Green
        Update-Log "No repositories with changes."
        Read-Host "Press Enter to go back"
    }

}
# Function to sync a repository in a table format
function Sync-Repo {
    $config = Read-Config
    $sortedRepos = $config.Repos | Sort-Object Name
    $table = @()
    $sortedRepos | ForEach-Object -Begin { $i = 1 } -Process {
        $table += [PSCustomObject]@{
            Index = $i
            Name  = $_.Name
            Path  = $_.Path
        }
        $i++
    }
    $table | Format-Table -AutoSize
    $table | ForEach-Object {
        Update-Log "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to sync (or 0 to go back)"
    Update-Log "User input for Sync-Repo: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoToSync = $sortedRepos[$repoIndex]
        Sync-All -reposToSync @($repoToSync)
    }
    else {
        Write-Host "Invalid selection."
        Update-Log "Invalid selection for Sync-Repo: $repoNumber"
    }
}
# Function to sync all repositories
function Sync-All {
    param (
        [Parameter(Mandatory = $false)]
        [array]$reposToSync = @()
    )
    $config = Read-Config
    $repos = if ($reposToSync.Count -gt 0) { $reposToSync } else { $config.Repos }
    foreach ($repo in $repos) {
        Write-Host "`n============================="
        $folderName = $repo.Name
        Write-Host $folderName
        Write-Host "============================="

        $computerName = (hostname).ToLower() -replace ' ', ''
        $newBranchFlag = $false
        
        # Execute plugin scripts (pre-sync hooks)
        $appRootPath = Split-Path $PSScriptRoot -Parent
        
        # Get plugins to run from the new structure
        $pluginsToRun = @()
        if ($repo.plugins -and $repo.plugins.enabled) {
            $pluginsToRun = @($repo.plugins.enabled | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        }
        
        # Backward compatibility: check old pluginScript property if no plugins are defined in the new structure
        if ($pluginsToRun.Count -eq 0 -and $repo.PSObject.Properties['pluginScript'] -and -not [string]::IsNullOrWhiteSpace($repo.pluginScript)) {
            $pluginsToRun = @($repo.pluginScript)
        }

        # Process each plugin
        foreach ($plugin in $pluginsToRun) {
            if ([string]::IsNullOrWhiteSpace($plugin)) { continue }
            
            # Add .ps1 extension if not present
            $pluginFile = if (-not $plugin.EndsWith('.ps1')) { "$plugin.ps1" } else { $plugin }
            
            $pluginPath = Join-Path -Path $appRootPath -ChildPath (Join-Path -Path "plugins" -ChildPath $pluginFile)
            if (Test-Path $pluginPath) {
                Write-Host "Running plugin: $plugin"
                Update-Log "Running plugin: $plugin for $($repo.Name)"
                
                # Create a merged config with both new and old structure for backward compatibility
                $pluginConfig = @{
                    RepoPath          = $repo.Path
                    RepoName          = $repo.Name
                    ComputerName      = $computerName
                    Config            = $repo
                    # Include git settings
                    git               = $repo.git
                    # Include plugins settings
                    plugins           = $repo.plugins
                    
                    # Backward compatibility for old plugins
                    pluginScript      = $plugin
                    useComputerBranch = $repo.git.useComputerBranch
                    useWorktrees      = $repo.git.worktrees.enabled
                    worktreesRoot     = $repo.git.worktrees.rootPath
                    
                    # Legacy copyMappings for backward compatibility
                    copyMappings      = if ($plugin -eq 'CopyPath' -and $repo.plugins.config.copyPathMappings) {
                        $repo.plugins.config.copyPathMappings
                    }
                    else { @() }
                }
                
                # Execute plugin with all parameters
                & $pluginPath @pluginConfig
            }
            else {
                Write-Host "Plugin not found: $pluginFile (searched at: $pluginPath)" -ForegroundColor Yellow
                Update-Log "Plugin not found: $pluginFile (searched at: $pluginPath)"
            }
        }

        # Optional: computer-specific branch switching
        if ($repo.git.useComputerBranch -eq $true) {
            Switch-Branch -branchName $computerName -repoPath $repo.Path -newBranchFlag ([ref]$newBranchFlag)
        }

        Write-Host "Syncing repository: $($repo.Path)"
        Update-Log "Syncing repository: $($repo.Path)"
        Set-Location $repo.Path
        
        # Stage all updated files
        $gitAddOutput = git add .
        Update-Log "[Git] add . output: $gitAddOutput"
        
        # Capture and log the output of git commit
        $gitCommitOutput = git commit -m "GRM commit"
        Update-Log "[Git] commit output: $gitCommitOutput"
        
        if ($newBranchFlag -eq $false) {
            # Capture and log the output of git pull
            $gitPullOutput = git pull
            Update-Log "[Git] pull output: $gitPullOutput"
        }
        
        if ($newBranchFlag -eq $false) {
            # Capture and log the output of git push
            $gitPushOutput = git push
            Update-Log "[Git] push output: $gitPushOutput`n"
        }
        else {
            # Capture and log the output of git push
            $gitPushOutput = git push --set-upstream origin $computerName
            Update-Log "[Git] push --set-upstream origin output: $gitPushOutput`n"
        }
    }
    Write-Host "`nSelected repositories synced."
    Update-Log "Selected repositories synced."
    Read-Host "Press Enter to go back"
}
# Function to configure git settings locally for each repository in a table format
function Edit-GitConfig {
    $config = Read-Config
    if ($config.Repos.Count -eq 0) {
        Write-Host "No repositories added."
        Update-Log "No repositories added."
        return
    }
    $sortedRepos = $config.Repos | Sort-Object Name
    $table = @()
    $sortedRepos | ForEach-Object -Begin { $i = 1 } -Process {
        $table += [PSCustomObject]@{
            Index = $i
            Name  = $_.Name
            Path  = $_.Path
        }
        $i++
    }
    $table | Format-Table -AutoSize
    $table | ForEach-Object {
        Update-Log "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to configure (or 0 to go back)"
    Update-Log "User input for Edit-Config: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoPath = $sortedRepos[$repoIndex].Path
        $username = Read-Host "Enter the git username"
        $email = Read-Host "Enter the git email"
        Update-Log "User input for Edit-Config - Username: $username, Email: $email"
        Set-Location $repoPath
        git config --local user.name $username
        git config --local user.email $email
        Write-Host "Git configuration updated locally for repository: $repoPath"
        Update-Log "Git configuration updated locally for: $repoPath"
    }
    else {
        Write-Host "Invalid selection."
        Update-Log "Invalid selection for Edit-Config: $repoNumber"
    }
}

function Switch-Branch {
    param (
        [string]$branchName,
        [string]$repoPath,
        [ref]$newBranchFlag
    )

    Set-Location $repoPath
    $branchExists = (git branch --list $branchName) -ne $null
    if ($branchExists) {
        git checkout $branchName
        $newBranchFlag.Value = $false
        Update-Log "[Git] checkout $branchName`n"
    }
    else {
        git checkout -b $branchName main
        $newBranchFlag.Value = $true
        Update-Log "[Git] git checkout -b $branchName main`n"
    }
}

Export-ModuleMember -Function Get-Status, Sync-Repo, Sync-All, Edit-GitConfig