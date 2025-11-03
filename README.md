# Git Repository Manager

**Version:** 1.0.0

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
- **Repository Configuration Flags**: Set special behaviors (computer branches, Syncthing copy, WiFi backup) per repository

### Special Repository Handling
- **Computer-Specific Branches**: Automatically create/switch to branches named after your computer hostname
- **Syncthing Integration**: Automatically copy Syncthing app data folders before syncing
- **WiFi Profile Backup**: Automatically backup Windows WiFi profiles before syncing
- **Configuration-Based**: Use `grm.config` files to control special behaviors per repository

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
Git Repository Manager v1.0.0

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
1. Apply repository configuration flags (computer branch, Syncthing copy, WiFi backup) if enabled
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

### Per-Repository Configuration Flags

Repository configuration flags are stored directly in the centralized `reposConfig.json` file. Each repository entry includes optional configuration flags that control special behaviors:

```json
{
  "Repos": [
    {
      "Name": "My Repo",
      "Path": "C:\\Projects\\my-repo",
      "useComputerBranch": true,
      "copySyncthing": false,
      "backupWifi": false
    }
  ]
}
```

#### Configuration Flags

- **`useComputerBranch`** (`boolean`): If `true`, creates or switches to a branch named after your computer's hostname (sanitized, lowercase, no spaces). Useful for repositories that need computer-specific configurations.
- **`copySyncthing`** (`boolean`): If `true`, copies Syncthing folders (`%LOCALAPPDATA%\Syncthing`, `%LOCALAPPDATA%\SyncTrayzor`, `%APPDATA%\SyncTrayzor`) to the repository in a computer-specific folder before syncing.
- **`backupWifi`** (`boolean`): If `true`, exports all Windows WiFi profiles to the repository's `Profiles` folder before syncing.

All flags default to `false` when adding a new repository. Use the **Repo Config** menu option (option 9) to edit these settings, or edit the JSON file directly.

See `grm.config.examples.md` for configuration examples (note: these examples show the structure, but configuration is now stored in the centralized `reposConfig.json` file).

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
│   ├── FunctionsSpecific.psm1  # Special repository operations
│   └── FunctionsUtil.psm1      # Utility functions (config, logging)
├── grm.config.example          # Example grm.config file
├── grm.config.examples.md      # Detailed configuration examples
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

**Made with PowerShell** | Version 1.0.0

