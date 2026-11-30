# Software Factory — Claude Code Plugin

An automated GitHub issue → PR pipeline for Claude Code. Label an issue `factory`, and a team of AI agents will spec it, design it, build it, test it, review it, and open a draft PR — all without you touching a keyboard.

```
/planner research "add user auth"   →  research report
/planner plan auth                  →  feature list
/planner create auth                →  GitHub issues created
/factory run owner/repo             →  pipeline runs → draft PRs
```

## Requirements

- [Claude Code](https://claude.ai/code) CLI
- [GitHub CLI](https://cli.github.com) (`gh`) authenticated with repo access
- Git configured (`git config --global user.email` and `user.name`)

## Installation

### Option A — Standalone (recommended)

Use the plugin as its own Claude Code project. Run Claude Code from this directory.

**Windows (PowerShell):**
```powershell
.\install.ps1
```

**Unix / macOS / WSL:**
```bash
chmod +x install.sh scripts/watch.sh
./install.sh
```

This:
1. Creates `output/` and `config/` directories
2. Sets `FACTORY_HOME` environment variable to this directory
3. Initialises `config/repos.json` if it doesn't exist

Then run Claude Code from this directory:
```bash
cd /path/to/software-factory-plugin
claude
```

### Option B — Embed into an existing project

Copy the `.claude/` commands/agents/skills into another project so you can use `/factory` and `/planner` from within it.

**Windows:**
```powershell
.\install.ps1 -TargetProject C:\path\to\your\project
```

**Unix:**
```bash
./install.sh --target /path/to/your/project
```

`FACTORY_HOME` still points to this plugin directory — config, templates, and outputs live here regardless of which project you run Claude Code from.

## Setup a Repo

```bash
# 1. Register the repo (creates GitHub labels)
/factory add owner/repo

# 2. Set the local path in config/repos.json
```

Edit `config/repos.json`:
```json
{
  "repos": [{
    "owner": "you",
    "name": "my-project",
    "local_path": "/absolute/path/to/my-project",
    "base_branch": "main",
    "tech_stack": "Next.js, TypeScript",
    "test_cmd": "npm test",
    "lint_cmd": "npm run lint",
    "typecheck_cmd": "npx tsc --noEmit",
    "reviewers": []
  }]
}
```

## Usage

```bash
# Research an idea
/planner research "add CSV export" for owner/repo

# Review and create issues
/planner plan csv-export
/planner create csv-export

# Run the pipeline
/factory run owner/repo

# Monitor all repos
/factory monitor

# Open web dashboard
/factory dashboard
```

## Pipeline

Each issue moves through 6 stages tracked by GitHub labels:

```
factory → factory:spec → factory:arch → factory:build → factory:validated → factory:reviewed → factory:done
```

| Stage | Agent | Does |
|---|---|---|
| Spec | `factory-pm` | Writes requirement spec as issue comment |
| Arch | `factory-architect` | Writes technical design as issue comment |
| Build | `factory-dev` | Implements code on `factory/issue-N` branch |
| QA | `factory-qa` | Writes missing tests, runs test/lint/typecheck |
| Review | `factory-reviewer` | Reviews diff against spec, posts verdict |
| PR | `factory-pr` | Pushes branch, opens draft PR |

Failed stage → `factory:failed` label + error comment on issue.

## Cron (auto-run every 10 min)

```bash
# crontab -e
*/10 * * * * FACTORY_HOME=/path/to/plugin /path/to/plugin/scripts/watch.sh >> /var/log/factory.log 2>&1
```

The watch script has a **zero-AI pre-check** — it exits immediately if no issues are queued.

## Directory Structure

```
software-factory-plugin/
├── .claude/
│   ├── agents/          10 specialized AI agents
│   ├── commands/        /factory, /planner, /factory-dashboard
│   └── skills/          factory and planner skill implementations
├── config/
│   ├── repos.json       registered repos (edit this)
│   └── pipeline.json    pipeline settings
├── output/              research reports, feature plans (gitignored)
├── templates/           spec.md, design.md, pr.md, dashboard.html
├── scripts/
│   └── watch.sh         cron entry point
├── install.ps1          Windows setup
├── install.sh           Unix/macOS/WSL setup
├── CLAUDE.md            loaded by Claude Code when run from this dir
└── plugin.json          plugin manifest
```

## Environment Variable

All agents use `$FACTORY_HOME` to locate config and templates. The install scripts set this for you. If you move the plugin directory, re-run the install script.
