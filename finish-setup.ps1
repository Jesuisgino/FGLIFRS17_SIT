# Finish GitHub + Cursor Remote Control setup
# Run:  D:\Projects\cursor-workspace\finish-setup.ps1 -SkipSshKey

param(
    [switch]$SkipSshKey,
    [string]$GitHubUser = "Jesuisgino",
    [string]$RepoName = "FGLIFRS17_SIT"
)

$ErrorActionPreference = "Stop"
$repoPath = "D:\Projects\cursor-workspace"
$keyPub = "$env:USERPROFILE\.ssh\id_ed25519_github.pub"
$ssh = "C:\Program Files\Git\usr\bin\ssh.exe"
$remote = "git@github.com:${GitHubUser}/${RepoName}.git"

function Test-RemoteRepo {
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    git ls-remote origin 2>$null | Out-Null
    $ok = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $prevEap
    return $ok
}

Write-Host "`n=== Cursor + GitHub setup ===" -ForegroundColor Cyan
Write-Host "Workspace: $repoPath"
Write-Host ""

if (-not (Test-Path $keyPub)) {
    Write-Host "SSH public key not found at $keyPub" -ForegroundColor Red
    exit 1
}

if (-not $SkipSshKey) {
    Write-Host "1) Add this SSH key to GitHub (Settings -> SSH and GPG keys -> New SSH key):" -ForegroundColor Yellow
    Write-Host ""
    Get-Content $keyPub
    Write-Host ""
    Write-Host "   Open: https://github.com/settings/ssh/new" -ForegroundColor Gray
    Read-Host "Press Enter after you added the key on GitHub"
} else {
    Write-Host "1) SSH key step skipped (-SkipSshKey)" -ForegroundColor Gray
}

Write-Host "`n2) Test GitHub SSH..." -ForegroundColor Yellow
$prevEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$sshTest = (& $ssh -T git@github.com 2>&1 | Out-String).Trim()
$ErrorActionPreference = $prevEap
Write-Host $sshTest
if ($sshTest -notmatch "successfully authenticated") {
    Write-Host "SSH authentication failed." -ForegroundColor Red
    exit 1
}

Write-Host "`n3) Create GitHub repo and push..." -ForegroundColor Yellow
Set-Location $repoPath

$existing = git remote get-url origin 2>$null
if (-not $existing) {
    git remote add origin $remote
    Write-Host "Added remote: $remote"
}

if (Test-RemoteRepo) {
    git push -u origin main
} else {
    Write-Host ""
    Write-Host "Repo not found on GitHub yet. Create it here (empty repo, no README):" -ForegroundColor Yellow
    Write-Host "  https://github.com/new?name=$RepoName" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Waiting for repo to exist..."
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 5
        if (Test-RemoteRepo) {
            $ready = $true
            break
        }
        Write-Host ("  still waiting... " + ($i * 5) + "s")
    }
    if (-not $ready) {
        Write-Host "Timed out waiting for repo. Create it on GitHub, then run:" -ForegroundColor Red
        Write-Host "  git push -u origin main" -ForegroundColor Red
        exit 1
    }
    git push -u origin main
}

Write-Host "`n=== Done ===" -ForegroundColor Green
Write-Host "Next on PC:"
Write-Host "  - Open folder: D:\Projects\cursor-workspace in Cursor"
Write-Host "  - Settings -> Agents -> turn ON Remote Control"
Write-Host "  - In Agents chat: /remote-control then send a message"
Write-Host "Next on Android:"
Write-Host "  - Open https://cursor.com/agents and sign in"
Write-Host ""
