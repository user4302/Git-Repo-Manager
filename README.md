# Git Repository Manager

**Version:** 1.4.1

A PowerShell-based command-line tool for managing multiple Git repositories from a single, intuitive menu interface. Streamline your Git workflow by managing repository status, syncing changes, and handling special repository configurations all in one place.

## 🚧 Important Notice: Upcoming Python Migration

We're excited to announce that Git Repository Manager will be transitioning to Python to enhance cross-platform compatibility and maintainability. This change will allow us to:

- Support Windows, macOS, and Linux natively
- Leverage Python's rich ecosystem for Git operations
- Improve performance and reliability
- Simplify plugin development

The current PowerShell version will remain fully supported until the Python version reaches feature parity. We'll provide migration guides and tools when the time comes.

---

## Features

### Repository Management
- **Add Repositories**: Register repositories with custom names for easy identification
- **View Repositories**: Display all managed repositories in an organized table format
- **Open Repositories**: Quickly open repository folders in Windows Explorer
- **Remove Repositories**: Remove repositories from management

### Git Operations
- **Status Check**: View the status of all managed repositories at once
- **Individual Sync**: Sync a single repository (add, commit, pull, push)
- **Bulk Sync**: Sync all repositories or selected repositories with changes
- **Per-Repository Git Config**: Configure `user.name` and `user.email` for each repository independently
- **Plugin Scripts**: Run optional per-repo plugin scripts before syncing (e.g., copy Syncthing data, backup WiFi, custom tasks)

### Special Repository Handling
- **Computer-Specific Branches**: Optionally create/switch to a branch named after your computer hostname
- **Plugin System**: Drop PowerShell scripts into a central `plugins` folder and assign them per repo
- **Worktrees (optional)**: Configure repos that manage multiple folders/branches via Git worktrees

### Additional Features
- **Logging**: Automatic daily logging of all operations
- **Persistent Configuration**: Repository list stored in JSON format
- **Menu-Driven Interface**: Simple, intuitive command-line menu

## Requirements

- **PowerShell**: Version 5.1 or later (Windows PowerShell or PowerShell Core)
- **Git**: Git must be installed and available in your system PATH

## Installation

1. Clone or download this repository
2. No additional installation required - just run the script!

## Usage

### Running the Application

Simply execute the main script:

```powershell
.\GitRepoManager.ps1
```

### Menu Options

```
Git Repository Manager v1.1.0

1. Add Repo      - Add a new repository to manage
2. Show Repos    - Display all managed repositories
3. Open Repo     - Open a repository folder in Explorer
4. Remove Repo   - Remove a repository from management

5. Status        - Check status of all repositories
6. Sync Repo     - Sync a single repository
7. Sync All      - Sync all repositories
8. Config        - Configure Git user.name and user.email for a repository
9. Repo Config   - Configure repository flags (computer branch, Syncthing, WiFi backup)

0. Exit
```

### Sync Workflow

When syncing a repository, the tool performs the following operations:
1. Execute the repo's plugin script if configured (pre-sync hook), then apply optional branch switching
2. Stage all changes (`git add .`)
3. Commit changes with message "GRM commit" (`git commit -m "GRM commit"`)
4. Pull latest changes from remote (`git pull`)
5. Push local changes to remote (`git push`)

## Configuration

### Configuration File Location

- **Windows**: `%USERPROFILE%\Documents\GitRepoManager\reposConfig.json`
- **macOS/Linux**: `~/.config/gitrepos/reposConfig.json`

### Configuration Structure

The configuration uses a nested structure for better organization and extensibility:

```json
{
  "Repos": [
    {
      "Name": "My Project",
      "Path": "C:\\Projects\\my-project",
      "git": {
        "useComputerBranch": false,
        "autoSync": true,
        "worktrees": {
          "enabled": false,
          "rootPath": ""
        }
      },
      "plugins": {
        "enabled": ["CopyPath"],
        "config": {
          "copyPathMappings": [
            {
              "source": "C:\\Path\\To\\Source",
              "target": "{RepoPath}\\backup",
              "requireSource": false
            }
          ]
        }
      }
    }
  ]
}
```

### Configuration Options

#### Repository Settings
- **Name**: Display name for the repository
- **Path**: Full path to the repository directory

#### Git Settings (`git` object)
- **useComputerBranch** (boolean): If `true`, creates/uses a branch named after the computer hostname
- **autoSync** (boolean): If `true`, automatically syncs the repository when running bulk operations
- **worktrees**: Configuration for Git worktrees
  - **enabled** (boolean): Enable worktree support
  - **rootPath** (string): Base path for worktree directories

#### Plugin Settings (`plugins` object)
- **enabled** (array): List of plugin names to run (without .ps1 extension)
- **config**: Plugin-specific configuration
  - **copyPathMappings**: Array of source/target mappings for file copying
    - **source**: Source path (supports environment variables like %APPDATA%)
    - **target**: Destination path (supports placeholders: {RepoPath}, {ComputerName}, {UserProfile})
    - **requireSource** (boolean, optional): If `true`, skips the copy if source doesn't exist

### Backward Compatibility

The application maintains backward compatibility with the old configuration format. When loading an old configuration, it will be automatically upgraded to the new format.

### Plugin System (Updated in v1.4.1)

You can extend the functionality of Git Repository Manager by creating PowerShell scripts in the `plugins` directory. The plugin system has been enhanced with:

- Better error handling and logging
- Improved template variable resolution
- Support for environment variables in paths
- Consistent function scoping

Plugins are executed before the sync operation for repositories where they are enabled.

#### Plugin Structure

1. Create a `.ps1` file in the `plugins` directory
2. The script will receive a configuration object with repository details
3. The script can perform any custom operations needed before syncing

#### Plugin Configuration

Plugins can be enabled per-repository by adding their names (without the .ps1 extension) to the `plugins.enabled` array in the configuration.

#### Available Variables

When a plugin is executed, it receives a configuration object with these properties:

- **RepoPath**: Full path to the repository
- **RepoName**: Name of the repository (as configured in the manager)
- **ComputerName**: Name of the current computer (lowercase, no spaces)
- **Config**: Full configuration object for the repository
- **git**: Git-specific configuration for the repository
- **plugins**: Plugin configuration for the repository

#### Example Plugin Script

```powershell
# Sample plugin script (Save as MyPlugin.ps1 in the plugins folder)
param(
    [hashtable]$Config
)

# Access repository information
$repoName = $Config.RepoName
$repoPath = $Config.RepoPath
$computerName = $Config.ComputerName

# Access plugin-specific configuration (if any)
$myConfig = $Config.plugins.config.MyPlugin

Write-Host "[MyPlugin] Processing repository: $repoName"

# Your custom logic here
# Example: Process files, run commands, etc.

# Return success (0) or error code
return 0
```

#### Built-in Plugins

##### CopyPath (Enhanced in v1.4.1)

The CopyPath plugin has been significantly improved with:
- Support for environment variables in paths (e.g., `%APPDATA%`, `%USERPROFILE%`)
- Template variables: `{RepoPath}`, `{ComputerName}`, `{UserProfile}`
- Better error handling and detailed logging
- Optional source requirement with `requireSource` flag
- Support for both file and directory copying

Example configuration:
```json
"plugins": {
  "enabled": ["CopyPath"],
  "config": {
    "copyPathMappings": [
      {
        "source": "%APPDATA%\\Application Data",
        "target": "{RepoPath}\\backup\\{ComputerName}\\AppData",
        "requireSource": false
      }
    ]
  }
}
```

##### GroupFiles

##### WinWifi

The CopyPaths plugin copies files/folders before syncing. It's useful for backing up configuration files or syncing data between locations.

**Configuration Example:**

```json
"plugins": {
  "enabled": ["CopyPaths"],
  "config": {
    "CopyPaths": {
      "copyMappings": [
        {
          "source": "%APPDATA%\\MyApp",
          "target": "{RepoPath}\\backup\\{ComputerName}\\AppData",
          "requireSource": false
        }
      ]
    }
  }
}
```

**Supported Placeholders in Paths:**
- `{RepoPath}`: Repository path
- `{ComputerName}`: Current computer name
- `{UserProfile}`: Current user's profile directory
- Environment variables like `%APPDATA%` are also expanded

### Per-Repository Git Configuration

Use option 8 (Config) in the main menu to set repository-specific Git user credentials. This sets `user.name` and `user.email` locally for the selected repository without affecting global Git settings.

## Logging

All operations are logged to daily log files:
```
%USERPROFILE%\Documents\GitRepoManager\logs\YYYY-MM-DD.log
```

Logs include:
- User menu selections
- Repository operations
- Git command outputs
- Error messages

## Project Structure

```
git-repo-manager/
├── GitRepoManager.ps1          # Main entry point and menu
├── Functions/
│   ├── FunctionsRepo.psm1      # Repository management functions
│   ├── FunctionsGit.psm1       # Git operations functions
│   ├── (removed) FunctionsSpecific.psm1  # Replaced by plugins
│   └── FunctionsUtil.psm1      # Utility functions (config, logging)
├── plugins/                    # Drop-in PowerShell scripts (pre-sync plugins)
└── README.md                   # This file
```

## Examples

### Adding a Repository

1. Run `GitRepoManager.ps1`
2. Select option `1` (Add Repo)
3. Enter the full path to your Git repository
4. Enter a friendly name (or press Enter to use folder name)

### Syncing All Repositories

1. Select option `7` (Sync All)
2. The tool will sync all repositories sequentially

### Syncing Repositories with Changes

1. Select option `5` (Status)
2. Review the status table
3. If repositories have changes, choose `y` to sync them

### Setting Up a Repository with Computer-Specific Branch

1. Add the repository to Git Repo Manager (option 1)
2. Go to Repo Config (option 9) and select the repository
3. Set "Use Computer Branch" to `y` (yes)
4. When syncing, the tool will automatically create/switch to your computer's branch

## Notes

- The tool assumes Git is properly configured and accessible via command line
- All Git operations are logged for troubleshooting
- Repository paths are stored as entered - use absolute paths for reliability
- The tool changes directory during operations - ensure paths are valid
- For new branches created via `useComputerBranch`, the tool uses `main` as the source branch

## License

This project is provided as-is for personal or commercial use.

## Contributing

Contributions, issues, and feature requests are welcome!

---

**Made with PowerShell** | Version 1.4.0

