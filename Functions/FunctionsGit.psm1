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
    $index = 1
    foreach ($repo in $sortedRepos) {
        $table += [PSCustomObject]@{
            Index = $index
            Name = $repo.Name
            Path = $repo.Path
            PluginScript = if ([string]::IsNullOrWhiteSpace($repo.pluginScripts)) { "(none)" } else { $repo.pluginScripts }
            ComputerBranch = if ($repo.useComputerBranch) { "Yes" } else { "No" }
            UseWorktrees = if ($repo.useWorktrees) { "Yes" } else { "No" }
            WorktreesRoot = if ([string]::IsNullOrWhiteSpace($repo.worktreesRoot)) { "(none)" } else { $repo.worktreesRoot }
        }
        $index++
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
    
    # Initialize plugins for each repository with proper context
    if (-not $script:Plugins) {
        $script:Plugins = @{}
    }
    
    $config = Read-Config
    $repos = if ($reposToSync.Count -gt 0) { $reposToSync } else { $config.Repos }
    foreach ($repo in $repos) {
        Write-Host "`n============================="
        $folderName = $repo.Name
        Write-Host $folderName
        Write-Host "============================="

        $computerName = (hostname).ToLower() -replace ' ', ''
        $newBranchFlag = $false
        
        # Initialize plugins for this specific repository if not already done
        if (-not $script:Plugins[$repo.Name]) {
            $script:Plugins[$repo.Name] = Initialize-Plugins -RepoPath $repo.Path `
                                                          -RepoName $repo.Name `
                                                          -ComputerName $computerName `
                                                          -Config $repo
            Write-Verbose "Initialized $($script:Plugins[$repo.Name].Count) plugins for $($repo.Name)"
        }
        
        # Create plugin context
        $pluginContext = @{
            Repo = $repo
            ComputerName = $computerName
            Git = $repo.git
            Plugins = $repo.plugins
        }
        
        # Execute PreSync hooks if plugins are enabled for this repo
        if ($repo.plugins -and $repo.plugins.enabled) {
            Write-Host "`n[Sync] Executing PreSync hooks for $($repo.Name)" -ForegroundColor Cyan
            Invoke-PluginHooks -Plugins $script:Plugins -HookName 'PreSync' -Context $pluginContext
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
        
        # Execute PreCommit hooks if plugins are enabled for this repo
        if ($repo.plugins -and $repo.plugins.enabled) {
            Write-Host "`n[Sync] Executing PreCommit hooks for $($repo.Name)" -ForegroundColor Cyan
            Invoke-PluginHooks -Plugins $script:Plugins -HookName 'PreCommit' -Context $pluginContext
            
            # Stage any new files that might have been added by plugins
            $gitAddOutput = git add .
            Update-Log "[Git] add . output after PreCommit hooks: $gitAddOutput"
        }
        
        # Only commit if there are changes to commit
        $status = git status --porcelain
        if ($status) {
            $gitCommitOutput = git commit -m "GRM commit"
            Update-Log "[Git] commit output: $gitCommitOutput"
        } else {
            Write-Host "No changes to commit" -ForegroundColor Yellow
        }
        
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
    $branchExists = $null -ne (git branch --list $branchName)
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