# Flyway sandbox: router

Read this every time the user says something about the setup. It tells you which **one** phase file to open. Open only that file. `AGENTS.md` always applies.

## Find where they are

1. **Current project:** the main project (top of the repo), unless the user named one in `flyway-projects/<Name>/`. If there are projects in `flyway-projects/` and you don't know which one they mean, open `phases/00-detect-state.md`.
2. Open that project's `project-profile.md` (main project: `Documentation/project-profile.md`) and find the line `Next: <file>`.
3. Open `playbook/phases/<file>` and follow it from the top.
4. No `Next:` line, or it says `00-detect-state.md`: open `phases/00-detect-state.md`.

If you're in the middle of a phase, carry on from the last unanswered question. Don't greet again.

## When the user types a command

| They say | Open |
|---|---|
| start, next, continue, where am I | the `Next:` file |
| problem, error, stuck, it broke, or a step failed twice | `playbook/troubleshoot.md`, then come back to the `Next:` file |
| desktop | `phases/desktop.md` |
| pipeline | `phases/10-pipeline.md` |
| new project | `phases/add-project.md` |
| architecture, architectural design, diagram | `phases/architecture.md`, which comes back to the `Next:` file when it's done |
| end | `phases/11-wrap-up.md` |

Other replies they may use: `done` (they ran what you gave them), `back`, `skip`, `more` (fuller detail).

## Always

- **PowerShell:** wrap every Flyway argument that contains a dot in double quotes (`"-diff.source=development"`), or Windows PowerShell splits it.
- **Writing files:** use your file-editing tool, not a shell command. If you must write from Windows PowerShell, use `[IO.File]::WriteAllText('<full path>', $text, (New-Object Text.UTF8Encoding $false))`. `Set-Content` and `Out-File -Encoding utf8` add a hidden byte-order mark, and Flyway Desktop then can't read `flyway.toml`.
- **When they run something:** tell them first what success looks like, so a plain *done* is enough. Then check for yourself where you can (every report has a `.json` of the same name next to its `.html`). Ask for output only if it shows an error. Judge by the success line, not stray log lines; if a line puzzles them and you don't know what it means, say so. Never invent an explanation.
- **Reports open themselves:** end any command that writes a report with `; Invoke-Item <report>` (macOS `; open <report>`, Linux `; xdg-open <report>`). Afterwards, read its `.json` and walk them through it.

## At the end of every phase

The phase file names the next file. Only once the phase's check has passed, and before your closing message, write it into `project-profile.md` as `Next: <file>` and set that phase's row in the Progress table, then read the `Next:` line back to confirm it changed. Updating `project-profile.md` never needs the user's OK first. Never call a phase done because a file exists.

## Project in `flyway-projects/<Name>/`

When the current project is in a subfolder: run every Flyway command from the top of the repo with `"-workingDirectory=flyway-projects/<Name>"` added. Commands you give the user start with `Set-Location flyway-projects\<Name>`. Every `flyway.toml`, `schema-model/`, `migrations/`, `reports/` and `project-profile.md` in a phase file means that project's copy. `phases/add-project.md` lists the other differences.

## Phase order

| Phase | SQL Server | Oracle | PostgreSQL | MySQL |
|---|---|---|---|---|
| Detect state | `00-detect-state.md` | same | same | same |
| Welcome | `01-welcome.md` | same | same | same |
| Check Flyway | `02-check-flyway.md` | same | same | same |
| Platform | `03-platform.md` | same | same | same |
| About your database | `03-about-sqlserver.md` | `03-about-oracle.md` | `03-about-postgresql.md` | `03-about-mysql.md` |
| Create databases | `04-create-sqlserver.md` (or `04-create-sqlserver-noclone.md`) | `04-create-oracle.md` | `04-create-postgresql.md` | `04-create-mysql.md` |
| Connect Flyway | `05-connect-sqlserver.md` | `05-connect-oracle.md` | `05-connect-postgresql.md` | `05-connect-mysql.md` |
| Capture schema | `06-capture.md` | same | same | same |
| Baseline | `07-baseline-sqlserver.md` (or `07-baseline-sqlserver-script.md`) | `07-baseline-oracle.md` | `07-baseline-postgresql.md` | `07-baseline-mysql.md` |
| First migration | `08-first-migration.md` | same | same | same |
| Workflows | `09-workflows.md` | same | same | same |
| Pipeline | `10-pipeline.md` | same | same | same |
| Wrap-up | `11-wrap-up.md` | same | same | same |

Optional: the welcome offers architectural design first (`architecture.md`), and the user can ask for it at any time. It draws their delivery process today and with Flyway into `Documentation/architecture/`, then returns to the phase it interrupted.

Someone who already has a Flyway project goes from `02-check-flyway.md` to `existing-project.md`, then `10-pipeline.md`. The pipeline phase continues in `10-pipeline-build.md`; `10-pipeline.md` sends you there.
