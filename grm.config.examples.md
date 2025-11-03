# Repository Configuration Examples

Repository configuration flags are stored in the centralized `reposConfig.json` file located at:
```
%USERPROFILE%\Documents\GitRepoManager\reposConfig.json
```

Each repository entry can include configuration flags to control special behaviors. Use the **Repo Config** menu option (option 9) in Git Repo Manager to edit these settings, or edit the JSON file directly.

## Configuration Flags

- `useComputerBranch`: If `true`, creates/switches to a branch named after the computer's hostname
- `copySyncthing`: If `true`, copies Syncthing folders before syncing
- `backupWifi`: If `true`, backs up WiFi profiles before syncing

## Example Configurations

### Example 1: Syncthing repository
```json
{
  "useComputerBranch": true,
  "copySyncthing": true,
  "backupWifi": false
}
```

### Example 2: Repository with computer-specific branch (like Sublime Text, Game Bar To-Do, etc.)
```json
{
  "useComputerBranch": true,
  "copySyncthing": false,
  "backupWifi": false
}
```

### Example 3: WiFi Profiles repository
```json
{
  "useComputerBranch": false,
  "copySyncthing": false,
  "backupWifi": true
}
```

### Example 4: Standard repository (no special actions)
```json
{
  "useComputerBranch": false,
  "copySyncthing": false,
  "backupWifi": false
}
```

## Configuration File Structure

The complete `reposConfig.json` structure looks like this:

```json
{
  "Repos": [
    {
      "Name": "Syncthing",
      "Path": "C:\\Projects\\syncthing",
      "useComputerBranch": true,
      "copySyncthing": true,
      "backupWifi": false
    },
    {
      "Name": "My Standard Repo",
      "Path": "C:\\Projects\\my-repo",
      "useComputerBranch": false,
      "copySyncthing": false,
      "backupWifi": false
    }
  ]
}
```

Note: If configuration flags are missing from a repository entry, they will default to `false` (backwards compatibility with existing configurations).

