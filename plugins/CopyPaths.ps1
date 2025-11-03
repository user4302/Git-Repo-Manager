param(
    [Parameter(Mandatory=$true)] [string]$RepoPath,
    [Parameter(Mandatory=$true)] [string]$RepoName,
    [Parameter(Mandatory=$true)] [string]$ComputerName,
    [Parameter(Mandatory=$true)] $Config
)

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
    if (-not $Config.PSObject.Properties['copyMappings']) {
        Write-Host "No copyMappings found in repo config; skipping." -ForegroundColor Yellow
        return
    }
    $mappings = $Config.copyMappings
    if (-not $mappings -or $mappings.Count -eq 0) {
        Write-Host "copyMappings is empty; nothing to copy." -ForegroundColor Yellow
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
