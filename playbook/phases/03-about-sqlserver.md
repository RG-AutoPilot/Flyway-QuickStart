# Phase 03: About your database (SQL Server)

Goal: you know the sandbox server, how they sign in, which database to start from, whether it's large or complex, and the six database names.

**From `project-profile.md` you need:** the platform (SQL Server), and any of the answers below they've already given.

**Rules for this phase:**
- Sandbox only: a server where they're an administrator and can create and delete databases. Never production.
- You never run SQL against their databases. Give them the query; they run it in SSMS or Azure Data Studio.
- One question per message, with numbered answers and the default marked. Accept bundled answers and skip anything already answered. End every message with exactly what to reply.

## A. Sandbox server

Flyway, and later the pipeline's runner, run on this computer, so the databases must go on a server this computer can reach. A server on this computer is simplest.

Say you're checking for SQL Server on this computer, then run:

```powershell
$env:COMPUTERNAME
Get-Service -Name 'MSSQLSERVER','MSSQL$*' -ErrorAction SilentlyContinue | Select-Object Name, Status
```

- `MSSQLSERVER` is `localhost`. `MSSQL$<instance>` is `localhost\<instance>`, such as `localhost\SQLEXPRESS` (a named instance; phase 05 writes it differently in Flyway's URLs). If there are several, list them all and ask which.
- **No service found:** look for SQL Server in Docker:
  ```powershell
  docker ps --format '{{.Names}} | {{.Image}} | {{.Ports}}' 2>$null
  ```
  A row whose image contains `mssql` is SQL Server. Note the container's name (for `docker cp`) and its port on this computer, the number before `->1433`. Offer `localhost` for port 1433, or `localhost,<port>` for another (in Flyway URLs, `localhost:<port>`).
- **No Docker:** check whether something is listening on SQL Server's usual port, which can mean WSL or another container tool:
  ```powershell
  Get-NetTCPConnection -LocalPort 1433 -State Listen -ErrorAction SilentlyContinue
  ```
  If so, offer `localhost`. If they say it's in a container you didn't find, ask for its port.

**Found:**

> I can see SQL Server on this computer (`<COMPUTERNAME>`): `<server name>`. Shall the sandbox databases go there?
> 1. Yes, this computer (default)
> 2. Another server (tell me its name)
>
> Reply 1, or 2 with the server's name.

If it's stopped, they start it in **Services**.

**Not found:**

> Which SQL Server should the sandbox databases go on? Pick one where you're an administrator and can create and delete databases. SQL Server Developer Edition on your own machine is ideal, and free; a dev/test server is fine too. Never production. What's its name?
>
> Reply with the server's name.

## B. Sign-in

> Do you sign in to it with Windows or a SQL login?
> 1. Windows (default)
> 2. SQL login
>
> Reply 1 or 2.

**2 (SQL login):** say in one line that passwords never go in project files, so Flyway Desktop will save the login when Flyway is connected. If the profile says Desktop isn't installed, add that you'll download it for them at that point.

## C. Check the connection and rights now

Before anything else depends on them, ask them to open a **new** connection to that server in SSMS or Azure Data Studio, signing in the way they just chose (in SSMS: **Connect**, **Database Engine**). An open connection keeps the login it started with, even after signing out and in again. Then they run:

```sql
SELECT @@SERVERNAME AS server_name, IS_SRVROLEMEMBER('sysadmin') AS is_admin, CASE WHEN @@VERSION LIKE '%Linux%' THEN 'Linux' ELSE 'Windows' END AS runs_on, FULLTEXTSERVICEPROPERTY('IsFullTextInstalled') AS has_full_text;
```

Success is their server's name and `is_admin` = 1. Ask them to tell you all four values.

- **`runs_on` = Linux:** usually a container. A backup file must be copied into the container (`docker cp <file> <container>:<folder>`), and you use its path inside the container. Say in one line that the structure copy in phase 04 often fails in containers, and that the setup has a ready way round it if it does.
- **`has_full_text` = 0** (usual in containers): the server can't build full-text indexes from a script (AdventureWorks has some). Note it in the profile. Backup as Baseline copies a database as it is rather than rebuilding it from scripts, so a database already on the server is worth trying either way. Full-text matters if the setup has to switch to the baseline-script route, which is common in containers. That's why, for a new sample on such a server, Chinook is the safer choice.
- **Can't connect:** open `playbook/troubleshoot.md`.
- **`is_admin` = 0:** they need a server where they're an administrator, or a DBA.

Note the kind of server:
- **Azure SQL Database or Managed Instance** can't back up to disk. They'll use the baseline-script route (see Finish).
- **Amazon RDS and Google Cloud SQL** don't give the sysadmin rights the script needs. Suggest Developer Edition on their own machine, with a backup of their database (option 3 in D).

## D. Your database

> Which existing database should the sandbox start from? It's only the source: Flyway reads its structure once and never changes it. The setup copies that structure, never the data, into a new **Dev** database: the development database, where you make changes and Flyway picks them up. How shall we bring it in?
> 1. It's already on that server (default)
> 2. I have a backup file (`.bak`) of it
> 3. It's on another server
> 4. I'd rather use a sample database
>
> Reply with a number.

- **1:** ask for its exact name, calling it the source database, never the dev database: "What's the exact name of the database to copy from, as SSMS shows it? It's only read. Your dev database will be a new copy of it." Never guess or shorten a name: samples carry a year, such as `AdventureWorks2022`. If the name is wrong, the script lists similar ones.
- **2:** ask them to move the `.bak` into the sandbox server's **default backup folder** and tell you its exact file name, copied rather than typed. You fill in the file name alone. To find the folder in SSMS: right-click the server in Object Explorer, **Properties**, **Database Settings**, then **Backup** under **Database default locations**. It looks like `C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\Backup`, and Windows asks for administrator permission to copy into it. A full path elsewhere works only if it's on the server (not their PC, unless their PC is the server) and the SQL Server service account can read it. Their Downloads folder almost never qualifies.
- **3:** they back it up the usual way (in SSMS: right-click the database, **Tasks**, **Back Up**), or ask their DBA. Then they copy the `.bak` to the sandbox server and continue as in 2. If the data is sensitive, a DBA can make a dataless backup on the source server instead, following Redgate's guide: https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database. The script treats it the same.
- **4:** ask:

> Which sample?
> 1. Chinook, a small music store with 11 tables, quickest to set up (default)
> 2. AdventureWorks, Microsoft's bigger sample with views and procedures
>
> Reply 1 or 2.

  - **Chinook:** say you'll download its script into `backups/` (git-ignored), then run:
    ```powershell
    New-Item -ItemType Directory -Force backups | Out-Null; Invoke-WebRequest https://github.com/lerocha/chinook-database/releases/download/v1.4.5/Chinook_SqlServer.sql -OutFile backups\Chinook_SqlServer.sql -UseBasicParsing
    ```
    Warn them it replaces any database called `Chinook` on that server. They open it in SSMS (**File > Open > File**; give them its full path), connect to the sandbox server and run it. It runs from their PC, so a server in a container needs no copying. Success: the Messages tab shows no red errors. When they say *done*, ask them to refresh **Databases** in Object Explorer (right-click, **Refresh**) and check that `Chinook` is listed. If it isn't, the script didn't run against that server: they run it again there. Then continue as in 1, with `Chinook` as the source.
  - **AdventureWorks:** it has full-text indexes, so if `has_full_text` was 0, suggest Chinook instead. Say you'll start the download in their browser, then run:
    ```powershell
    Start-Process https://github.com/Microsoft/sql-server-samples/releases/download/adventureworks/AdventureWorks2016.bak
    ```
    `AdventureWorks2016.bak` restores on every SQL Server the script supports (2016 SP2 and later). Microsoft's other versions are on https://learn.microsoft.com/en-us/sql/samples/adventureworks-install-configure; their file names all carry a year. Then continue as in 2, with `AdventureWorks2016.bak` as the file name.

It must have real tables. Never create an empty Dev database.

## E. Size

> Is it large or complex? For example thousands of objects, several filegroups, or references to other databases or linked servers.
> 1. Yes
> 2. No (default)
> 3. Not sure
>
> Reply 1, 2 or 3.

Backup as Baseline handles both; it's built for this. Use the answer to set expectations:
- **Large:** copying and restoring take longer.
- **Complex:** after the capture (phase 06), you'll look for objects that depend on other databases or linked servers, and ask whether to leave them out.
- If they mention a simpler database too, say it makes an easier first run (Redgate's POC advice), but don't push.

## F. Names

Propose `<Name>_Dev`, `<Name>_Test`, `<Name>_Prod`, `<Name>_Shadow`, `<Name>_Check` and `<Name>_Build`, and ask whether those are OK. One line each:
- **Dev** is the development database, a copy of their source database: developers make changes there, and Flyway reads those changes to write migrations.
- **Test** and **Prod** are pretend deployment targets.
- **Shadow**, **Check** and **Build** are scratch databases Flyway restores from your baseline.

> Shall we use these names?
> 1. Yes (default)
> 2. No, use this prefix instead (type it)
>
> Reply 1, or 2 with the prefix.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`, fill in the choices: "Server kind" (with full-text yes/no), "Sign-in", "Source", "Large or complex?", "Database names". Set "About your database" to **done**.

Set the `Next:` line:
- Azure SQL Database or Managed Instance: set "Baseline method" to `baseline script`, then `Next: 04-create-sqlserver-noclone.md`.
- Anything else: set "Baseline method" to `Backup as Baseline`, then `Next: 04-create-sqlserver.md`.

Tell them in one line that next you'll prepare the script that creates the sandbox databases, and open that file.
