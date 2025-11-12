# Support both direct parameters and the new Config object
param(
    [Parameter(Mandatory=$false)] [string]$RepoPath,
    [Parameter(Mandatory=$false)] [string]$RepoName,
    [Parameter(Mandatory=$false)] [string]$ComputerName,
    [Parameter(Mandatory=$false)] $Config
)

# Backward compatibility: If Config was not provided, use individual parameters
if ($null -eq $Config -or $Config -isnot [hashtable]) {
    $Config = @{
        RepoPath = $RepoPath
        RepoName = $RepoName
        ComputerName = $ComputerName
    }
}

function Resolve-Template {
    param([string]$value)
    if ([string]::IsNullOrWhiteSpace($value)) { return $value }
    $resolved = $value
    $resolved = $resolved -replace "\{RepoPath\}", [Regex]::Escape($RepoPath)
    $resolved = $resolved -replace "\{ComputerName\}", [Regex]::Escape($ComputerName)
    $resolved = $resolved -replace "\{UserProfile\}", [Regex]::Escape($env:USERPROFILE)
    # Unescape back to normal path (since we used Escape for safe regex replacements)
    $resolved = $resolved -replace "\\\\", "\\"
    return $resolved
}

function Copy-Folder {
    param([string]$source,[string]$destination,[bool]$requireSource = $false)
    if (-not (Test-Path -Path $source)) {
        if ($requireSource) {
            Write-Host "Source folder not found (required): $source" -ForegroundColor Yellow
        } else {
            Write-Host "Source folder not found (optional): $source"
        }
        return
    }
    if (-not (Test-Path -Path $destination)) {
        New-Item -Path $destination -ItemType Directory -Force | Out-Null
    }
    Write-Host "Copying contents from $source to $destination"
    Copy-Item -Path (Join-Path $source '*') -Destination $destination -Recurse -Force
}

try {
    # Get copyMappings from the new structure first, fall back to old structure
    $mappings = $null
    
    # Check new structure: Config.plugins.config.CopyPaths.copyMappings
    if ($null -ne $Config.plugins -and 
        $null -ne $Config.plugins.config -and 
        $null -ne $Config.plugins.config.CopyPaths -and 
        $null -ne $Config.plugins.config.CopyPaths.copyMappings) {
        $mappings = $Config.plugins.config.CopyPaths.copyMappings
    }
    # Fall back to old structure: Config.copyMappings
    elseif ($null -ne $Config.copyMappings) {
        $mappings = $Config.copyMappings
        Write-Host "Using legacy copyMappings format. Please update your configuration to use the new structure." -ForegroundColor Yellow
    }
    
    if ($null -eq $mappings -or $mappings.Count -eq 0) {
        Write-Host "No copy mappings found in configuration; nothing to copy." -ForegroundColor Yellow
        return
    }

    foreach ($map in $mappings) {
        $srcRaw = $map.source
        $dstRaw = $map.target
        $require = if ($map.PSObject.Properties['requireSource']) { [bool]$map.requireSource } else { $false }

        if ([string]::IsNullOrWhiteSpace($srcRaw) -or [string]::IsNullOrWhiteSpace($dstRaw)) {
            Write-Host "Skipping mapping with missing source/target." -ForegroundColor Yellow
            continue
        }

        $source = Resolve-Template -value $srcRaw
        $target = Resolve-Template -value $dstRaw

        # Resolve relative target under RepoPath
        if (-not [System.IO.Path]::IsPathRooted($target)) {
            $target = Join-Path -Path $RepoPath -ChildPath $target
        }

        Copy-Folder -source $source -destination $target -requireSource:$require
        Update-Log "Copied mapping: $source -> $target for $RepoName"
    }

    Write-Host "Copy mappings completed for $RepoName.`n"
}
catch {
    Write-Host "CopyPaths plugin error: $($_.Exception.Message)" -ForegroundColor Red
    Update-Log "CopyPaths plugin error: $($_.Exception.Message)"
}
