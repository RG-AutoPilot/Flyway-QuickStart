# Phase 03: About your database (PostgreSQL)

Goal: you know the sandbox server, the login, the source database or dump, its size and the six database names.

**From `project-profile.md` you need:** the platform (PostgreSQL, or a compatible one: cloud versions, EnterpriseDB, YugabyteDB, TimescaleDB).

**Rules for this phase:**
- Sandbox only: a server where they can create and drop databases. Never production.
- Never ask for, show or store a password.
- One question per message, with numbered answers and the default marked. Skip anything already answered. End every message with exactly what to reply.

## A. Sandbox server

Flyway runs on this computer, so the databases must go on a server this computer can reach. On Windows, say you're checking for PostgreSQL on this computer, then run:

```powershell
Get-Service -Name 'postgresql*'
```

If one is found, offer `localhost` and port 5432 as the default. Ask:

> Which PostgreSQL server should the sandbox databases go on? Pick one where you can create and drop databases. A free local install on your own machine is ideal; a dev/test server is fine too. Never production. What's its host name and port, and which login will you use?
>
> Reply with the host, port and login (for example `localhost`, `5432`, `postgres`). Only the login name: never type a password here. Flyway Desktop asks for it later.

An admin login (`postgres`) keeps the restore simple. Passwords never go in project files: Flyway Desktop saves the login when Flyway is connected, and you'll download Desktop for them then if it isn't installed. A managed cloud database is fine as the source; for the sandbox, a free local install is easiest. Record the server, port and login name (never the password) in the profile. Sign-in is always a database login with a password, which Flyway Desktop stores later.

## B. Your database

> Which existing database should the sandbox start from? It's only the source: Flyway reads its structure once and never changes it. The setup copies that structure, never the data, into a new **Dev** database, where you make changes. How shall we bring it in?
> 1. It's already on that server (default)
> 2. I have a dump file of it
> 3. It's on another server
> 4. I'd rather use a sample database
>
> Reply 1, 2, 3 or 4.

- **1 or 3:** ask for the exact name, as their database tool shows it. Never guess or shorten it. Record its host and port too, if they differ from the sandbox server.
- **2:** ask them to put the file in `backups/` in this folder and tell you its exact file name.
- **4:** Pagila. Its schema file is already a dataless backup. First check what Pagila's README asks for: PostgreSQL 18 or later, the `pgvector` extension, and a superuser role called `postgres`. If their server meets those, say you'll download it into `backups/` (git-ignored), then run:
  ```powershell
  New-Item -ItemType Directory -Force backups | Out-Null; Invoke-WebRequest https://raw.githubusercontent.com/devrimgunduz/pagila/master/pagila-schema.sql -OutFile backups\pagila_schema.sql -UseBasicParsing
  ```
  Record the source as "dump file `backups/pagila_schema.sql`", with `pagila` as the name.

  **If their server can't meet those, or Pagila fails to load, offer Chinook instead.** Warn them first: it creates a database called `chinook` and drops any existing one of that name. Say you'll download it into `backups/`, then run:
  ```powershell
  New-Item -ItemType Directory -Force backups | Out-Null; Invoke-WebRequest https://github.com/lerocha/chinook-database/releases/download/v1.4.5/Chinook_PostgreSql.sql -OutFile backups\Chinook_PostgreSql.sql -UseBasicParsing
  ```
  They run it in `psql` (it uses `\c`, so pgAdmin's query tool won't do):
  ```powershell
  psql -h <host> -p <port> -U <login> -d postgres -f backups/Chinook_PostgreSql.sql
  ```
  It loads sample rows too, which is fine: it's only the source, and the sandbox copies take its structure, never its data. Then treat it as answer 1, with `chinook` as the source.

It must have real tables. Never create an empty Dev database.

## C. Size

> Is it large or complex? For example thousands of objects, or references to other databases.
> 1. Yes
> 2. No (default)
> 3. Not sure
>
> Reply 1, 2 or 3.

- **Large:** the dump and restore take longer.
- **Complex:** after the capture, look for objects that depend on other databases, and ask whether to leave them out.
- If they mention a simpler database too, say it makes an easier first run, but don't push.

## D. Names

Propose lowercase names with underscores: `<name>_dev`, `<name>_test`, `<name>_prod`, `<name>_shadow`, `<name>_check` and `<name>_build`. PostgreSQL folds unquoted names to lowercase. One line each:
- **dev:** the development database, a copy of their source's structure. Changes are made there, and Flyway reads them to write migrations.
- **test, prod:** pretend deployment targets.
- **shadow, check, build:** empty scratch databases Flyway rebuilds whenever it needs to.

> Are these names OK?
> 1. Yes (default)
> 2. Use another name (tell me which)
>
> Reply 1, or the name you'd like.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Fill in the Choices rows: Server kind, Sign-in ("database login"), Source, Large or complex?, Baseline method ("baseline script"), Database names.
- Set "About your database" to **done**.
- Set `Next: 04-create-postgresql.md`.

Tell them in one line: next, they make a structure-only copy of their database and the sandbox databases. Ask them to reply **next**.
