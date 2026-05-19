# Creates public repo tiktok-automation-legal and enables GitHub Pages
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$repoName = "tiktok-automation-legal"
$gh = Get-Command gh -ErrorAction SilentlyContinue
if (-not $gh) {
    Write-Host "Install GitHub CLI: winget install GitHub.cli"
    exit 1
}

gh auth status 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Log in to GitHub (browser will open)..."
    gh auth login -h github.com -p https -w
}

$user = gh api user -q .login
Write-Host "GitHub user: $user"

if (-not (Test-Path ".git")) {
    git init
    git branch -M main
}

git add -A
git commit -m "Add terms and privacy pages for TikTok developer app" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Nothing new to commit (or already committed)."
}

$exists = gh repo view "$user/$repoName" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Creating public repo $user/$repoName ..."
    gh repo create $repoName --public --source=. --remote=origin --push
} else {
    Write-Host "Pushing to existing repo..."
    git push -u origin main
}

Write-Host "Enabling GitHub Pages..."
gh api -X POST "repos/$user/$repoName/pages" -f "build_type=legacy" -f "source[branch]=main" -f "source[path]=/" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "If Pages already exists, enable manually: Repo -> Settings -> Pages -> main / root"
}

$base = "https://$user.github.io/$repoName"
Write-Host ""
Write-Host "Done. Enable may take 1-3 minutes."
Write-Host ""
Write-Host "Web/Desktop URL:     $base/"
Write-Host "Terms of Service:    $base/terms.html"
Write-Host "Privacy Policy:      $base/privacy.html"
