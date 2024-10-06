Import-Module -Name "$PSScriptRoot\Functions\FunctionsRepo.psm1" -Function Add-Repo, View-Repos, Open-Repo, Remove-Repo
Import-Module -Name "$PSScriptRoot\Functions\FunctionsGit.psm1" -Function Status-All, Sync-Repo, Sync-All, Config-Git
Import-Module -Name "$PSScriptRoot\Functions\FunctionsUtil.psm1" -Function Log-Message, Load-Config, Save-Config
Import-Module -Name "$PSScriptRoot\Functions\FunctionsSpecific.psm1" -Function Copy-Syncthing, Backup-Wifi-Profiles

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
