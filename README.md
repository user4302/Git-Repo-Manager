# Git Repository Manager

**Version:** 1.2.0

A PowerShell-based command-line tool for managing multiple Git repositories from a single, intuitive menu interface. Streamline your Git workflow by managing repository status, syncing changes, and handling special repository configurations all in one place.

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

### Repository Configuration File

Repository list and settings are stored in:
```
%USERPROFILE%\Documents\GitRepoManager\reposConfig.json
```

This file is automatically created on first run and contains all your managed repositories.

### Configuration Reference

#### Root Level
- `Repos` (array): List of repository configurations

#### Repository Object Properties
- `Name` (string): Display name for the repository
- `Path` (string): Filesystem path to the repository
- `pluginScripts` (array): Array of plugin script filenames to run before syncing
- `useComputerBranch` (boolean): If true, creates/uses a branch named after the computer
- `useWorktrees` (boolean): If true, enables worktree functionality
- `worktreesRoot` (string): Root directory for worktrees
- `copyMappings` (array): Used by CopyPaths.ps1 plugin for file/folder copying (see below)
- `groupFilesSize` (integer): Used by GroupFiles.ps1 (default: 100)

#### Plugin-Specific Configuration

1. **CopyPaths Plugin**
   - `copyMappings` (array): Defines source and target paths for file copying
     - `source` (string): Source path (supports variables like `{RepoPath}`, `{ComputerName}`)
     - `target` (string): Target path (supports variables)
     - `requireSource` (boolean, optional): If true, skips if source doesn't exist

   Example:
   ```json
   "copyMappings": [
     {
       "source": "%LOCALAPPDATA%\\Syncthing",
       "target": "{RepoPath}\\{ComputerName}\\Local_Syncthing",
       "requireSource": false
     }
   ]
   ```

2. **GroupFiles Plugin**
   - `groupFilesSize` (integer): Maximum number of files to keep in the root directory before grouping (default: 100)

3. **FolderWorktrees Plugin**
   - `worktreesRoot` (string): Base directory where worktrees will be created
   - `useWorktrees` (boolean): Must be true to enable worktree functionality

### Example Configuration

```json
{
  "Repos": [
    {
      "Name": "My Repo",
      "Path": "C:\\Projects\\my-repo",
      "pluginScripts": ["CopyPaths"],  // .ps1 extension is optional
      "useComputerBranch": false,
      "useWorktrees": false,
      "worktreesRoot": "C:\\Worktrees",
      "groupFilesSize": 100,
      "copyMappings": [
        {
          "source": "%APPDATA%\\MyApp",
          "target": "{RepoPath}\\backup\\{ComputerName}\\AppData"
        }
      ]
    }
  ]
}
```

> **Note**: When specifying plugin scripts in `pluginScripts`, the `.ps1` extension is optional. The system will automatically append it if not provided.

Use the **Repo Config** menu option (9) to edit these settings through the interactive menu.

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

**Made with PowerShell** | Version 1.1.0

