Import-Module -Name "$PSScriptRoot\FunctionsUtil.psm1" -Function Update-Log, Read-Config, Save-Config

# Path to the GitRepoManager directory in the user's document folder
$gitRepoManagerPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"
# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerPath + "\reposConfig.json"

# Function to add a repository with a name
function Add-Repo {
    $config = Read-Config
    $repoPath = Read-Host "Enter the path to the git repo directory (or 0 to go back)"
    if ($repoPath -eq "0") { return }

    $repoName = Read-Host "Enter a name for the repository"
    if (-not $repoName) {
        $repoName = [System.IO.Path]::GetFileName($repoPath)
    }

    $newRepo = [PSCustomObject]@{
        Name = $repoName
        Path = $repoPath
        git = @{
            useComputerBranch = $false
            autoSync = $true
            worktrees = @{
                enabled = $false
                rootPath = ""
            }
        }
        plugins = @{
            enabled = @()
            config = @{
                CopyPaths = @{
                    copyMappings = @()
                }
            }
        }
    }

    $config.Repos.Add($newRepo) | Out-Null
    Save-Config -config $config
    Write-Host "Repository added successfully."
    Update-Log "Repository added: $repoName - $repoPath"
}
# Function to view repositories in a table format
function Show-Repos {
    $config = Read-Config
    if ($config.Repos.Count -eq 0) {
        Write-Host "No repositories added."
        Update-Log "No repositories added."
    } else {
        $sortedRepos = $config.Repos | Sort-Object Name
        $table = @()
        $sortedRepos | ForEach-Object -Begin { $i = 1 } -Process {
            $table += [PSCustomObject]@{
                Index = $i
                Name = $_.Name
                Path = $_.Path
            }
            $i++
        }
        $table | Format-Table -AutoSize
        $table | ForEach-Object {
            Update-Log "Repository: $($_.Name) - $($_.Path)"
        }
    }
    Read-Host "Press Enter to go back"
}
# Function to open a repository folder in a table format
function Open-Repo {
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
            Name = $_.Name
            Path = $_.Path
        }
        $i++
    }
    $table | Format-Table -AutoSize
    $table | ForEach-Object {
        Update-Log "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to open (or 0 to go back)"
    Update-Log "User input for Open-Repo: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber -1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoPath = $sortedRepos[$repoIndex].Path
        Invoke-Item $repoPath
        Write-Host "Repository folder opened: $repoPath"
        Update-Log "Repository folder opened: $repoPath"
    } else {
        Write-Host "Invalid selection."
        Update-Log "Invalid selection for Open-Repo: $repoNumber"
    }
}
# Function to remove a repository in a table format
function Remove-Repo {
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
            Name = $_.Name
            Path = $_.Path
        }
        $i++
    }
    $table | Format-Table -AutoSize
    $table | ForEach-Object {
        Update-Log "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to remove (or 0 to go back)"
    Update-Log "User input for Remove-Repo: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        try {
            $removedRepo = $sortedRepos[$repoIndex]
            $config.Repos.Remove($removedRepo)
            Save-Config -config $config
            Write-Host "Repository removed successfully."
            Update-Log "Repository removed: $($removedRepo.Name)"
        } catch {
            Write-Host "Error removing repository: $_"
            Update-Log "Error removing repository: $_"
        }
    } else {
        Write-Host "Invalid selection."
        Update-Log "Invalid selection for Remove-Repo: $repoNumber"
    }
}

# Function to edit repository configuration flags
function Edit-RepoSettings {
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
            Name = $_.Name
            Path = $_.Path
            Plugins = if ($_.plugins.enabled.Count -gt 0) { $_.plugins.enabled -join ", " } else { "(none)" }
            ComputerBranch = if ($_.git.useComputerBranch) { "Yes" } else { "No" }
            Worktrees = if ($_.git.worktrees.enabled) { "Yes" } else { "No" }
            WorktreesRoot = if ([string]::IsNullOrWhiteSpace($_.git.worktrees.rootPath)) { "(default)" } else { $_.git.worktrees.rootPath }
        }
        $i++
    }
    $table | Format-Table -AutoSize
    $table | ForEach-Object {
        Update-Log "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to configure (or 0 to go back)"
    Update-Log "User input for Edit-Repo-Config: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoToEdit = $sortedRepos[$repoIndex]
        Write-Host "`nCurrent configuration for: $($repoToEdit.Name)"
        Write-Host "Plugins: " -NoNewline
        if ($repoToEdit.plugins.enabled.Count -gt 0) {
            Write-Host ($repoToEdit.plugins.enabled -join ", ") -ForegroundColor Cyan
        } else {
            Write-Host "(none)" -ForegroundColor Gray
        }
        
        Write-Host "Use Computer Branch: " -NoNewline
        Write-Host $repoToEdit.git.useComputerBranch -ForegroundColor Cyan
        
        Write-Host "Use Worktrees: " -NoNewline
        Write-Host $repoToEdit.git.worktrees.enabled -ForegroundColor Cyan
        
        Write-Host "Worktrees Root: " -NoNewline
        if ([string]::IsNullOrWhiteSpace($repoToEdit.git.worktrees.rootPath)) {
            Write-Host "(default)" -ForegroundColor Gray
        } else {
            Write-Host $repoToEdit.git.worktrees.rootPath -ForegroundColor Cyan
        }
        
        Write-Host "`nEnter new values (press Enter to keep current value):"
        
        # Plugins configuration
        Write-Host "`nPlugins (comma-separated list, e.g., 'CopyPaths,OtherPlugin')"
        $pluginsInput = Read-Host "Plugins to run (leave empty to keep current)"
        if (-not [string]::IsNullOrWhiteSpace($pluginsInput)) {
            $repoToEdit.plugins.enabled = @($pluginsInput -split ',' | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        }
        
        # Git settings
        $useBranchInput = Read-Host "Use Computer Branch (y/n, leave empty to keep current)"
        if ($useBranchInput -eq "y" -or $useBranchInput -eq "Y") { $repoToEdit.git.useComputerBranch = $true }
        elseif ($useBranchInput -eq "n" -or $useBranchInput -eq "N") { $repoToEdit.git.useComputerBranch = $false }
        
        $useWorktreesInput = Read-Host "Use Worktrees (y/n, leave empty to keep current)"
        if ($useWorktreesInput -eq "y" -or $useWorktreesInput -eq "Y") { $repoToEdit.git.worktrees.enabled = $true }
        elseif ($useWorktreesInput -eq "n" -or $useWorktreesInput -eq "N") { $repoToEdit.git.worktrees.enabled = $false }
        
        $worktreesRootInput = Read-Host "Worktrees Root (relative or absolute path, leave empty to keep current)"
        if (-not [string]::IsNullOrWhiteSpace($worktreesRootInput)) { 
            $repoToEdit.git.worktrees.rootPath = $worktreesRootInput 
        }
        
        Save-Config -config $config
        Write-Host "Repository configuration updated successfully."
        Update-Log "Repository configuration updated: $($repoToEdit.Name)"
    } else {
        Write-Host "Invalid selection."
        Update-Log "Invalid selection for Edit-Repo-Config: $repoNumber"
    }
    Read-Host "Press Enter to go back"
}

Export-ModuleMember -Function Add-Repo, Show-Repos, Open-Repo, Remove-Repo, Edit-RepoSettings