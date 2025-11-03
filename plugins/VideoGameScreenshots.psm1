param(
    [Parameter(Mandatory=$true)] [string]$RepoPath,
    [Parameter(Mandatory=$true)] [string]$RepoName,
    [Parameter(Mandatory=$true)] [string]$ComputerName,
    [Parameter(Mandatory=$true)] $Config
)

function Sanitize-Name {
    param([string]$name)
    $sanitized = $name.Trim().ToLower()
    $sanitized = $sanitized -replace "[^a-z0-9\- _]", ""
    $sanitized = $sanitized -replace "[ _]+", "-"
    $sanitized = $sanitized.Trim('-')
    if ([string]::IsNullOrWhiteSpace($sanitized)) { $sanitized = "unnamed" }
    return $sanitized
}

function Ensure-Branch {
    param([string]$repoPath, [string]$branch)
    $exists = git -C $repoPath rev-parse --verify $branch 2>$null
    if ($LASTEXITCODE -ne 0) {
        git -C $repoPath branch $branch main | Out-Null
    }
}

function Ensure-Worktree {
    param([string]$repoPath, [string]$worktreePath, [string]$branch)
    if (-not (Test-Path $worktreePath)) {
        New-Item -ItemType Directory -Path $worktreePath | Out-Null
    }
    # Check if path is already a git worktree (has .git file)
    $gitFile = Join-Path -Path $worktreePath -ChildPath ".git"
    if (-not (Test-Path $gitFile)) {
        git -C $repoPath worktree add "$worktreePath" "$branch" | Out-Null
    }
}

try {
    $root = if (-not [string]::IsNullOrWhiteSpace($Config.worktreesRoot)) { $Config.worktreesRoot } else { $RepoPath }
    if (-not (Test-Path $root)) {
        Write-Host "Worktrees root not found: $root" -ForegroundColor Yellow
        return
    }

    $subfolders = Get-ChildItem -Path $root -Directory -ErrorAction SilentlyContinue
    foreach ($folder in $subfolders) {
        $originalName = $folder.Name
        $sanitized = Sanitize-Name -name $originalName

        if ($sanitized -ne $originalName) {
            $newPath = Join-Path -Path $root -ChildPath $sanitized
            if (-not (Test-Path $newPath)) {
                Rename-Item -Path $folder.FullName -NewName $sanitized
                Update-Log "Renamed folder '$originalName' to '$sanitized' in $root"
                $folder = Get-Item -LiteralPath $newPath
            } else {
                Update-Log "Skipped renaming '$originalName' -> '$sanitized' (target exists)"
                $folder = Get-Item -LiteralPath $newPath
            }
        }

        $branch = "game/$sanitized"
        Ensure-Branch -repoPath $RepoPath -branch $branch
        Ensure-Worktree -repoPath $RepoPath -worktreePath $folder.FullName -branch $branch

        Write-Host "Syncing worktree: $($folder.FullName) -> $branch"
        Update-Log "Sync worktree: $($folder.FullName) -> $branch"

        # Stage/commit/pull/push inside the worktree path
        $addOut = git -C $folder.FullName add .
        Update-Log "[Git][worktree add] $addOut"

        $commitOut = git -C $folder.FullName commit -m "GRM worktree sync"
        Update-Log "[Git][worktree commit] $commitOut"

        $pullOut = git -C $folder.FullName pull
        Update-Log "[Git][worktree pull] $pullOut"

        # Ensure upstream tracking on first push
        $pushOut = git -C $folder.FullName push --set-upstream origin "$branch"
        Update-Log "[Git][worktree push] $pushOut"
    }
}
catch {
    Write-Host "Plugin error: $($_.Exception.Message)" -ForegroundColor Red
    Update-Log "Plugin error: $($_.Exception.Message)"
}
