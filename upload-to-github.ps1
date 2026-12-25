<#
.SYNOPSIS
    Uploads local files in this folder to GitHub and enables GitHub Pages.

.DESCRIPTION
    Initializes a Git repository if needed, commits any local changes, pushes to
    https://github.com/<Owner>/<RepoName> on the specified branch, and enables
    GitHub Pages from the branch root (unless -SkipPages is specified).

.EXAMPLE
    .\upload-to-github.ps1

.EXAMPLE
    .\upload-to-github.ps1 -CommitMessage "Add starting page"
#>

[CmdletBinding()]
param(
    [string]$Owner = "leiser1234",
    [string]$RepoName = "frontpage",
    [string]$Branch = "main",
    [string]$CommitMessage = "",
    [switch]$SkipPages
)

$ErrorActionPreference = "Stop"

function Test-NativeCommand {
    param([scriptblock]$Command)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $null = & $Command 2>&1
        return ($LASTEXITCODE -eq 0)
    } finally {
        $ErrorActionPreference = $prev
    }
}

function Get-NativeOutput {
    param([scriptblock]$Command)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $out = & $Command 2>$null
        if ($LASTEXITCODE -eq 0 -and $null -ne $out) {
            return ($out -join "`n").Trim()
        }
        return $null
    } finally {
        $ErrorActionPreference = $prev
    }
}

function Invoke-Step {
    param(
        [string]$Label,
        [scriptblock]$Action
    )
    Write-Host "==> $Label" -ForegroundColor Cyan
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        & $Action
    } finally {
        $ErrorActionPreference = $prev
    }
}

$originalLocation = Get-Location
try {
    Set-Location -Path $PSScriptRoot

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw "Git is not installed or not on PATH. Install Git for Windows and try again."
    }

    $hasGh = $null -ne (Get-Command gh -ErrorAction SilentlyContinue)
    $remoteUrl = "https://github.com/$Owner/$RepoName.git"

    if (-not (Test-Path -Path (Join-Path $PSScriptRoot ".git"))) {
        Invoke-Step "Initializing Git repository" {
            git init
            if ($LASTEXITCODE -ne 0) { throw "git init failed." }
            git checkout -B $Branch
            if ($LASTEXITCODE -ne 0) { throw "git checkout -B $Branch failed." }
        }
    } else {
        $currentBranch = Get-NativeOutput { git rev-parse --abbrev-ref HEAD }
        if ($currentBranch -ne $Branch) {
            Invoke-Step "Switching to branch '$Branch'" {
                git checkout -B $Branch
                if ($LASTEXITCODE -ne 0) { throw "git checkout -B $Branch failed." }
            }
        }
    }

    # Ensure GitHub CLI auth and remote repository exist when gh is available
    if ($hasGh) {
        if (Test-NativeCommand { gh auth status }) {
            $null = Test-NativeCommand { gh auth setup-git }
            if (-not (Test-NativeCommand { gh repo view "$Owner/$RepoName" })) {
                Invoke-Step "Creating GitHub repository $Owner/$RepoName" {
                    gh repo create "$Owner/$RepoName" --public --description "Personal starting page and app launcher"
                    if ($LASTEXITCODE -ne 0) { throw "gh repo create failed." }
                }
            }
        } else {
            Write-Warning "GitHub CLI is installed but not logged in. Proceeding with Git credentials (run 'gh auth login' if push fails)."
            $hasGh = $false
        }
    }

    # Configure origin remote
    $existingOrigin = Get-NativeOutput { git remote get-url origin }
    if ([string]::IsNullOrWhiteSpace($existingOrigin)) {
        Invoke-Step "Adding remote 'origin' -> $remoteUrl" {
            git remote add origin $remoteUrl
            if ($LASTEXITCODE -ne 0) { throw "git remote add origin failed." }
        }
    } elseif ($existingOrigin -ne $remoteUrl) {
        Invoke-Step "Updating remote 'origin' -> $remoteUrl" {
            git remote set-url origin $remoteUrl
            if ($LASTEXITCODE -ne 0) { throw "git remote set-url origin failed." }
        }
    }

    # Stage all files
    Invoke-Step "Staging local files" {
        git add -A
        if ($LASTEXITCODE -ne 0) { throw "git add failed." }
        git status --short
    }

    # Commit if there are staged changes
    $hasStagedChanges = -not (Test-NativeCommand { git diff --cached --quiet })

    if ($hasStagedChanges) {
        if ([string]::IsNullOrWhiteSpace($CommitMessage)) {
            $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
            $CommitMessage = "Update $RepoName ($timestamp)"
        }
        Invoke-Step "Committing changes: $CommitMessage" {
            git commit -m $CommitMessage
            if ($LASTEXITCODE -ne 0) { throw "git commit failed." }
        }
    } else {
        Write-Host "No new file changes to commit." -ForegroundColor Yellow
    }

    # Push to GitHub
    Invoke-Step "Pushing to $remoteUrl ($Branch)" {
        git push -u origin $Branch
        if ($LASTEXITCODE -ne 0) { throw "git push failed." }
    }

    # Enable GitHub Pages from branch root if not already active
    if (-not $SkipPages -and $hasGh) {
        if (-not (Test-NativeCommand { gh api "repos/$Owner/$RepoName/pages" })) {
            Invoke-Step "Enabling GitHub Pages on '$Branch' (root)" {
                gh api -X POST "repos/$Owner/$RepoName/pages" -f "source[branch]=$Branch" -f "source[path]=/" | Out-Null
                if ($LASTEXITCODE -ne 0) {
                    Write-Warning "Could not enable GitHub Pages automatically. You can enable it under Settings -> Pages on GitHub."
                }
            }
        } else {
            Write-Host "GitHub Pages is already enabled." -ForegroundColor Green
        }
    }

    Write-Host ""
    Write-Host "Upload complete!" -ForegroundColor Green
    Write-Host "Repository : https://github.com/$Owner/$RepoName"
    Write-Host "Live Page  : https://$Owner.github.io/$RepoName/"
    Write-Host "(Note: GitHub Pages may take 1-2 minutes to publish after the first push.)" -ForegroundColor DarkGray
}
finally {
    Set-Location -Path $originalLocation
}
