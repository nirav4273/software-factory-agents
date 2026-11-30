# CLAUDE.md — Software Factory Plugin

This is the **Software Factory** — a two-layer automated pipeline that turns GitHub issues into pull requests.

```
You ←→ /planner   (research ideas, plan features, create GitHub issues)
              ↓ creates issues labeled `factory`
         /factory  (automated pipeline: spec → arch → build → qa → review → PR)
              ↓
         Draft PR on GitHub (you merge)
```

## Environment Requirement

This plugin requires `FACTORY_HOME` to be set in your shell environment, pointing to this directory. The install script sets it up automatically:

```bash
# Unix/macOS/WSL
./install.sh

# Windows (PowerShell)
.\install.ps1
```

If `FACTORY_HOME` is not set, run the install script first.

## Quick Start

```bash
# 1. Register a repo
/factory add owner/repo

# 2. Research an idea
/planner research "add user authentication" for owner/repo

# 3. Review the feature breakdown, then create issues
/planner create auth

# 4. Trigger the factory (or wait ≤10 min for cron)
/factory run owner/repo

# 5. Monitor progress
/factory monitor
```

## Commands

### `/planner` — planning layer
| Command | What it does |
|---|---|
| `/planner research <idea>` | Deep research on an idea before defining features |
| `/planner plan <slug>` | Break a research report into a feature list |
| `/planner create <slug>` | Create GitHub issues with `factory` label |
| `/planner create <slug> 1,2,3` | Create specific features only |
| `/planner list` | Show all research/plan files |
| `/planner status` | Planned vs built overview |

### `/factory` — automation layer
| Command | What it does |
|---|---|
| `/factory add owner/repo` | Register a repo; creates all required GitHub labels |
| `/factory run owner/repo` | Manually trigger pipeline on all open `factory` issues |
| `/factory watch` | Scan all repos (used by cron; zero AI if no issues) |
| `/factory monitor` | Live status table across all registered repos |
| `/factory dashboard` | Open the web dashboard (auto-refreshes every 60s) |
| `/factory status owner/repo 42` | Full history for one issue |

## Pipeline Stages

```
factory → factory:spec → factory:arch → factory:build → factory:validated → factory:reviewed → factory:done
```

| Stage | Agent | Output |
|---|---|---|
| Spec | `factory-pm` | Requirement spec posted as issue comment |
| Arch | `factory-architect` | Technical design posted as issue comment |
| Build | `factory-dev` | Code on branch `factory/issue-{N}` |
| QA | `factory-qa` | Tests generated + suite run results |
| Review | `factory-reviewer` | APPROVE/REQUEST_CHANGES posted to issue |
| PR | `factory-pr` | Draft PR created, issue linked |

## Adding a Repo

1. Clone the target repo locally
2. Run `/factory add owner/repo`
3. Edit `$FACTORY_HOME/config/repos.json` to set `local_path`, `test_cmd`, `lint_cmd`, `typecheck_cmd`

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

## Cron Setup (Linux/VPS/WSL)

```bash
# Ensure git identity is set
git config --global user.email "you@example.com"
git config --global user.name "Your Name"

# Add to crontab (crontab -e)
*/10 * * * * FACTORY_HOME=/path/to/plugin /path/to/plugin/scripts/watch.sh >> /var/log/factory.log 2>&1
```

## Architecture Notes

- **State lives in GitHub labels** — no external database needed
- **Config lives in `$FACTORY_HOME/config/repos.json`** — edit this to add/configure repos
- **Templates in `$FACTORY_HOME/templates/`** — `spec.md`, `design.md`, `pr.md` define document structure
- **Output in `$FACTORY_HOME/output/`** — research reports and feature plans are saved here
- **Agents in `.claude/agents/`** — each has a focused role and minimal tool access
- **Skills in `.claude/skills/`** — `factory/` and `planner/` are the entry points
