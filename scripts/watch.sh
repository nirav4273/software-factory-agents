#!/bin/bash
# Cron entry point for software factory.
# Runs every 10 minutes. Zero AI usage if no issues are queued.
#
# Crontab: */10 * * * * /path/to/software-factory-plugin/scripts/watch.sh >> /var/log/factory.log 2>&1

set -euo pipefail

FACTORY_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export FACTORY_HOME

# Ensure git identity is set (required for commits)
if [ -z "$(git config --global user.email 2>/dev/null)" ]; then
  echo "[factory] ERROR: git user.email not configured. Run: git config --global user.email 'you@example.com'"
  exit 1
fi

echo "[factory] $(date '+%Y-%m-%d %H:%M:%S') — running factory watch"
cd "$FACTORY_HOME"
claude /factory watch
echo "[factory] $(date '+%Y-%m-%d %H:%M:%S') — watch complete"
