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

Export-ModuleMember -Function Copy-Syncthing, Backup-Wifi-Profiles