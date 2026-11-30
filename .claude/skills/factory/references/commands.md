# Factory Command Reference

## Commands

### `factory add <owner/repo>`
Register a repository with the factory.

1. Validate the repo exists: `gh repo view <owner/repo>`
2. Add entry to `$FACTORY_HOME/config/repos.json`
3. Create the `factory` label on GitHub if it doesn't exist:
   ```bash
   gh label create factory --repo <owner/repo> --color "0075ca" --description "Software factory queue" 2>/dev/null || true
   ```
4. Create all stage labels:
   ```bash
   for label in "factory:spec" "factory:arch" "factory:build" "factory:validated" "factory:reviewed" "factory:done" "factory:failed"; do
     gh label create "$label" --repo <owner/repo> --color "e4e669" 2>/dev/null || true
   done
   ```
5. Confirm: "✅ Registered <owner/repo>. Label 'factory' created. Ready."

---

### `factory run <owner/repo>`
Manually trigger the pipeline on all open `factory`-labeled issues in a repo.

1. Find the repo config in `repos.json`
2. Run the deterministic pre-check (see below)
3. For each unprocessed issue, invoke `factory-orchestrator` agent

> **Important:** `local_path` in `repos.json` is the **already-cloned** directory. Never clone it. The folder name may differ from the repo name — always trust the path as configured.

---

### `factory watch`
Scan ALL registered repos for new work. Used by the cron job.

For each repo in `$FACTORY_HOME/config/repos.json`:
1. Run the deterministic pre-check
2. For issues with new work, invoke `factory-orchestrator` per issue

**Deterministic pre-check** (zero AI if no work):
```bash
gh issue list \
  --repo <owner/repo> \
  --label factory \
  --state open \
  --json number,title,labels \
  --jq '[.[] | select(.labels | map(.name) | any(startswith("factory:")) | not)]'
```
Empty array → skip this repo entirely.

---

### `factory monitor`
Print current pipeline status for all registered repos.

For each repo:
```bash
gh issue list \
  --repo <owner/repo> \
  --label factory \
  --state open \
  --json number,title,labels,url \
  --jq '.[] | {number, title, labels: [.labels[].name | select(startswith("factory"))], url}'
```

Display as a formatted table:
```
FACTORY STATUS  <timestamp>
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
REPO              ISSUE   TITLE                   STAGE      STATUS
owner/repo        #12     Add user auth            build      🔄 running
owner/repo        #15     Fix query                (queued)   ⏳ waiting
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Active: N  Queued: N  Done today: N  Failed: N
```

Also export `$FACTORY_HOME/factory-status.json` for the web dashboard.

---

### `factory dashboard`
Open (or refresh) the web dashboard artifact at `$FACTORY_HOME/templates/dashboard.html`.

---

### `factory status <owner/repo> <issue-number>`
Show detailed pipeline history for a single issue (all labels + comments).

---

### `factory remove <owner/repo>`
Remove a repo from `$FACTORY_HOME/config/repos.json`.
