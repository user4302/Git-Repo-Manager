# Git Repository Manager 🚀

A powerful PowerShell-based CLI tool for centralized management of multiple Git repositories with automated workflows and specialized handling.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![PowerShell](https://img.shields.io/badge/PowerShell-7.2+-blue.svg)
![Platform](https://img.shields.io/badge/platform-Windows-lightgrey.svg)

## Features ✨

- **Centralized Repository Management**: Add, organize, and manage multiple Git repositories from a single interface
- **Interactive CLI Menu**: User-friendly menu-driven interface for all operations
- **Batch Synchronization**: Sync individual repositories or all at once with automated workflows
- **Status Monitoring**: Check status across all repositories with detailed change tracking
- **Specialized Repository Handling**: Automated workflows for Syncthing, WiFi profiles, and computer-specific branches
- **Configuration Management**: Per-repository Git configuration with JSON-based storage
- **Comprehensive Logging**: Detailed operation logs for troubleshooting and audit trails
- **Modular Architecture**: Clean, extensible PowerShell module structure

## Tech Stack / Built With 🛠️

![PowerShell](https://img.shields.io/badge/PowerShell-7.2+-5391FE?logo=powershell)
![Git](https://img.shields.io/badge/Git-2.30+-F05032?logo=git)
![JSON](https://img.shields.io/badge/JSON-Config-000000?logo=json)

- **PowerShell 7.2+**: Core scripting language and module system
- **Git**: Version control integration and automation
- **JSON**: Configuration and data storage format
- **Windows Shell**: Environment-specific operations and system integration

## Prerequisites

- **Windows 10/11** with PowerShell 7.2 or higher
- **Git for Windows** (latest version recommended)
- **PowerShell execution policy** set to allow script execution:
  ```powershell
  Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
  ```

## Installation 📥

1. **Clone the repository**:
   ```bash
   git clone https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager.git
   cd git-repo-manager
   ```

2. **Verify PowerShell modules**:
   ```powershell
   Get-Module -ListAvailable
   ```

3. **Run the application**:
   ```powershell
   .\GitRepoManager.ps1
   ```

## Usage / Quick Start ⚡

### Basic Usage

1. **Launch the application**:
   ```powershell
   .\GitRepoManager.ps1
   ```

2. **Add your first repository**:
   - Select option `1` from the menu
   - Enter the path to your Git repository
   - Provide a name for easy identification

3. **Check repository status**:
   - Select option `5` to view status of all repositories
   - Option to sync repositories with changes

4. **Sync repositories**:
   - Select option `6` for individual repository sync
   - Select option `7` to sync all repositories

### Specialized Repository Configuration

Create a `grm.config` file in your repository root for specialized handling:

```json
{
  "useComputerBranch": true,
  "copySyncthing": false,
  "backupWifi": false
}
```

## Project Structure 📂

```
git-repo-manager/
├── GitRepoManager.ps1          # Main application entry point
├── Functions/                   # Modular PowerShell functions
│   ├── FunctionsRepo.psm1      # Repository management operations
│   ├── FunctionsGit.psm1       # Git operations and workflows
│   ├── FunctionsUtil.psm1      # Utility functions and config
│   └── FunctionsSpecific.psm1  # Specialized repository handling
├── grm.config.example          # Example configuration file
├── grm.config.examples.md      # Configuration documentation
└── CHANGELOG.md                # Version history and changes
```

## Configuration 🔧

### Repository Configuration

Place a `grm.config` file in your repository root:

- **useComputerBranch**: Creates/switches to computer-specific branches
- **copySyncthing**: Copies Syncthing folders before syncing
- **backupWifi**: Backs up WiFi profiles before syncing

### Application Data

- **Configuration**: Stored in `%USERPROFILE%\Documents\GitRepoManager\reposConfig.json`
- **Logs**: Located in `%USERPROFILE%\Documents\GitRepoManager\logs\`
- **Log Format**: Daily rotation with timestamp entries

## Development / Running Locally 🏗️

1. **Clone and navigate**:
   ```bash
   git clone https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager.git
   cd git-repo-manager
   ```

2. **Test individual modules**:
   ```powershell
   Import-Module .\Functions\FunctionsRepo.psm1
   Import-Module .\Functions\FunctionsGit.psm1
   Import-Module .\Functions\FunctionsUtil.psm1
   Import-Module .\Functions\FunctionsSpecific.psm1
   ```

3. **Run the main application**:
   ```powershell
   .\GitRepoManager.ps1
   ```

4. **Enable verbose logging** (optional):
   ```powershell
   $VerbosePreference = "Continue"
   .\GitRepoManager.ps1
   ```

## Testing 🧪

### Manual Testing Workflow

1. **Test repository operations**:
   - Add/remove repositories
   - Verify configuration persistence
   - Test repository opening functionality

2. **Test Git operations**:
   - Status checking across multiple repos
   - Individual and batch synchronization
   - Branch switching workflows

3. **Test specialized workflows**:
   - Syncthing folder copying
   - WiFi profile backup
   - Computer-specific branch creation

4. **Verify logging**:
   - Check log files in Documents\GitRepoManager\logs\
   - Verify all operations are logged with timestamps

## Building for Production 🏭

This is a PowerShell script-based application with no compilation required. For distribution:

1. **Package the application**:
   ```powershell
   # Create distribution folder
   mkdir GitRepoManager-Dist
   Copy-Item -Path * -Destination GitRepoManager-Dist -Recurse -Exclude .git
   ```

2. **Create execution script**:
   ```powershell
   # Create run.bat for easy access
   echo "@echo off" > run.bat
   echo "powershell -ExecutionPolicy Bypass -File GitRepoManager.ps1" >> run.bat
   ```

## Deployment 🚀

### Recommended Deployment Methods

- **Local Installation**: Clone to local machine and run directly
- **Network Share**: Deploy to shared network location for team access
- **PowerShell Gallery**: Publish as a PowerShell module (future enhancement)
- **Portable Package**: Create standalone executable with PS2EXE (optional)

### System Requirements

- Windows 10/11 with PowerShell 7.2+
- Git for Windows installed and configured
- Appropriate file permissions for Documents folder access

## Contributing 🤝

We welcome contributions! Please follow these guidelines:

1. **Fork the repository** and create a feature branch
2. **Follow PowerShell best practices** and existing code style
3. **Test thoroughly** with multiple repository types
4. **Update documentation** for any new features
5. **Submit a merge request** with clear description

**For any questions, bug reports, feature requests, or security concerns, please open an issue on GitLab: https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager/-/issues**

No email or direct messaging support is available.

## License 📄

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

![License](https://img.shields.io/badge/license-MIT-blue.svg)

## Support & Contact 👋

For any questions, bug reports, feature requests, or security concerns, please open an issue on GitLab: https://gitlab.com/user4302_Projects/coding/powershell/git-repo-manager/-/issues

No email or direct messaging support is available.

## Acknowledgments 🙏

- PowerShell community for excellent scripting resources
- Git team for robust version control system
- Syncthing project for file synchronization inspiration
- All contributors and users who help improve this tool
