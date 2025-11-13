# CopyPath Plugin
# Handles file copying operations before repository sync

# Define the module's functions in the module scope
$script:ModuleName = "CopyPath"

function script:Register-Plugin {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [object]$Config
    )
    
    return @{
        Name        = $script:ModuleName
        Description = "Copies files and folders before repository operations"
        Hooks       = @("PreSync", "PreCommit")  # Run before sync and before commit
    }
}

# Define the Resolve-Template function
function script:Resolve-Template {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$value,
        
        [Parameter(Mandatory = $true)]
        [hashtable]$Context
    )
    
    if ([string]::IsNullOrWhiteSpace($value)) { return $value }
    
    # First, expand environment variables (like %APPDATA%)
    $resolved = [System.Environment]::ExpandEnvironmentVariables($value)
    
    # Then handle our custom template variables
    $resolved = $resolved -replace "\{RepoPath\}", $Context.RepoPath
    $resolved = $resolved -replace "\{ComputerName\}", $Context.ComputerName
    $resolved = $resolved -replace "\{UserProfile\}", $env:USERPROFILE
    
    # Normalize path separators
    $resolved = $resolved -replace '[/\\]', [System.IO.Path]::DirectorySeparatorChar
    
    return $resolved
}

function script:Invoke-CopyPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$HookName,
        
        [Parameter(Mandatory = $true)]
        [object]$Repo,
        
        [Parameter(Mandatory = $true)]
        [hashtable]$Context
    )
    
    Write-Host "[CopyPath] Starting execution for hook: $HookName" -ForegroundColor Cyan
    Write-Host "[CopyPath] Repository: $($Repo.Name)" -ForegroundColor Cyan
    
    # Skip if no copy mappings defined
    if (-not $Repo.plugins.config.copyPathMappings) {
        Write-Host "[CopyPath] No copy mappings found in configuration" -ForegroundColor Yellow
        return
    }
    
    $mappings = $Repo.plugins.config.copyPathMappings
    Write-Host "[CopyPath] Found $($mappings.Count) mapping(s) to process" -ForegroundColor Cyan
    
    # Process each mapping
    $mappingIndex = 0
    foreach ($mapping in $mappings) {
        $mappingIndex++
        Write-Host "`n[CopyPath] [$HookName] Processing mapping #$mappingIndex" -ForegroundColor Cyan
        
        try {
            $source = $mapping.source
            $target = $mapping.target
            $requireSource = if ($null -ne $mapping.requireSource) { $mapping.requireSource } else { $true }
            
            # Create template context
            $templateContext = @{
                RepoPath     = $Repo.Path
                ComputerName = $Context.ComputerName
                UserProfile  = $env:USERPROFILE
            }
            
            # Resolve paths using templates
            $resolvedSource = script:Resolve-Template -value $source -Context $templateContext
            $resolvedTarget = script:Resolve-Template -value $target -Context $templateContext
            
            Write-Host "[CopyPath] Source: $resolvedSource"
            Write-Host "[CopyPath] Target: $resolvedTarget"
            Write-Host "[CopyPath] Require source: $requireSource"
            
            # Check if source exists
            $sourceExists = Test-Path -Path $resolvedSource
            
            if (-not $sourceExists -and $requireSource) {
                Write-Host "[CopyPath] Source not found and is required, skipping" -ForegroundColor Yellow
                continue
            }
            
            if (-not $sourceExists) {
                Write-Host "[CopyPath] Source not found but not required, skipping" -ForegroundColor Gray
                continue
            }
            
            # Ensure target directory exists
            $targetDir = [System.IO.Path]::GetDirectoryName($resolvedTarget)
            if (-not (Test-Path -Path $targetDir)) {
                Write-Host "[CopyPath] Creating target directory: $targetDir"
                New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            }
            
            # Copy the item
            Write-Host "[CopyPath] Copying from $resolvedSource to $resolvedTarget" -ForegroundColor Green
            
            if ((Get-Item -Path $resolvedSource) -is [System.IO.DirectoryInfo]) {
                # Copy directory
                Copy-Item -Path "$resolvedSource\*" -Destination $resolvedTarget -Recurse -Force
            }
            else {
                # Copy file
                Copy-Item -Path $resolvedSource -Destination $resolvedTarget -Force
            }
            
            Write-Host "[CopyPath] Successfully copied to: $resolvedTarget" -ForegroundColor Green
            
        }
        catch {
            $errorMsg = "[CopyPath] Error processing mapping #$mappingIndex ($($mapping.source) -> $($mapping.target)): $_"
            Write-Error $errorMsg
            if ($_.ScriptStackTrace) {
                Write-Error "Stack trace: $($_.ScriptStackTrace)"
            }
        }
    }
    
    Write-Host "[CopyPath] Completed processing for hook: $HookName" -ForegroundColor Cyan
}

# Export all necessary functions to make them available to the module
Export-ModuleMember -Function @(
    'Register-Plugin',
    'Invoke-CopyPath',
    'Resolve-Template'
)