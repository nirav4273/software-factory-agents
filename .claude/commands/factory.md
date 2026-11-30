Run the software factory.

Usage:
- `/factory add owner/repo` — register a GitHub repo with the factory
- `/factory run owner/repo` — manually trigger the pipeline for all open factory issues
- `/factory watch` — scan all registered repos for new work (also run by cron)
- `/factory monitor` — show pipeline status across all repos
- `/factory dashboard` — open the live web dashboard
- `/factory status owner/repo 42` — detailed history for a single issue

Invokes the `factory` skill.
