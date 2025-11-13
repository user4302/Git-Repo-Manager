# CopyPath Plugin
# Handles file copying operations before repository sync

function Register-Plugin {
    param($Config)
    
    return @{
        Name = "CopyPath"
        Description = "Copies files and folders before repository sync"
        Hooks = @("PreSync")  # This plugin runs during PreSync
    }
}

function Invoke-CopyPath {
    param(
        [Parameter(Mandatory=$true)]
        [object]$Repo,
        
        [Parameter(Mandatory=$true)]
        [hashtable]$Context
    )
    
    # Skip if no copy mappings defined
    if (-not $Repo.plugins.config.copyPathMappings) {
        Write-Host "No copy mappings found in configuration; nothing to copy."
        return
    }
    
    # Process each mapping
    foreach ($mapping in $Repo.plugins.config.copyPathMappings) {
        try {
            $source = $mapping.source
            $target = $mapping.target
            $requireSource = if ($null -ne $mapping.requireSource) { $mapping.requireSource } else { $true }
            
            # Skip if source is required but doesn't exist
            if ($requireSource -and -not (Test-Path $source)) {
                Write-Host "Source not found (skipping): $source"
                continue
            }
            
            # Resolve template variables in paths
            $templateContext = @{
                RepoPath = $Repo.Path
                ComputerName = $Context.ComputerName
            }
            $resolvedSource = Resolve-Template -value $source -Context $templateContext
            $resolvedTarget = Resolve-Template -value $target -Context $templateContext
            
            # Ensure target directory exists
            $targetDir = [System.IO.Path]::GetDirectoryName($resolvedTarget)
            if (-not (Test-Path $targetDir)) {
                New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            }
            
            # Copy the item
            Copy-Item -Path $resolvedSource -Destination $resolvedTarget -Recurse -Force
            Write-Host "Copied: $resolvedSource -> $resolvedTarget"
            
        } catch {
            Write-Error "Error copying $($mapping.source) to $($mapping.target): $_"
        }
    }
}

function Resolve-Template {
    param(
        [Parameter(Mandatory=$true)]
        [string]$value,
        
        [Parameter(Mandatory=$true)]
        [hashtable]$Context
    )
    
    if ([string]::IsNullOrWhiteSpace($value)) { return $value }
    
    $resolved = $value
    $resolved = $resolved -replace "\{RepoPath\}", [Regex]::Escape($Context.RepoPath)
    $resolved = $resolved -replace "\{ComputerName\}", [Regex]::Escape($Context.ComputerName)
    $resolved = $resolved -replace "\{UserProfile\}", [Regex]::Escape($env:USERPROFILE)
    
    # Unescape back to normal path (since we used Escape for safe regex replacements)
    $resolved = $resolved -replace '\\\\', '\'
    
    return $resolved
}

# Export the Register-Plugin function to make it discoverable
Export-ModuleMember -Function Register-Plugin

# Export Invoke-CopyPath to allow direct invocation if needed
Export-ModuleMember -Function Invoke-CopyPath
