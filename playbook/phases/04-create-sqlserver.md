# Phase 04: Create the sandbox databases (SQL Server)

Goal: the dataless baseline backup exists, Dev, Test and Prod are restored from it, and the empty Shadow, Check and Build exist.

**From `project-profile.md` you need:** the source (database name or `.bak` file name), the database prefix and the server.

**Rules for this phase:**
- You fill in the script's values. The user runs it in SSMS or Azure Data Studio. You never run SQL against their databases.
- Never write your own version of this script.
- One question per message. End every message with exactly what to reply.

## A. Fill in the script

Fill in the values at the top of `Scripts/CreateSandboxDatabases.sql`:
- `@SourceDatabase` (a database on the server) **or** `@SourceBackupFile` (a `.bak` file name). Leave the other one empty.
- `@Prefix`
- `@BaselineBackupFile`: default `<Prefix>_FlywayBaseline.bak`, which lands in the server's default backup folder.

Tell them you did.

## B. They run it

Ask them to open `Scripts/CreateSandboxDatabases.sql` in SSMS or Azure Data Studio, connect to the sandbox server and run it. Explain in a few lines:
- It makes a **dataless backup** of their database: a structure-only copy made with `DBCC CLONEDATABASE`, backed up to a file. That's the baseline Flyway restores whenever it needs a clean starting point, through its `backup` provisioner, which Redgate labels preview. Redgate's guide to using a backup as a baseline, which this step follows: https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database
- It restores the baseline as Dev, Test and Prod, and creates empty Shadow, Check and Build.
- Starting from a `.bak` with data, it restores that temporarily, copies the structure, then drops it.
- It never changes their database or backup file, and never overwrites an existing database.

> Success ends with "Done." in the Messages tab. Reply **done**, or paste the error.

You don't need the baseline path it prints: phase 05 uses the `@BaselineBackupFile` value you filled in.

## C. If it fails

Start with the simplest cause. Give the one matching fix in one plain sentence; they run the script again.

| Error contains | Cause and fix |
|---|---|
| needs sysadmin | They need a server where they're an administrator, or a DBA runs it. |
| `@SourceDatabase was not found` | Use the exact name; the message lists similar names on the server. |
| "Cannot open backup device" on their `.bak`, operating system error 2 | No file by that name. Check the exact name, year included. Then move the file into the default backup folder and use the file name alone. |
| "Cannot open backup device" on their `.bak`, operating system error 5 | SQL Server can't read that folder (usually Downloads). Move the file into the default backup folder and use the file name alone. |
| "Cannot open backup device" on the baseline | Use a file name alone for `@BaselineBackupFile`, or a folder the service account can write to. |
| The backup is from a newer SQL Server version | They need a sandbox server of the same version or newer. |
| Encrypted (TDE) backup, or not enough disk space for the temporary restore | Ask a DBA for a dataless backup instead. |
| "A database snapshot cannot be created" (Msg 1823), often with operating system error 31 | The server's data folder can't hold the snapshot the structure copy needs. Common with SQL Server in a container whose data folder is a Windows folder mounted into it. Don't try to fix the server. Say so in one line and switch route: set "Baseline method" to `baseline script` and `Next: 04-create-sqlserver-noclone.md`. |
| Anything else | Open `playbook/troubleshoot.md`. |

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

When they say *done* (the script ended with "Done."), in `project-profile.md`:
- Set "Sandbox databases created" to **done**.
- Set "Baseline backup or dump file" to the `@BaselineBackupFile` value.
- Set `Next: 05-connect-sqlserver.md`.

Tell them in one line that next you'll connect Flyway to the new databases, and open that file.
