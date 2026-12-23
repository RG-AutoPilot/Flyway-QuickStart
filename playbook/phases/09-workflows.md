# Phase 09: Try the workflows yourself

Goal: the user runs check, deploy, drift and undo on Test themselves, with you explaining each result.

**From `project-profile.md` you need:** the platform and the database names.

**Rules for this phase:**
- The user runs every command here, because each one changes or reads Test or Prod. Never run `migrate`, `undo` or `baseline` yourself, even if asked: say you're blocked from changing their deployment targets, and guide them instead. Never run `clean` or `repair`.
- They run commands in a terminal in this folder (or their AI tool's own terminal), not in their database tool.
- Never run SQL against their databases: give them the SQL and they run it.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

**A project in `flyway-projects/<Name>/`:** every command you give them starts with `Set-Location flyway-projects\<Name>` (once per terminal window). Report paths are then relative to that folder.

## A. Celebrate and choose

Celebrate in one line, then ask:

> Your Flyway project works. What next?
> 1. Try the everyday workflows yourself, with me guiding: check, deploy, catch drift and undo (default)
> 2. Skip them and set up a pipeline now
>
> Reply 1 or 2.

**2:** note in the profile that they skipped the workflows ("Workflows tried" row), set `Next: 10-pipeline.md`, and go there. They've already said yes, so ask its first question without *Not now*.

## B. The four workflows

One per message, in this order. Before each, say in one or two lines what it shows and what success looks like. Afterwards, read the report's `.json` where there is one (it sits next to the `.html`, same name), explain the result in two or three lines, and ask:

> 1. Next: <next workflow> (default)
> 2. Stop here
>
> Reply 1 or 2.

**Oracle:** leave `-code` out of every `check` command: the shared rules are T-SQL.

**PostgreSQL and MySQL:** `-code` works as it is, because `sqlfluff.cfg` uses the generic `ansi` dialect. If it reports parsing errors on valid code, set `dialect = postgres` or `dialect = mysql` there. In a project in `flyway-projects/<Name>/` that shares the file with other projects, copy `sqlfluff.cfg` into the project folder first, change the copy, and point the project's `rulesConfig` at it.

**1. Check before you deploy.** One report on what deploying would do: the pending migration, drift on Test, code review and the exact SQL that would run. Flyway builds it on the Check database, so Test doesn't change.

```powershell
flyway check -dryrun -changes -drift -code -environment=Test "-check.buildEnvironment=Check" "-reportFilename=reports/Test-check.html"; Invoke-Item reports/Test-check.html
```

On macOS use `; open <report>` and on Linux `; xdg-open <report>` instead of `Invoke-Item`. For drift, Flyway rebuilds Check at Test's version and compares Test with it, because `flyway.toml` names Check as the build environment. So even this first check is a full drift check, and Test should show none.

**2. Deploy.** It runs the pending migration on Test, then saves a snapshot of Test's structure: a record of exactly what was deployed. Drift checks can compare with it, but this project's compare with Check instead.

```powershell
flyway info migrate info -environment=Test "-migrate.saveSnapshot=true"
```

Success says "Successfully applied 1 migration", and the last table shows `002` as Success.

**3. Catch drift.** Give them one harmless change to run on Test in their database tool, outside Flyway: a nullable column on a real table from the schema model.
- SQL Server, PostgreSQL, MySQL: `ALTER TABLE <schema>.<table> ADD DriftDemo int NULL;` (run in SSMS or Azure Data Studio; psql or pgAdmin; mysql or MySQL Workbench)
- **Oracle:** `ALTER TABLE <table> ADD (DriftDemo NUMBER);` in SQL Developer or SQL*Plus

Then:

```powershell
flyway check -drift -environment=Test "-reportFilename=reports/Test-drift.html"; Invoke-Item reports/Test-drift.html
```

The report shows the column nobody deployed. Flyway also writes a `drift-resolution/` folder: `revertDrift.sql`, which would undo the drift, an "incorporate" script, which would keep it as a migration, and on SQL Server and Oracle a filter file. Say it's for reading only. It's git-ignored and emptied on every drift check. Its `V…` script never goes into `migrations/` as it is, even when its number matches the next migration's. They then drop the column the same way they added it. In real life, drift is brought into Dev as a migration, reverted, or accepted (library file 14, section 6).

**4. Undo, then deploy again.** Undo runs the `U` script Flyway wrote alongside the migration, taking Test back to 001:

```powershell
flyway info undo info -environment=Test "-undo.saveSnapshot=true"
```

Success says "Successfully undid 1 migration". Then they deploy again with the command in 2. Undo suits test environments; in production, the usual fix is a new migration.

## C. Prod

After the fourth, ask:

> Want to release it to Prod the same way? First the report, then the deployment.
> 1. Yes (default)
> 2. Not now
>
> Reply 1 or 2.

For 1, give the commands in full, one per message, so Prod's report doesn't overwrite Test's (Oracle: without `-code`):

```powershell
flyway check -dryrun -changes -drift -code -environment=Prod "-check.buildEnvironment=Check" "-reportFilename=reports/Prod-check.html"; Invoke-Item reports/Prod-check.html
```

```powershell
flyway info migrate info -environment=Prod "-migrate.saveSnapshot=true"
```

If they ask, Redgate's POC workflow page covers the same ground, plus `target` and `cherryPick`: https://documentation.red-gate.com/fd/flyway-poc-worfkflow-325421946.html

**Deploying from Flyway Desktop?** Warn them in one sentence first: if Desktop offers to "baseline and continue", stop and tell you rather than accept it. Test and Prod are already baselined, so that prompt means Desktop can't see their history, and accepting it could baseline at the wrong version (library file 08, section 18). If it appears, open `playbook/troubleshoot.md`.

## D. Flyway Desktop, then what next

When they finish or stop, offer Flyway Desktop: follow `phases/desktop.md`, then come back here.

Then ask:

> What next?
> 1. Set up a pipeline, so each new migration is checked and deployed to Test automatically (default)
> 2. That's all for now
>
> Reply 1 or 2.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Workflows tried (deploy, check, undo, drift)" to **done**, noting which ones they tried (and Prod, if they released it).
- **1:** set `Next: 10-pipeline.md`. They've already said yes, so ask its first question without *Not now*.
- **2:** set `Next: 11-wrap-up.md`.
