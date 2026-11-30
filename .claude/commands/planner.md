Research ideas and plan features for the software factory.

This is the user-facing planning layer. You talk to `/planner` to turn ideas into GitHub issues. The factory agents then automatically build those issues into pull requests.

Usage:
- `/planner research <idea> [for owner/repo]` — deep research on an idea before committing to features
- `/planner plan <slug>` — break a researched idea into a prioritised feature list
- `/planner create <slug>` — create GitHub issues for all features (labels them `factory`)
- `/planner create <slug> 1,2,3` — create issues for specific features only
- `/planner list` — show all research reports and feature plans from this session
- `/planner status` — show what's been planned vs built

Workflow:
1. `/planner research "add user authentication"` → research report
2. `/planner plan auth` → review feature list
3. `/planner create auth` → issues created, factory picks them up

Invokes the `planner` skill.
