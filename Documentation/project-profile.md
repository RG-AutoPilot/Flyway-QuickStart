# Setup progress and decisions

Your AI assistant fills this in as you go, so you can stop and pick up later. Never put passwords, tokens or data here: this file is committed to Git.

## Progress

Next: 00-detect-state.md

| Phase | Status | Notes |
|---|---|---|
| Welcome and Flyway check | not started | |
| Architecture design (optional) | not started | |
| About your database | not started | |
| Sandbox databases created | not started | |
| Flyway connected (`flyway.toml`) | not started | |
| Schema model captured | not started | |
| Baseline set (Test and Prod marked) | not started | |
| First migration generated | not started | |
| Workflows tried (deploy, check, undo, drift) | not started | |
| Pipeline (optional) | not started | |
| Wrap-up | not started | |

## Choices

| Question | Answer |
|---|---|
| Starting point (new sandbox / existing project: its folder, target and report environments) | |
| Database platform (SQL Server / Oracle / PostgreSQL / MySQL / other: name it) | |
| Server kind (machine or VM / container / Azure SQL MI / Azure SQL Database / other; full-text: yes / no) | |
| Sign-in (Windows / SQL or database login) | |
| Source (database on the server / backup or dump file / sample) | |
| Large or complex? | |
| Baseline method (Backup as Baseline / Data Pump / baseline script) | |
| Baseline backup or dump file (path as the server sees it) | |
| Database names | |
| Things Flyway ignores (filters) | |
| Pipeline (tool; on this machine or the team's; where the code and the pipeline file live) | |

## Decision log

Format: `YYYY-MM-DD - decision - why`

- (none yet)

## Other projects in this repo

Each further database is its own Flyway project in `flyway-projects/<Name>/`, with its own `project-profile.md` and pipeline. Say *new project* to add one.

| Folder | Platform | Status |
|---|---|---|
| (none yet) | | |
