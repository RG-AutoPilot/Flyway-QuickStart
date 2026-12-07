---
name: flyway-troubleshoot
description: Diagnose a Flyway problem in this sandbox and, if it can't be fixed quickly, write a redacted support report for the user's Redgate SE or Support. Use when something fails, errors, hangs or looks wrong, when a setup step has failed twice, or when the user says "problem", "it broke", "error", "stuck", "not working" or "write this up for my SE".
---

# Flyway troubleshooting

Find the cause and get the user unstuck, or hand them a short, safe-to-share report. All rules in `AGENTS.md` apply.
- Diagnose read-only. Never run `migrate`, `undo`, `baseline`, `clean` or `repair`, and never suggest `clean` as a fix. If `repair` might be needed, explain what it changes and let the user decide.
- Never run SQL against their databases. Give them a script, and ask for the result (error text, never data).
- Use `flyway info` on `development` or `shadow` to test a connection, not `flyway testConnection`.
- Calm and clear: one question per message, and say what you're checking and why.
- Short: what's wrong in one plain sentence, then the fix or the choice. No headings or lists of what you know and don't know. Offer *more* for the detail.
- **Two tries, then hand over.** If a fix hasn't worked after two attempts, stop guessing and write the report.

## Method

1. **Collect five facts.** Take what you can from the conversation and read-only checks, and ask only for what's missing:
   - the exact error text
   - the command, or Desktop page and button
   - where it ran (this machine, Desktop, or a pipeline)
   - `flyway --version` from that place (Community means a licensing problem, whatever the error says)
   - whether it worked anywhere else
2. **Simplest cause first:**
   - wrong folder, or the wrong project: with projects in `flyway-projects/<Name>/`, a command run without `"-workingDirectory=flyway-projects/<Name>"` (or outside that folder) uses the main project's `flyway.toml`, and a pipeline with the wrong `PROJECT_PATH` deploys the wrong project. "Rules directory does not exist" in a subfolder project means its `rulesLocation` isn't `../../Rules`
   - old Flyway, or not signed in
   - an unquoted dotted argument in PowerShell
   - a database, schema or file name that's slightly off (on SQL Server, sample names carry a year, such as `AdventureWorks2022`; Oracle names are uppercase; PostgreSQL and MySQL sandbox names are lowercase)
   - a backup or dump the database server can't read. SQL Server: `backupFilePath` and `@SourceBackupFile` are paths on the server, not on the user's PC, and the SQL Server service account must be able to read them. Oracle: the `FLYWAY_DUMP` folder must exist on the database server. PostgreSQL and MySQL: the dump is read from `backups/` in this folder
   - a login without the rights it needs: on SQL Server, one that can't create or restore databases (Flyway restores the baseline into shadow, Check and Build); on Oracle, a schema user missing `IMP_FULL_DATABASE` or rights on `FLYWAY_DUMP`; on PostgreSQL and MySQL, a non-admin login running the create-databases script
   - the platform's own failure list first: `oracle.md` or `postgresql-mysql.md` in `.claude/skills/flyway-setup/`
3. **Route by symptom.** Open the file; don't answer from memory.

   | Symptom | Look in |
   |---|---|
   | `migrate`, `validate`, checksum, failed or ignored migration, baseline mismatch, drift | Library file 22 |
   | Install, sign-in, licence, Git, Desktop, proxy, SQL Server connection, runner | Library file 23 (ignore its `testConnection` line) |
   | Backup as Baseline, baseline script, restore | Library file 07; `Scripts/CreateSandboxDatabases.sql` (other platforms: their `CreateSandboxDatabases-*.sql`) |
   | `flyway.toml`, environments, filters, shadow | Library file 10 |
   | Desktop can't open the project: "TomlError: Unknown character 65279" | A hidden byte-order mark at the start of `flyway.toml`, usually from a file written with Windows PowerShell. Rewrite the file as UTF-8 without one (`SKILL.md`, "Writing files"), then they open the project again |
   | "A database snapshot cannot be created" (Msg 1823), or the shadow can't be built from a baseline script because of full-text objects | `SKILL.md`, "If a backup isn't possible": `Scripts/CreateSandboxDatabases-NoClone.sql` and a baseline script instead, with full-text objects left out |
   | `Cannot open database "<db>" requested by the login` | The sandbox databases don't exist on that server: the create-databases script didn't run there, or stopped before "Done." Back to `SKILL.md` step 4 |
   | "Cannot open backup device" on `<Prefix>_FlywayBaseline.bak` (operating system error 2 or 3), from shadow, Check or a pipeline | The baseline backup was never made on that server (the create-databases script didn't finish), or the URL points at another server or instance. Confirm with `flyway info -environment=shadow`, then back to `SKILL.md` step 4 |
   | `The TCP/IP connection to the host … has failed`, or a named instance such as `SQLEXPRESS` can't be reached | `SKILL.md` step 5, "Check the connection". In `flyway.toml` a named instance is written `;instanceName=<instance>`, never `<host>\<instance>` |
   | `flyway --version` complains about a setting in `flyway.toml` | Flyway is too old: update it, don't edit the file |
   | `Error parsing config file` (for example `Duplicate table`) in a project made with `flyway init` | The setup added a table header `init` had already written. Merge the keys into the existing table (`SKILL.md`, "Add a database project", item 5) |
   | Pipeline failure | `pipelines/README.md` and the tool's `README.md`; library files 11, 12 and 13 |
   | A pipeline can't sign in to the databases, though their own terminal can (for example `Login failed for user 'NT AUTHORITY\NETWORK SERVICE'`) | The runner or agent is installed as a service, so it runs as another Windows account. Run it as them in a terminal window (the tool's `README.md`), or give that account access. If `localhost` still fails on the runner, try the computer's name |
   | "cannot be loaded because running scripts is disabled on this system", from the CLI installer or a GitHub Actions step | Windows blocks PowerShell scripts by default. For the installer, run it with `powershell -ExecutionPolicy Bypass -File <script>` (`SKILL.md` step 2). For a runner, they run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once in PowerShell, as the account the runner uses, then start a fresh run. If it says Group Policy overrides that setting, their IT team decides |
   | A pipeline didn't start after a fix was pushed | It starts on a push only when `migrations/` or `flyway.toml` changes. They start a fresh run by hand (`SKILL.md` step 10, "After a fix"); a re-run repeats the old commit |
   | Oracle or Data Pump | `.claude/skills/flyway-setup/oracle.md` and the Redgate pages it links |
   | PostgreSQL or MySQL, `pg_dump`, `psql`, `mysqldump`, `mysql` | `.claude/skills/flyway-setup/postgresql-mysql.md` (its failure list) and the Redgate pages it links |
   | Unwanted `GRANT`/`DENY` in a diff or migration, or "changes" where only a made-up constraint or index name differs (`DF__…__1A2B3C4D`, `PK__…__F2AF558A…`) | Library file 10, comparison options: `ignorePermissions` and `ignoreSystemNamedConstraintAndIndexNames` (SQL Server). Ask before changing `flyway.toml`, then run the comparison again |
   | Desktop offers to "baseline and continue" on Test or Prod | Library file 08, section 18. Don't accept it: they're already baselined |
   | Flyway MCP server not responding | Library file 20, section 7 (the CLI works without it) |
   | Flyway MCP server registered but a tool errors, or you need its logs | Library file 23, section 12 (logs in `%localappdata%\Red Gate\Logs\Flyway`) |
4. **Fix.** Give the fix in a sentence. If they need to run something, give it to them and ask them to say when it's done.
5. **Verify** with the same check. Never say it's fixed just because a command ran.
6. **Go back:** "Shall we pick up where we left off?"

## Support report

Write it as a copyable block. Strip passwords, tokens, server, database and schema names (`<server>`, `<dev-db>`) and any data. Tell them you did, and ask them to look it over before sending it.

```
Flyway support report
Trying to: <one sentence>
What happened: <one or two sentences>
Command / Desktop action: <...>
Error (redacted): <...>
flyway --version: <...>
Database and kind: <SQL Server local / Azure SQL MI / Azure SQL DB / Oracle / PostgreSQL / MySQL, version>
Where it ran: <this machine / Desktop / pipeline>
Worked elsewhere?: <...>
Already tried: <...>
Last 20 lines of output, -X if possible (redacted): <...>
```

If they want it saved, write it to `support-report.md` (git-ignored). Send it to their Redgate SE or to https://productsupport.red-gate.com/. Offer to carry on with any step that doesn't depend on the problem.
