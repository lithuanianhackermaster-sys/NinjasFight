# Deploy to GitHub Pages script
param(
    [string]$source = "Ubload_to_github",
    [string]$branch = "gh-pages"
)

# Ensure git is available
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git is not installed or not in PATH. Aborting."; exit 1
}

$root = Resolve-Path .
Push-Location $root

# Create a temporary directory from worktree
$worktreeDir = Join-Path $root "gh_deploy_temp"
if (Test-Path $worktreeDir) { Remove-Item -Path $worktreeDir -Recurse -Force }

# Ensure dist exists
if (-not (Test-Path $source)) { Write-Host "Source path '$source' doesn't exist"; exit 1 }

# Add a new worktree for the branch (force if exists)
git worktree add -f "$worktreeDir" $branch

# Copy files
Copy-Item -Path (Join-Path $root $source)\* -Destination $worktreeDir -Recurse -Force

# Commit & Push
Set-Location $worktreeDir
git add -A
try {
    git commit -m "Deploy to gh-pages [auto]"
} catch {
    Write-Host "No changes to commit or commit failed: $_"
}

git push origin $branch --force

# Cleanup
Set-Location $root
try { git worktree remove --force "$worktreeDir" } catch {}

Pop-Location
Write-Host "Deployment complete."