# Software Factory Plugin — Windows Setup
# Run from the plugin directory: .\install.ps1
# Or install into another project: .\install.ps1 -TargetProject C:\path\to\project

param(
    [string]$TargetProject = ""
)

$PluginDir = $PSScriptRoot
$FactoryHome = $PluginDir

Write-Host ""
Write-Host "Software Factory Plugin — Setup" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# --- Create required directories ---
$dirs = @("output", "config")
foreach ($dir in $dirs) {
    $path = Join-Path $PluginDir $dir
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Force -Path $path | Out-Null
        Write-Host "  Created: $dir/" -ForegroundColor Green
    }
}

# --- Initialize repos.json if empty ---
$reposJson = Join-Path $PluginDir "config\repos.json"
if (-not (Test-Path $reposJson) -or (Get-Content $reposJson -Raw).Trim() -eq "") {
    '{"repos":[]}' | Set-Content $reposJson -Encoding utf8
    Write-Host "  Created: config/repos.json" -ForegroundColor Green
}

# --- Set FACTORY_HOME in user environment ---
[System.Environment]::SetEnvironmentVariable("FACTORY_HOME", $FactoryHome, "User")
Write-Host ""
Write-Host "  FACTORY_HOME set to: $FactoryHome" -ForegroundColor Yellow
Write-Host "  (saved to user environment — restart your terminal to pick it up)" -ForegroundColor Gray

# --- Embed mode: copy .claude/ into another project ---
if ($TargetProject -ne "") {
    if (-not (Test-Path $TargetProject)) {
        Write-Host ""
        Write-Host "  ERROR: Target project not found: $TargetProject" -ForegroundColor Red
        exit 1
    }

    $targetClaude = Join-Path $TargetProject ".claude"
    Write-Host ""
    Write-Host "  Installing into: $TargetProject" -ForegroundColor Cyan

    foreach ($subdir in @("agents", "commands", "skills")) {
        $src = Join-Path $PluginDir ".claude\$subdir"
        $dst = Join-Path $targetClaude $subdir
        if (Test-Path $src) {
            Copy-Item -Path "$src\*" -Destination $dst -Recurse -Force
            Write-Host "    Copied .claude/$subdir/" -ForegroundColor Green
        }
    }

    # Copy CLAUDE.md if the project doesn't have one yet
    $claudeMd = Join-Path $PluginDir "CLAUDE.md"
    $targetClaudeMd = Join-Path $TargetProject "CLAUDE.md"
    if ((Test-Path $claudeMd) -and (-not (Test-Path $targetClaudeMd))) {
        Copy-Item -Path $claudeMd -Destination $targetClaudeMd
        Write-Host "    Copied CLAUDE.md" -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "  Embed complete. FACTORY_HOME still points to: $FactoryHome" -ForegroundColor Yellow
    Write-Host "  Run Claude Code from $TargetProject — /factory and /planner will be available." -ForegroundColor Gray
}

Write-Host ""
Write-Host "Setup complete." -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Restart your terminal so FACTORY_HOME is available"
Write-Host "  2. Run Claude Code from this directory: $FactoryHome"
Write-Host "  3. Register a repo: /factory add owner/repo"
Write-Host "  4. Edit config/repos.json to set local_path for the repo"
Write-Host ""
