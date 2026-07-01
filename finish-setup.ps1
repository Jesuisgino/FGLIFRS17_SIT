# Finish GitHub + Cursor Remote Control setup
# Run in PowerShell:  D:\Projects\cursor-workspace\finish-setup.ps1

$ErrorActionPreference = "Stop"
$repoPath = "D:\Projects\cursor-workspace"
$gh = "D:\opt\gh\bin\gh.exe"
$keyPub = "$env:USERPROFILE\.ssh\id_ed25519_github.pub"

Write-Host "`n=== Cursor + GitHub setup ===" -ForegroundColor Cyan
Write-Host "Workspace: $repoPath"
Write-Host ""

if (-not (Test-Path $keyPub)) {
    Write-Host "SSH public key not found at $keyPub" -ForegroundColor Red
    exit 1
}

Write-Host "1) Add this SSH key to GitHub (Settings -> SSH and GPG keys -> New SSH key):" -ForegroundColor Yellow
Write-Host ""
Get-Content $keyPub
Write-Host ""
Write-Host "   Open: https://github.com/settings/ssh/new" -ForegroundColor Gray
Read-Host "Press Enter after you added the key on GitHub"

Write-Host "`n2) Sign in to GitHub CLI (browser will open)..." -ForegroundColor Yellow
& $gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --web

Write-Host "`n3) Create GitHub repo and push..." -ForegroundColor Yellow
Set-Location $repoPath

$existing = git remote get-url origin 2>$null
if (-not $existing) {
    & $gh repo create cursor-workspace --private --source=. --remote=origin --push
} else {
    Write-Host "Remote already set: $existing"
    git push -u origin main
}

Write-Host "`n4) Test GitHub SSH..." -ForegroundColor Yellow
& "C:\Program Files\Git\usr\bin\ssh.exe" -T git@github.com 2>&1

Write-Host "`n=== Done ===" -ForegroundColor Green
Write-Host "Next on PC:"
Write-Host "  - Open folder: D:\Projects\cursor-workspace in Cursor"
Write-Host "  - Settings -> Agents -> turn ON Remote Control"
Write-Host "  - In Agents chat: /remote-control then send a message"
Write-Host "Next on Android:"
Write-Host "  - Open https://cursor.com/agents and sign in"
Write-Host ""
