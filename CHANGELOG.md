# Changelog

All notable changes to Git Repository Manager will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial project structure and modular architecture
- Interactive CLI menu system with 8 main options
- Repository management functionality (add, remove, show, open)
- Git operations (status, sync individual, sync all)
- Configuration management with JSON storage in user documents
- Comprehensive logging system with daily rotation
- Specialized repository handling for Syncthing and WiFi profiles
- Computer-specific branch switching for multi-machine setups
- Git configuration management per repository
- Table-formatted displays for better user experience
- Error handling and validation throughout the application

### Features
- Centralized repository management through unified interface
- Batch synchronization capabilities with selective syncing
- Status checking across multiple repositories with change detection
- Automated workflows for specific repository types (Syncthing, WiFi, etc.)
- Detailed operation logging with timestamps
- Modular PowerShell architecture for easy maintenance
- Configuration-driven repository behavior via grm.config files
- Automatic directory and file creation for user data

### Technical
- PowerShell 7.2+ compatibility
- Module-based architecture with separation of concerns
- JSON-based configuration persistence
- Windows-specific system integration (netsh, environment variables)
- Git command integration with output logging
- File system operations with proper error handling

## [1.0.0] - 2024-01-XX

### Added
- Initial release of Git Repository Manager
- Core repository management functionality
- Git integration and automation
- JSON-based configuration system
- Comprehensive logging infrastructure
- Interactive menu-driven interface
- Support for multiple repository types

### Features
- Add, remove, show, and open repositories
- Git status checking across repositories
- Individual and batch repository synchronization
- Per-repository Git configuration management
- Automated branch switching for computer-specific workflows
- Specialized handling for Syncthing and WiFi profile repositories

### Technical
- Modular PowerShell architecture
- JSON configuration storage
- Daily log rotation with timestamps
- Windows environment integration
- Git command-line automation
