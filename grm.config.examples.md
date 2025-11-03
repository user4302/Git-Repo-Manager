# grm.config Examples

The `grm.config` file should be placed in the root of each Git repository that needs special handling.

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

Note: If `grm.config` doesn't exist, the repository will be treated as a standard repository (all flags default to `false`).

