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
    $resolved = $resolved -replace "\{RepoPath\}", [Regex]::Escape($Config.RepoPath)
    $resolved = $resolved -replace "\{ComputerName\}", [Regex]::Escape($Config.ComputerName)
    $resolved = $resolved -replace "\{UserProfile\}", [Regex]::Escape($env:USERPROFILE)
    # Unescape back to normal path (since we used Escape for safe regex replacements)
    $resolved = $resolved -replace "\\\\", "\\"
    return $resolved
}

function Copy-Folder {
    param([string]$source, [string]$destination, [bool]$requireSource = $false)
    
    # Expand environment variables in paths
    $source = [System.Environment]::ExpandEnvironmentVariables($source)
    $destination = [System.Environment]::ExpandEnvironmentVariables($destination)
    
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
    # Get copyPathMappings from the config
    $mappings = $null
    
    # Check new structure: Config.plugins.config.copyPathMappings
    if ($null -ne $Config.plugins -and 
        $null -ne $Config.plugins.config -and 
        $null -ne $Config.plugins.config.copyPathMappings) {
        $mappings = $Config.plugins.config.copyPathMappings
    }
    # Fall back to old structure for backward compatibility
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

        $src = Resolve-Template -value $srcRaw
        $dst = Resolve-Template -value $dstRaw

        Write-Host "Processing mapping: $srcRaw -> $dstRaw"
        
        if (Test-Path -Path $src -PathType Container) {
            # Source is a directory
            Copy-Folder -source $src -destination $dst -requireSource $require
        } else {
            # Source is a file
            $dstDir = [System.IO.Path]::GetDirectoryName($dst)
            if (-not (Test-Path -Path $dstDir)) {
                New-Item -Path $dstDir -ItemType Directory -Force | Out-Null
            }
            
            if (Test-Path -Path $src) {
                Write-Host "Copying file: $src -> $dst"
                Copy-Item -Path $src -Destination $dst -Force
            } elseif ($require) {
                Write-Host "Source file not found (required): $src" -ForegroundColor Yellow
            } else {
                Write-Host "Source file not found (optional): $src"
            }
        }
    }
} catch {
    Write-Host "Error in CopyPath plugin: $_" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray
    return 1
}

return 0
