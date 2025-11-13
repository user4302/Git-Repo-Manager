# FunctionsPlugins.psm1
# Handles all plugin-related functionality for GitRepoManager

# Function to load and initialize plugins
function Initialize-Plugins {
    param(
        [string]$pluginsPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "plugins")
    )
    
    $plugins = @{}
    
    # Get all plugin files
    $pluginFiles = Get-ChildItem -Path $pluginsPath -Filter "*.ps1" -File -ErrorAction SilentlyContinue
    
    if (-not $pluginFiles) {
        Write-Verbose "No plugins found in $pluginsPath"
        return $plugins
    }
    
    foreach ($file in $pluginFiles) {
        try {
            # Create a clean scope for each plugin
            $pluginScript = [scriptblock]::Create((Get-Content -Path $file.FullName -Raw))
            
            # Execute in a new scope to avoid polluting the global scope
            $pluginModule = & {
                param($script)
                . $script
                
                # Register the plugin and get its info
                if (Get-Command -Name "Register-Plugin" -ErrorAction SilentlyContinue) {
                    $pluginInfo = Register-Plugin -Config $null
                    
                    # Return plugin info and functions
                    @{
                        Info = $pluginInfo
                        Functions = @{
                            Invoke = Get-Command -Name "Invoke-$($pluginInfo.Name)" -ErrorAction SilentlyContinue
                        }
                    }
                }
            } $pluginScript
            
            if ($pluginModule -and $pluginModule.Info) {
                $plugins[$pluginModule.Info.Name] = @{
                    Path = $file.FullName
                    Info = $pluginModule.Info
                    Functions = $pluginModule.Functions
                }
                Write-Verbose "Loaded plugin: $($pluginModule.Info.Name)"
            }
            
        } catch {
            Write-Error "Error loading plugin $($file.Name): $_"
        }
    }
    
    return $plugins
}

# Function to execute plugin hooks
function Invoke-PluginHooks {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$Plugins,
        
        [Parameter(Mandatory=$true)]
        [string]$HookName,
        
        [Parameter(Mandatory=$true)]
        [hashtable]$Context
    )
    
    foreach ($plugin in $Plugins.Values) {
        if ($plugin.Info.Hooks -contains $HookName) {
            try {
                Write-Host "[$($plugin.Info.Name)] Running $HookName hook"
                Update-Log "[$($plugin.Info.Name)] Running $HookName hook"
                
                # Execute the plugin's Invoke-* function
                if ($plugin.Functions.Invoke) {
                    & $plugin.Functions.Invoke -Repo $Context.Repo -Context $Context
                } else {
                    Write-Warning "[$($plugin.Info.Name)] No Invoke function found"
                }
            } catch {
                $errorMsg = "[$($plugin.Info.Name)] Error in $HookName hook: $_"
                Write-Error $errorMsg
                Update-Log $errorMsg -Level Error
            }
        }
    }
}

# Function to get a list of available hooks
function Get-PluginHooks {
    [CmdletBinding()]
    param()
    
    return @(
        'PreSync',    # Runs before any Git operations (pull, push, commit)
        'PostSync',   # Runs after all Git operations are complete
        'PreCommit',  # Runs before committing changes
        'PostCommit', # Runs after committing changes
        'PrePush',    # Runs before pushing changes to the remote
        'PostPush'    # Runs after pushing changes to the remote
    )
}

# Export public functions
Export-ModuleMember -Function Initialize-Plugins, Invoke-PluginHooks, Get-PluginHooks
