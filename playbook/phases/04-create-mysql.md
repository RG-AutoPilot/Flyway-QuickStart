# Phase 04: Create the sandbox databases (MySQL)

Goal: a dataless backup of their database in `backups/`, restored as `<name>_dev`, `_test` and `_prod`, plus empty `_shadow`, `_check` and `_build`.

**From `project-profile.md` you need:** the sandbox server, port and login; the source (database and its host, or dump file); the name.

**Rules for this phase:**
- You never run SQL or database tools against their databases. You fill in the script; they run the commands.
- Never put a password in a command or a file. The tools ask for it.
- Say what each command does before they run it, and what success looks like.

## A. Tools

They need `mysqldump` and `mysql` on this machine; both come with MySQL. If PowerShell doesn't recognise one, ask for the folder it's installed in and give the command with the full path, starting `& "…\mysql.exe"`. Don't search the machine.

Commands write to `backups/` in this folder; everything in it is git-ignored. Use `-r` for output files, never `>`: Windows PowerShell's `>` writes UTF-16, which the restore can't read.

## B. The dataless backup

"No data" means the dump holds table definitions, views and code, but no rows.

**Source is a database (on the sandbox server or another one):** ask them to run:

```powershell
mysqldump -h <source host> -P <port> -u <login> -p --no-data --routines --events --triggers --set-gtid-purged=OFF -r backups/<name>_schema.sql <source database>
```

On MariaDB, leave out `--set-gtid-purged=OFF`.

**They already have a dump:**
- A schema-only `.sql` file: it goes straight into `backups/`, named `<name>_schema.sql`.
- A dump with data: they restore it on the sandbox server their usual way first, then dump it as above.

Success: `backups/<name>_schema.sql` exists. Check for it yourself. If you can't see their files, ask them to run `Test-Path backups/<name>_schema.sql` and tell you whether it says `True`.

## C. The create-databases script

Replace every `<name>` in `Scripts/CreateSandboxDatabases-MySQL.sql` with the lowercase name, including the comments (MySQL scripts can't hold a variable database name). Tell them you did. Then ask them to run this in PowerShell in this folder:

```powershell
mysql -h <host> -P <port> -u <login> -p -e "source Scripts/CreateSandboxDatabases-MySQL.sql"
```

Explain in a few lines:
- It creates the six databases and restores the dataless backup into `<name>_dev`, `<name>_test` and `<name>_prod`, so all three start identical.
- `<name>_shadow`, `<name>_check` and `<name>_build` stay empty, for Flyway.
- It only reads the dump. It stops at the first error, and never touches a database that already exists.

Success ends with "Done. Tell your AI assistant." Ask them to reply **done**, or paste the error.

## D. If it fails

Simplest cause first. Give the one matching fix in one plain sentence.

| Error contains | Cause and fix |
|---|---|
| not recognized as the name of a cmdlet | Use the tool's full path, as in A. |
| Access denied for user, or can't connect | Check the host, port and login. |
| database exists | A leftover from an earlier try, or a name clash. Pick another name, or they drop the leftover sandbox databases themselves: give them the `DROP DATABASE` lines and check the names with them first. The same applies after any failure partway through. |
| `Access denied; you need … SUPER`, or a `DEFINER` error | Run it as an admin login (`root`). |
| `Unknown table 'COLUMN_STATISTICS'` (when dumping) | An older server dumped with a newer `mysqldump`: add `--column-statistics=0` to the `mysqldump` command. |
| Anything else | Open `playbook/troubleshoot.md`. |

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Baseline backup or dump file" to `backups/<name>_schema.sql`.
- Set "Sandbox databases created" to **done**.
- Set `Next: 05-connect-mysql.md`.

Tell them in one line: the databases are ready, and next you'll connect Flyway to them. Ask them to reply **next**.
