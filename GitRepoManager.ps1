# Import core modules
Import-Module -Name "$PSScriptRoot\Functions\FunctionsUtil.psm1" -Function Update-Log, Read-Config, Save-Config
Import-Module -Name "$PSScriptRoot\Functions\FunctionsRepo.psm1" -Function Add-Repo, Show-Repos, Open-Repo, Remove-Repo, Edit-RepoSettings
Import-Module -Name "$PSScriptRoot\Functions\FunctionsGit.psm1" -Function Get-Status, Sync-Repo, Sync-All, Edit-GitConfig
Import-Module -Name "$PSScriptRoot\Functions\FunctionsPlugins.psm1" -Function Initialize-Plugins, Invoke-PluginHooks, Get-PluginHooks

# Path to the GitRepoManager config directory in the user's document folder
$gitRepoManagerConfigPath = [Environment]::GetFolderPath("MyDocuments") + "\GitRepoManager"
# Path to the reposConfig.json file
$configFilePath = $gitRepoManagerConfigPath + "\reposConfig.json"
# Path to the log folder within the GitRepoManager config directory in the documents folder
$logFolderPath = Join-Path -Path $gitRepoManagerConfigPath -ChildPath "logs"


# Ensure the GitRepoManager config directory exists
if (-not (Test-Path $gitRepoManagerConfigPath)) {
    New-Item -ItemType Directory -Path $gitRepoManagerConfigPath | Out-Null
}
# Ensure the reposConfig.json file exists with initial content
if (-not (Test-Path $configFilePath)) {
    $initialConfig = @{
        Repos = [System.Collections.ArrayList]@()
    }
    $initialConfig | ConvertTo-Json -Depth 10 | Set-Content $configFilePath
}
# Ensure the log folder exists
if (-not (Test-Path $logFolderPath)) {
    New-Item -ItemType Directory -Path $logFolderPath | Out-Null
}

# Ensure the plugins folder exists next to the application (repo root)
$appRootPath = $PSScriptRoot
$pluginsFolderPath = Join-Path -Path $appRootPath -ChildPath "plugins"
if (-not (Test-Path $pluginsFolderPath)) {
    New-Item -ItemType Directory -Path $pluginsFolderPath | Out-Null
}

# Function to handle the menu options
function Show-MainMenu {
    while ($true) {
        Clear-Host
        Write-Host "Git Repository Manager v1.4.0`n"
        Write-Host "1. Add Repo"
        Write-Host "2. Show Repos"
        Write-Host "3. Open Repo"
        Write-Host "4. Remove Repo`n"
        Write-Host "5. Status"
        Write-Host "6. Sync Repo"
        Write-Host "7. Sync All"
        Write-Host "8. Git Config"
        Write-Host "9. Repo Settings`n"
        Write-Host "0. Exit`n"
        $choice = Read-Host "Enter your choice"
        Update-Log "User input for Main-Menu: $choice"
        switch ($choice) {
            "1" { Add-Repo }
            "2" { Show-Repos }
            "3" { Open-Repo }
            "4" { Remove-Repo }
            "5" { Get-Status }
            "6" { Sync-Repo }
            "7" { Sync-All }
            "8" { Edit-GitConfig }
            "9" { Edit-RepoSettings }
            "0" { exit }
            default { Write-Host "Invalid choice. Please try again."; Update-Log "Invalid choice: $choice" }
        }
    }
}

# Run the main menu
Show-MainMenu
