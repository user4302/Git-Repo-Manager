Import-Module -Name "$PSScriptRoot\Functions\FunctionsUtil.psm1" -Function Log-Message, Load-Config, Save-Config

# Path to the GitRepoManager directory in the user's document folder
$gitRepoManagerPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"
# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerPath + "\reposConfig.json"

# Function to add a repository with a name
function Add-Repo {
    $config = Load-Config
    $repoPath = Read-Host "Enter the path to the git repo directory (or 0 to go back)"
    if ($repoPath -eq "0") { return }

    $repoName = Read-Host "Enter a name for the repository"
    if (-not $repoName) {
        $repoName = [System.IO.Path]::GetFileName($repoPath)
    }

    $newRepo = [PSCustomObject]@{
        Name = $repoName
        Path = $repoPath
    }

    $config.Repos.Add($newRepo) | Out-Null
    Save-Config -config $config
    Write-Host "Repository added successfully."
    Log-Message "Repository added: $repoName - $repoPath"
}
# Function to view repositories in a table format
function View-Repos {
    $config = Load-Config
    if ($config.Repos.Count -eq 0) {
        Write-Host "No repositories added."
        Log-Message "No repositories added."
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
            Log-Message "Repository: $($_.Name) - $($_.Path)"
        }
    }
    Read-Host "Press Enter to go back"
}
# Function to open a repository folder in a table format
function Open-Repo {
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
    $repoNumber = Read-Host "Enter the number of the repo to open (or 0 to go back)"
    Log-Message "User input for Open-Repo: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber -1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        $repoPath = $sortedRepos[$repoIndex].Path
        Invoke-Item $repoPath
        Write-Host "Repository folder opened: $repoPath"
        Log-Message "Repository folder opened: $repoPath"
    } else {
        Write-Host "Invalid selection."
        Log-Message "Invalid selection for Open-Repo: $repoNumber"
    }
}
# Function to remove a repository in a table format
function Remove-Repo {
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
    $repoNumber = Read-Host "Enter the number of the repo to remove (or 0 to go back)"
    Log-Message "User input for Remove-Repo: $repoNumber"
    if ($repoNumber -eq "0") { return }
    $repoIndex = [int]$repoNumber - 1
    if ($repoIndex -ge 0 -and $repoIndex -lt $sortedRepos.Count) {
        try {
            $removedRepo = $sortedRepos[$repoIndex]
            $config.Repos.Remove($removedRepo)
            Save-Config -config $config
            Write-Host "Repository removed successfully."
            Log-Message "Repository removed: $($removedRepo.Name)"
        } catch {
            Write-Host "Error removing repository: $_"
            Log-Message "Error removing repository: $_"
        }
    } else {
        Write-Host "Invalid selection."
        Log-Message "Invalid selection for Remove-Repo: $repoNumber"
    }
}

Export-ModuleMember -Function Add-Repo, View-Repos, Open-Repo, Remove-Repo