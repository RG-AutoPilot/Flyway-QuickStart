# Phase 07: Set the baseline (SQL Server, Backup as Baseline)

Goal: Flyway can restore the baseline backup, and Test and Prod are marked as starting from it.

**From `project-profile.md` you need:** the baseline backup file and the database names.

**Rules for this phase:**
- You run only `flyway info -environment=shadow`.
- The user runs `flyway baseline` on Test and Prod. Never run it yourself, even if asked: say you're blocked from changing their deployment targets, and guide them instead.
- One question per message. End every message with exactly what to reply.

Explain in one line: "Your baseline backup is the starting point, so Flyway only deploys changes from here on."

## A. Prove Flyway can use the backup

Say: "I'll ask Flyway to restore your baseline into the Shadow database. It only touches Shadow and takes a minute or two." Run:

```powershell
flyway info -environment=shadow
```

Success: it shows Shadow at version 001.

| Error contains | Cause and fix |
|---|---|
| "Cannot open backup device" | `backupFilePath` in `flyway.toml` is a path on the SQL Server, not on their PC, and the SQL Server service account must be able to read it. A file name alone means the server's default backup folder. If the file was never made, the create-databases script didn't finish: set `Next: 04-create-sqlserver.md`. |
| permission denied, or the login can't create or restore databases | The login needs rights to restore databases. Open `playbook/troubleshoot.md`. |
| Anything else | Open `playbook/troubleshoot.md`. |

## B. Mark Test and Prod

They were restored from the same backup, so they're already at the starting point and only need marking. Ask them to run these in a terminal opened in this folder (PowerShell, Command Prompt or any other) or their AI tool's own terminal if it has one, **not in SSMS**. For a project in `flyway-projects/<Name>/`, they run `Set-Location flyway-projects\<Name>` first.

> It records that each database is at the baseline. It changes no tables.
>
> ```powershell
> flyway baseline -environment=Test -baselineVersion=001
> flyway baseline -environment=Prod -baselineVersion=001
> ```
>
> Success says "Successfully baselined schema with version: 001" for each. Reply **done**, or paste the error.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

When they say *done*, in `project-profile.md`:
- Set "Baseline set (Test and Prod marked)" to **done**.
- Set `Next: 08-first-migration.md`.

Tell them in one line that next they'll make a small change in Dev and Flyway will write the migration, and open that file.
