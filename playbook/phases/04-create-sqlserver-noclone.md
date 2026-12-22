# Phase 04: Create the sandbox databases without a backup (SQL Server)

Use this when a dataless backup isn't possible: Azure SQL Database or Managed Instance, or the structure copy failed (for example Msg 1823 in a container). Flyway will write the starting point as a SQL script instead.

Goal: Dev, Test and Prod exist as full copies of the source database, and the empty Shadow, Check and Build exist.

**From `project-profile.md` you need:** the source, the database prefix, the server kind, and `has_full_text` (in "Server kind").

**Rules for this phase:**
- Sandbox only: on this route Dev, Test and Prod hold data, so the source must hold nothing sensitive.
- You fill in the script's values; the user runs it. You never run SQL against their databases. Never write your own script for this.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Say what changes

Say in one line: "Flyway will write your starting point as a SQL script instead of using a backup."

## B. Is the data sensitive?

On this route, Dev, Test and Prod are full copies of their database, data included, plus empty Shadow, Check and Build. A sample is fine. If it's their own database, ask first:

> On this route, Dev, Test and Prod hold a full copy of your database, data included. Does it hold anything sensitive?
> 1. No, carry on (default)
> 2. Yes
>
> Reply 1 or 2.

- **2:** suggest a sample database instead, or a dataless backup made by their DBA on the source server (Redgate's guide: https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database), which this route then copies as it is. Wait for their choice before going on.

## C. Make the databases

**On Azure:** they make the three copies (`<Prefix>_Dev`, `<Prefix>_Test`, `<Prefix>_Prod`) their usual way, such as the portal's **Copy**, and create the three empty databases (`<Prefix>_Shadow`, `<Prefix>_Check`, `<Prefix>_Build`). Ask them to reply **done**.

**Elsewhere:** fill in `Scripts/CreateSandboxDatabases-NoClone.sql` with the same source and prefix as the first script, and tell them you did. They run it in SSMS, connected to the sandbox server. It:
- backs up the source to a temporary file (copy-only, so their own backups are unaffected)
- restores that as Dev, Test and Prod
- creates the empty Shadow, Check and Build

> Success ends with "Done." and the temporary backup's path, which you can delete. Reply **done**, or paste the error.

## D. If it fails

| Error contains | Cause and fix |
|---|---|
| needs sysadmin | They need a server where they're an administrator, or a DBA runs it. |
| `@SourceDatabase was not found` | Use the exact name; the message lists similar names on the server. |
| "Cannot open backup device", operating system error 2 | No file by that name. Check the exact name, year included; move the file into the default backup folder and use the file name alone. |
| "Cannot open backup device", operating system error 5 | SQL Server can't read that folder (usually Downloads). Move the file into the default backup folder and use the file name alone. |
| The backup is from a newer SQL Server version | They need a sandbox server of the same version or newer. |
| Encrypted (TDE) backup, or not enough disk space | Ask a DBA for a dataless backup instead. |
| Anything else | Open `playbook/troubleshoot.md`. |

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Sandbox databases created" to **done**.
- Set "Baseline method" to `baseline script`.
- Set "Baseline backup or dump file" to `none (baseline script)`.
- Add to the decision log: `YYYY-MM-DD - baseline script instead of Backup as Baseline - <reason: Azure / structure copy failed>`.
- Set `Next: 05-connect-sqlserver.md`.

Tell them in one line that next you'll connect Flyway to the new databases, and open that file.
