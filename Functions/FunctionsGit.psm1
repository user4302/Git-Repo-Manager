# Function to check the status of all repositories
function Status-All {
    $config = Load-Config
    $repoStatusList = @()
    $sortedRepos = $config.Repos | Sort-Object Name
    $prevName = ""
    $prevPath = ""

    foreach ($repo in $sortedRepos) {
        Write-Host "Checking status of repository: $($repo.Path)"
        Log-Message "Checking status of repository: $($repo.Path)"
        Set-Location $repo.Path
        $status = git status --short
        if ($status) {
            Log-Message "[Git] status output: $status"
            $statusLines = $status -split "`n"
            foreach ($line in $statusLines) {
                $repoStatus = [PSCustomObject]@{
                    Name = if ($repo.Name -ne $prevName) { $repo.Name } else { "" }
                    Path = if ($repo.Path -ne $prevPath) { $repo.Path } else { "" }
                    Status = $line
                }
                $repoStatusList += $repoStatus
                $prevName = $repo.Name
                $prevPath = $repo.Path
            }
        } else {
            $repoStatus = [PSCustomObject]@{
                Name = $repo.Name
                Path = $repo.Path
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
        Log-Message "User input for Status-All sync choice: $choice"
        if ($choice -eq "y") {
            Sync-All -reposToSync $reposWithChanges
        }
    } else {
        Write-Host "No repositories with changes." -ForegroundColor Green
        Log-Message "No repositories with changes."
        Read-Host "Press Enter to go back"
    }

}
# Function to sync a repository in a table format
function Sync-Repo {
    $config = Load-Config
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
        Log-Message "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to sync (or 0 to go back)"
    Log-Message "User input for Sync-Repo: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoToSync = $sortedRepos[$repoIndex]
        Sync-All -reposToSync @($repoToSync)
    } else {
        Write-Host "Invalid selection."
        Log-Message "Invalid selection for Sync-Repo: $repoNumber"
    }
}
# Function to sync all repositories
function Sync-All {
    param (
        [Parameter(Mandatory=$false)]
        [array]$reposToSync = @()
    )
    $config = Load-Config
    $repos = if ($reposToSync.Count -gt 0) { $reposToSync } else { $config.Repos }
    foreach ($repo in $repos) {
        Write-Host "`n============================="
        $folderName = $repo.Name
        Write-Host $folderName
        Write-Host "============================="

        $computerName = (hostname).ToLower() -replace ' ', ''
        $newBranchFlag = $false
        
        # Only copy folders if the repo path matches the Syncthing repo
        if ($folderName -like "Syncthing") {
            Set-Location $repo.Path

            $branchExists = (git branch --list $computerName) -ne $null
            if ($branchExists) {
                git checkout $computerName
            } else {
                $newBranchFlag = $true
                git checkout -b $computerName main
            }

            Copy-Syncthing -repoPath $repo.Path
        }

        if ($folderName -like "Sublime Text") {
            Set-Location $repo.Path

            $branchExists = (git branch --list $computerName) -ne $null
            if ($branchExists) {
                git checkout $computerName
            } else {
                $newBranchFlag = $true
                git checkout -b $computerName main
            }
        }

        if ($folderName -like "Win10 WiFi Profiles") {
            # Run the command before syncing the repository
            Backup-Wifi-Profiles -repoPath $repo.Path
        }

        Write-Host "Syncing repository: $($repo.Path)"
        Log-Message "Syncing repository: $($repo.Path)"
        Set-Location $repo.Path
        
        # Stage all updated files
        $gitAddOutput = git add .
        Log-Message "[Git] add . output: $gitAddOutput"
        
        # Capture and log the output of git commit
        $gitCommitOutput = git commit -m "GRM commit"
        Log-Message "[Git] commit output: $gitCommitOutput"
        
        if($newBranchFlag -eq $false) {
            # Capture and log the output of git pull
            $gitPullOutput = git pull
            Log-Message "[Git] pull output: $gitPullOutput"
        }
        
        if($newBranchFlag -eq $false) {
            # Capture and log the output of git push
            $gitPushOutput = git push
            Log-Message "[Git] push output: $gitPushOutput`n"
        } else{
            # Capture and log the output of git push
            $gitPushOutput =  git push --set-upstream origin $computerName
            Log-Message "[Git] push --set-upstream origin output: $gitPushOutput`n"
        }
    }
    Write-Host "`nSelected repositories synced."
    Log-Message "Selected repositories synced."
    Read-Host "Press Enter to go back"
}
# Function to configure git settings locally for each repository in a table format
function Config-Git {
    $config = Load-Config
    if ($config.Repos.Count -eq 0) {
        Write-Host "No repositories added."
        Log-Message "No repositories added."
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
        Log-Message "Repository: $($_.Name) - $($_.Path)"
    }
    $repoNumber = Read-Host "Enter the number of the repo to configure (or 0 to go back)"
    Log-Message "User input for Config-Git: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoPath = $sortedRepos[$repoIndex].Path
        $username = Read-Host "Enter the git username"
        $email = Read-Host "Enter the git email"
        Log-Message "User input for Config-Git - Username: $username, Email: $email"
        Set-Location $repoPath
        git config --local user.name $username
        git config --local user.email $email
        Write-Host "Git configuration updated locally for repository: $repoPath"
        Log-Message "Git configuration updated locally for: $repoPath"
    } else {
        Write-Host "Invalid selection."
        Log-Message "Invalid selection for Config-Git: $repoNumber"
    }
}

Export-ModuleMember -Function Status-All, Sync-Repo, Sync-All, Config-Git