# Path to the GitRepoManager directory in the user's document folder
$gitRepoManagerPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"

# Ensure the GitRepoManager directory exists
if (-not (Test-Path $gitRepoManagerPath)) {
    New-Item -ItemType Directory -Path $gitRepoManagerPath | Out-Null
}

# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerPath + "\reposConfig.json"

# Ensure the reposConfig.json file exists with initial content
if (-not (Test-Path $configFilePath)) {
    $initialConfig = @{
        Repos = [System.Collections.ArrayList]@()
    }
    $initialConfig | ConvertTo-Json -Depth 10 | Set-Content $configFilePath
}

# Path to the log folder within the GitRepoManager directory in the documents folder
$logFolderPath = Join-Path -Path $gitRepoManagerPath -ChildPath "logs"

# Ensure the log folder exists
if (-not (Test-Path $logFolderPath)) {
    New-Item -ItemType Directory -Path $logFolderPath | Out-Null
}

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

# Function to copy folder contents for the Syncthing repository
function Copy-Syncthing {
    param (
        [string]$repoPath
    )
    # Define the paths for the original locations
    $syncthingSource = "$env:LOCALAPPDATA\Syncthing"
    $syncTrayzorLocalSource = "$env:LOCALAPPDATA\SyncTrayzor"
    $syncTrayzorRoamingSource = "$env:APPDATA\SyncTrayzor"

    # Get the current PC name
    $computerName = (hostname).ToLower() -replace ' ', ''

    # Define the paths in the cloned repository
    $syncthingTarget = "$repoPath\$computerName\Local_Syncthing"
    $syncTrayzorLocalTarget = "$repoPath\$computerName\Local_SyncTrayzor"
    $syncTrayzorRoamingTarget = "$repoPath\$computerName\Roaming_SyncTrayzor"

    # Function to copy folder contents
    function Copy-Folder($source, $destination) {
        if (-not (Test-Path -Path $source)) {
            Write-Host "Source folder not found: $source"
            return
        }

        # Create destination folder if it does not exist
        if (-not (Test-Path -Path $destination)) {
            New-Item -Path $destination -ItemType Directory -Force
        }

        # Copy the contents from the source to the destination
        Write-Host "Copying contents from $source to $destination"
        Copy-Item -Path "$source\*" -Destination $destination -Recurse -Force
        Write-Host "Successfully copied contents from $source to $destination"
    }

    # Copy the folders before running any Git command
    Copy-Folder $syncthingSource $syncthingTarget
    Copy-Folder $syncTrayzorLocalSource $syncTrayzorLocalTarget
    Copy-Folder $syncTrayzorRoamingSource $syncTrayzorRoamingTarget

    Write-Host "All folders have been copied to their respective repo locations."
}

# Function to backup all WiFi profiles
function Backup-Wifi-Profiles {
  param (
    [string]$repoPath
  )

  # Get the WiFi profiles
  $wifiProfiles = @(netsh wlan show profiles)

  if (-not $wifiProfiles) {
    Write-Error "No WiFi profiles found."
    return
  }

  $backupPath = Join-Path -Path $repoPath -ChildPath "Profiles"
  try {
    netsh wlan export profile folder="$backupPath" key=clear
    Write-Output "WiFi profiles backed up to $backupPath"
    Write-Output "Successfully backed up $($wifiProfiles.Count) WiFi profiles.`n"
  } catch {
    Write-Error "Failed to backup WiFi profiles: $($Error[0].Message)"
  }
}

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

        # Only copy folders if the repo path matches the Syncthing repo
        if ($folderName -like "Syncthing") {
            Copy-Syncthing -repoPath $repo.Path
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
        
        # Capture and log the output of git pull
        $gitPullOutput = git pull
        Log-Message "[Git] pull output: $gitPullOutput"
        
        # Capture and log the output of git push
        $gitPushOutput = git push
        Log-Message "[Git] push output: $gitPushOutput`n"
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

# Function to handle the menu options
function Main-Menu {
    while ($true) {
        Clear-Host
        Write-Host "Git Repository Manager`n"
        Write-Host "1. Add Repo"
        Write-Host "2. View Repos"
        Write-Host "3. Open Repo"
        Write-Host "4. Remove Repo`n"
        Write-Host "5. Status"
        Write-Host "6. Sync Repo"
        Write-Host "7. Sync All"
        Write-Host "8. Config`n"
        Write-Host "0. Exit`n"
        $choice = Read-Host "Enter your choice"
        Log-Message "User input for Main-Menu: $choice"
        switch ($choice) {
            1 { Add-Repo }
            2 { View-Repos }
            3 { Open-Repo }
            4 { Remove-Repo }
            5 { Status-All }
            6 { Sync-Repo }
            7 { Sync-All }
            8 { Config-Git }
            0 { exit }
            default { Write-Host "Invalid choice. Please try again."; Log-Message "Invalid choice: $choice" }
        }
    }
}

# Run the main menu
Main-Menu
