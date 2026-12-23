# Phase 04: Create the sandbox databases (PostgreSQL)

Goal: a dataless backup of their database in `backups/`, restored as `<name>_dev`, `_test` and `_prod`, plus empty `_shadow`, `_check` and `_build`.

**From `project-profile.md` you need:** the sandbox server, port and login; the source (database and its host, or dump file); the name.

**Rules for this phase:**
- You never run SQL or database tools against their databases. You fill in the script; they run the commands.
- Never put a password in a command or a file. The tools ask for it.
- Say what each command does before they run it, and what success looks like.

## A. Tools

They need `pg_dump` and `psql` on this machine; both come with PostgreSQL. If PowerShell doesn't recognise one, ask for the folder it's installed in (for example `C:\Program Files\PostgreSQL\17\bin`) and give the command with the full path, starting `& "…\psql.exe"`. Don't search the machine.

Commands write to `backups/` in this folder; everything in it is git-ignored. Use `-f` for output files, never `>`: Windows PowerShell's `>` writes UTF-16, which the restore can't read.

## B. The dataless backup

"No data" means the dump holds table definitions, views and code, but no rows.

**Source is a database (on the sandbox server or another one):** ask them to run:

```powershell
pg_dump -h <source host> -p <port> -U <login> --schema-only --no-owner --no-privileges -f backups/<name>_schema.sql <source database>
```

`--no-owner --no-privileges` leave out the source's logins and grants, which the sandbox server won't have.

**They already have a dump:**
- A schema-only `.sql` file: it goes straight into `backups/`, named `<name>_schema.sql`. The Pagila sample is already there as `backups/pagila_schema.sql`, with `pagila` as the name.
- A custom-format dump (`.dump`, `.backup`): they turn it into a dataless script with:
  ```powershell
  pg_restore --schema-only --no-owner --no-privileges -f backups/<name>_schema.sql <file>
  ```
- A plain dump with data: they restore it on the sandbox server their usual way first, then dump it as above.

Success: `backups/<name>_schema.sql` exists. Check for it yourself. If you can't see their files, ask them to run `Test-Path backups/<name>_schema.sql` and tell you whether it says `True`.

## C. The create-databases script

Fill in the name at the top of `Scripts/CreateSandboxDatabases-PostgreSQL.sql` (the line `\set name '<name>'`, lowercase). Tell them you did. Then ask them to run this in PowerShell in this folder:

```powershell
psql -h <host> -p <port> -U <login> -d postgres -f Scripts/CreateSandboxDatabases-PostgreSQL.sql
```

It may ask for the password again when it switches database. Explain in a few lines:
- It restores the dataless backup as `<name>_dev`, then copies it as `<name>_test` and `<name>_prod`, so all three start identical.
- It creates empty `<name>_shadow`, `<name>_check` and `<name>_build` for Flyway.
- It only reads the dump. It stops at the first error, and never touches a database that already exists.

Success ends with "Done. Tell your AI assistant." Ask them to reply **done**, or paste the error.

## D. If it fails

Simplest cause first. Give the one matching fix in one plain sentence.

| Error contains | Cause and fix |
|---|---|
| not recognized as the name of a cmdlet | Use the tool's full path, as in A. |
| password authentication failed, or connection refused | Check the host, port and login. |
| already exist | A leftover from an earlier try, or a name clash. Pick another name, or they drop the leftover sandbox databases themselves: give them the `DROP DATABASE` lines and check the names with them first. The same applies after any failure partway through. |
| `must be owner of` | Run it as an admin login (`postgres`). |
| `could not open extension control file` | The database uses an extension the sandbox server doesn't have, such as PostGIS. They install it there, or ask their SE. |
| Anything else | Open `playbook/troubleshoot.md`. |

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Baseline backup or dump file" to `backups/<name>_schema.sql`.
- Set "Sandbox databases created" to **done**.
- Set `Next: 05-connect-postgresql.md`.

Tell them in one line: the databases are ready, and next you'll connect Flyway to them. Ask them to reply **next**.
