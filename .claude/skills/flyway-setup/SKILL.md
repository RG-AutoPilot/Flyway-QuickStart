---
name: flyway-setup
description: Guided setup of a Flyway project on the user's own SQL Server, Oracle, PostgreSQL or MySQL database, starting from a dataless (structure-only) backup (Backup as Baseline on SQL Server, a Data Pump dump on Oracle, a schema-only dump plus a Flyway-written baseline script on PostgreSQL and MySQL), then hands-on tests of deploy, check, drift and undo. Use when the user says "start", "get started", "set up Flyway", "next" or "where am I", or asks to continue the setup.
---

# Flyway sandbox setup

Goal: someone new to Flyway sets up a Flyway project on **their own database**, using a **backup as the baseline**. Then they deploy, check, catch drift and roll back a change themselves. About an hour. The shape follows Redgate's Flyway AutoPilot (Backup & Running) and POC checklist, cut to the minimum. All rules in `AGENTS.md` apply throughout.

How it fits together (explain only when it helps):
- A dataless backup of their database (structure only, no data) is the **baseline**: the starting point Flyway builds on.
- Dev, Test and Prod are restored from it, so they start identical.
- Shadow, Check and Build are scratch databases. Flyway restores them from the same backup whenever it needs a clean start.
- Their changes in Dev become migrations on top of the baseline.

## One repo, several database projects

The repo can hold one Flyway project per database:
- **The main project** is at the top of the repo: `flyway.toml`, `schema-model/`, `migrations/`, with its progress in `Documentation/project-profile.md`.
- **Each further project** is in `flyway-projects/<Name>/`, made with `flyway init` (see "Add a database project" below). It has its own `flyway.toml`, `flyway.user.toml`, `schema-model/`, `migrations/`, filter file, `reports/`, `project-profile.md` and pipeline.
- **Shared by all of them:** `Rules/`, `sqlfluff.cfg`, `Scripts/`, `backups/` and the pipeline templates in `pipelines/`.

You work on one project at a time, the **current project**. Wherever this playbook names `flyway.toml`, `flyway.user.toml`, `schema-model/`, `migrations/`, `Filter.scpf`, `reports/` or `project-profile.md`, it means the current project's copy. When the current project is in `flyway-projects/<Name>/`:
- Run every Flyway command from the top of the repo with `"-workingDirectory=flyway-projects/<Name>"` added. Flyway then reads that folder's `flyway.toml` and resolves every relative path (migrations, schema model, filter, rules, reports) from there.
- Commands you give the user start with `Set-Location flyway-projects\<Name>` (once per terminal window), then run as written. Report paths such as `reports\…` are then relative to the project folder.
- In Flyway Desktop, they open `flyway-projects\<Name>\flyway.toml`.
- Its pipeline is its own file, pointed at its folder (step 10).

## Detect state first

**Right folder?** `AGENTS.md` and the main project's `flyway.toml` must be at the top of your working folder. If they're in a subfolder, stop and ask them to open that folder itself in their AI tool and say *start* again. Its instructions and the Flyway MCP server load from there, and every path in this playbook is relative to it.

**Which project?** List the projects: the main one, plus every `flyway-projects/*/flyway.toml`. With only the main one, it's the current project. With more, read each one's `project-profile.md` and ask: "Which project shall we work on?
1. <main project's name> (top of the repo)
2. <Name> (`flyway-projects/<Name>`)
…
N. Add a new database project"
Make the default the unfinished one worked on most recently. If they asked for a new project, go to "Add a database project".

Read the current project's `project-profile.md`, the `[environments.*]` in its `flyway.toml`, its `schema-model/` and `migrations/`.

**Someone else's settings?** This folder may be a copy of another person's project. If `flyway.toml` already has environments, take the server from the development URL and compare it with this machine's name (`$env:COMPUTERNAME` on Windows, `hostname` on macOS and Linux; say first that you're checking the computer's name). `localhost`, `127.0.0.1` and `.` count as this machine. If it names another machine, don't assume either way. Ask: "This project already has settings for the server `<server>`, which isn't this computer. Are they yours, for example a dev/test server you use?
1. Yes, they're mine, carry on
2. No, start fresh (default)"
- **1:** carry on as below.
- **2:** say what you'll clear: the progress and choices in `project-profile.md`, the environments in `flyway.toml`, and the files in `schema-model/` and `migrations/`. They stay in the Git history. With their OK, set every phase back to "not started" and empty the choices and decision log. In `flyway.toml`, replace every `[environments.*]` section, and the comment block above them, with one line: `# ENVIRONMENTS - intentionally empty. Your AI assistant adds them with you during setup.` Step 5 replaces it later. Delete everything in `schema-model/` and `migrations/` except `.gitignore`. Then go to Welcome.

- Fresh: go to Welcome.
- Partway: first make sure it's **their** setup, on a server **this computer** can reach. This folder is a Git repo, so it can hold someone else's half-finished setup. Run `flyway info -environment=development`.
  - **It connects:** welcome them back, say in one line what's done and what's next, and ask to carry on. If the profile says they started from an existing project, carry on with "If they already have a Flyway project".
  - **It doesn't connect, or Flyway isn't installed yet:** don't trust the profile. Ask: "This folder already holds a setup for `<server>` (databases `<names>`). Is that one you made? 1 No, start fresh (default) 2 Yes, it's mine". For 1, say what you'll clear, and with their OK clear it: the environments in `flyway.toml`, the files in `schema-model/` and `migrations/` (keep each folder's `.gitignore`), and the profile's progress and choices. Then go to Welcome. For 2, follow the troubleshoot skill to reconnect.
- Invoked again mid-conversation: continue from the last unanswered question. Don't greet again.

Never call a step done because a file exists. At the end of each phase, update `project-profile.md`: edit rows in place, record true facts only, no secrets.

**PowerShell:** wrap every Flyway argument that contains a dot in double quotes (`"-diff.source=development"`), or Windows PowerShell splits it. Run commands from the top of the repo, adding `"-workingDirectory=flyway-projects/<Name>"` when the current project is in a subfolder.

**Writing files:** use your file-editing tool, not a shell command. If you must write a file from Windows PowerShell, write UTF-8 without a byte-order mark: `[IO.File]::WriteAllText('<full path>', $text, (New-Object Text.UTF8Encoding $false))`. `Set-Content` and `Out-File -Encoding utf8` add a hidden mark at the start of the file. Flyway Desktop then can't read `flyway.toml` ("Unknown character 65279"), even though the CLI can.

**When they run something,** tell them first what success looks like, so a plain *done* is enough. Then check for yourself where you can: read what it wrote (every report has a `.json` file of the same name next to its `.html`), or run your own read-only command against development or shadow. Ask them to paste output only if it shows an error or doesn't match what you said they'd see. Judge a command by its success line and what it wrote, not by stray log lines. If a line puzzles them, such as "Flushing events timed out" after a command that otherwise worked, and neither the library nor Redgate's docs explain it, say plainly that you don't know what it means and that the result is what counts. Never invent an explanation.

**Reports open themselves.** End any command you give them that writes a report with `; Invoke-Item <report>`, so it opens in their default browser as soon as Flyway finishes. On macOS use `; open <report>`, and on Linux `; xdg-open <report>`. Afterwards, read its `.json` and walk them through what it found.

## 1. Welcome

Short and warm. Cover:
- We'll set up Flyway on a copy of **your own database's structure** (no data), on a server you control. Nothing touches your real databases.
- By the end, you'll have a Flyway project and a migration Flyway wrote for you, ready for you to try deploying, checking, drift and undo yourself. A pipeline is an optional extra.
- Progress is saved, so you can stop any time, and questions are welcome at any point.

Ask: "Do you already have a Flyway Enterprise project set up?
1. No, let's set one up (default)
2. Yes, take me straight to setting up a pipeline for it (Flyway Desktop's Sample project counts)
3. Yes, but I'd still like to try the sandbox"

- **1 or 3:** carry on. Don't mention pipelines again until the end.
- **2:** check Flyway as below, then go to "If they already have a Flyway project".

## 2. Check Flyway (quietly)

Say you're checking Flyway is installed, then run `flyway --version`.
- **Not found:** ask them to run this in PowerShell in this folder. It installs the Flyway CLI to `C:\FlywayCLI` for their user. `-ExecutionPolicy Bypass` lets this one script run on a PC that blocks PowerShell scripts, which is Windows' default. Then restart the terminal and the AI tool:
  `$env:FLYWAY_PATH_LOCATION='User'; powershell -ExecutionPolicy Bypass -File .\Scripts\Flyway_DownloadAndInstallCLI.ps1`
- **Says Community, or asks to sign in:** they run `flyway auth -IAgreeToTheEula`. It opens a browser to sign in with the Redgate account that holds their Enterprise licence. Backup as Baseline needs Enterprise (library file 04).
- **Complains about a setting in `flyway.toml`:** their Flyway is too old. They update it. Don't edit the file.

On Windows, also run the Flyway Desktop lookup from step 9 and note in the profile whether it's installed. If it isn't, say in one line that you'll download it for them when it's useful (it's needed for SQL logins and handy for trying things in a UI), and that they can say *desktop* any time. If everything's fine, just say "Flyway's installed and ready" and move on.

## 3. About your database (one question per message)

Accept bundled answers and skip anything already answered.

1. **Platform:** "Which platform is your database on?
   1. SQL Server (default), including Azure SQL, Amazon RDS and Google Cloud
   2. Oracle, including Autonomous Database, RAC/Exadata and Amazon RDS
   3. PostgreSQL or compatible: Aurora, Azure, Google Cloud, Amazon RDS, EnterpriseDB, YugabyteDB, TimescaleDB, CockroachDB, Aurora DSQL
   4. MySQL or compatible: MariaDB, Aurora, Azure, Google Cloud, Amazon RDS, Percona, SkySQL, SingleStore, TiDB, OceanBase
   5. Data warehouse or analytics: Snowflake, Databricks, Redshift, BigQuery, Azure Synapse, Microsoft Fabric, ClickHouse
   6. Another relational database: Db2 (LUW or z/OS), SAP HANA, Sybase ASE, Informix, Firebird, Google Cloud Spanner, SQLite, H2, HSQLDB, Derby, Ignite
   7. NoSQL: MongoDB or Atlas, Amazon DocumentDB, Cassandra, Couchbase"
   - **1:** carry on.
   - **2:** also read `oracle.md` in this folder and follow it alongside these steps.
   - **2, 3 or 4:** say in one line that their platform is fully guided here, so they don't need SQL Server.
   - **3 or 4:** also read `postgresql-mysql.md` in this folder and follow it alongside these steps; it replaces parts of steps 3 to 7. On EnterpriseDB Extended Server, say first that Flyway's support there is preview. CockroachDB, Aurora DSQL, SingleStore, TiDB and OceanBase are Foundational only, so treat them as 5 to 7.
   - **5 to 7:** if it isn't clear which product, ask. Then say kindly that this sandbox's guided setup covers SQL Server, Oracle, PostgreSQL and MySQL, and tell them what Flyway offers on theirs, per Redgate's supported databases page (https://documentation.red-gate.com/flyway/getting-started-with-flyway/system-requirements/supported-databases-and-versions; check their version there):
     - **Advanced** (Flyway compares databases and writes the migrations, plus checks and drift): Snowflake and Databricks. Preview: Couchbase. In development: Fabric SQL Database.
     - **Foundational only** (Flyway deploys migrations that people write; it doesn't write them or catch drift): everything else on the list.

     Offer two ways on: their Redgate SE can set up a proof of concept on their platform, or they learn the workflows here first on a free SQL Server Developer Edition with a sample database, since the ideas carry over. For the second, record the platform as "SQL Server, for learning (real platform: <theirs>)" and use option 4 under "Your database".
2. **Sandbox server.** Flyway, and later the pipeline's runner, run on this computer, so the databases must go on a server this computer can reach. A server on this computer is simplest. Before asking, say you're checking for SQL Server on this computer, then run `$env:COMPUTERNAME` and `Get-Service -Name 'MSSQLSERVER','MSSQL$*' -ErrorAction SilentlyContinue | Select-Object Name, Status`. Its name is `localhost` for `MSSQLSERVER`, or `localhost\<instance>` for `MSSQL$<instance>`, such as `localhost\SQLEXPRESS` (a named instance; step 5 writes it differently in Flyway's URLs). If there are several, list them all and ask which. If no service is found, look for SQL Server in Docker: `docker ps --format '{{.Names}} | {{.Image}} | {{.Ports}}' 2>$null`. A row whose image contains `mssql` is SQL Server. Note the container's name (for `docker cp`) and its port on this computer, the number before `->1433`. Offer `localhost` for port 1433, or `localhost,<port>` for another (in Flyway URLs, `localhost:<port>`). Without Docker, check whether something is listening on SQL Server's usual port, which can mean WSL or another container tool: `Get-NetTCPConnection -LocalPort 1433 -State Listen -ErrorAction SilentlyContinue`. If so, offer `localhost`. If they say it's in a container you didn't find, ask for its port.
   - **Found:** "I can see SQL Server on this computer (`<COMPUTERNAME>`): `<server name>`. Shall the sandbox databases go there? 1 Yes, this computer (default) 2 Another server (tell me its name)". If it's stopped, they start it in **Services**.
   - **Not found:** "Which SQL Server should the sandbox databases go on? Pick one where you're an administrator and can create and delete databases. SQL Server Developer Edition on your own machine is ideal, and free; a dev/test server is fine too. Never production. What's its name?"

   Then ask: "Do you sign in to it with Windows or a SQL login? 1 Windows (default) 2 SQL login".

   **Check the connection and rights now,** before anything else depends on them. Ask them to open a new connection to that server in SSMS or Azure Data Studio, signing in the way they just chose (in SSMS: **Connect**, **Database Engine**). An open connection keeps the login it started with, even after signing out and in again. Then they run `SELECT @@SERVERNAME AS server_name, IS_SRVROLEMEMBER('sysadmin') AS is_admin, CASE WHEN @@VERSION LIKE '%Linux%' THEN 'Linux' ELSE 'Windows' END AS runs_on, FULLTEXTSERVICEPROPERTY('IsFullTextInstalled') AS has_full_text;`. Success is their server's name and `is_admin` = 1; ask them to tell you all four. `Linux` usually means a container: a backup file must be copied into the container (`docker cp <file> <container>:<folder>`), and you use its path inside the container. Say in one line that the structure copy in step 4 often fails in containers, and that the setup has a ready way round it if it does. `has_full_text` = 0, usual in containers, means the server can't build full-text indexes from a script (AdventureWorks has some). Note it in the profile. Backup as Baseline copies a database as it is rather than rebuilding it from scripts, so a database that's already on the server is worth trying either way. Full-text matters if the setup has to switch to "If a backup isn't possible", which is common in containers. That's why, for a new sample on such a server, Chinook is the safer choice (option 4 below). If they can't connect, follow the troubleshoot skill. If `is_admin` is 0, they need a server where they're an administrator, or a DBA. Note the kind of server. Azure SQL Database and Managed Instance can't back up to disk, so use "If a backup isn't possible" at the end. Amazon RDS and Google Cloud SQL don't give the sysadmin rights the script needs, so suggest Developer Edition on their own machine, with a backup of their database (option 3 below).
3. **Your database:** "Which existing database should the sandbox start from? It's only the source: Flyway reads its structure once and never changes it. The setup copies that structure, never the data, into a new **Dev** database: the development database, where you make changes and Flyway picks them up. How shall we bring it in?
   1. It's already on that server
   2. I have a backup file (`.bak`) of it
   3. It's on another server
   4. I'd rather use a sample database"
   - **1:** ask for its exact name, calling it the source database, never the dev database. For example: "What's the exact name of the database to copy from, as SSMS shows it? It's only read. (On Oracle, ask as `oracle.md` says; on PostgreSQL and MySQL, say "as your database tool shows it".) Your dev database will be a new copy of it." Never guess or shorten a name: samples carry a year, such as `AdventureWorks2022`. If the name is wrong, the script lists similar ones.
   - **2:** ask them to move the `.bak` into the sandbox server's **default backup folder** and tell you its exact file name, copied rather than typed. Then fill in the file name alone. To find the folder in SSMS: right-click the server in Object Explorer, **Properties**, **Database Settings**, then **Backup** under **Database default locations**. It looks like `C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\Backup`, and Windows asks for administrator permission to copy into it. A full path elsewhere works only if it's on the server (not their PC, unless their PC is the server) and the SQL Server service account can read it. Their Downloads folder almost never qualifies.
   - **3:** they back it up the usual way (in SSMS: right-click the database, Tasks, Back Up), or ask their DBA. Then they copy the `.bak` to the sandbox server and continue as in 2. If the data is sensitive, a DBA can make a dataless backup on the source server instead, following Redgate's guide (https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database). The script treats it the same.
   - **4:** on Oracle, PostgreSQL or MySQL, use the sample in their notes file. On SQL Server, ask: "Which sample? 1 Chinook, a small music store with 11 tables, quickest to set up (default) 2 AdventureWorks, Microsoft's bigger sample with views and procedures"
     - **Chinook:** say you'll download its script into `backups/` (git-ignored), then run:
       `New-Item -ItemType Directory -Force backups | Out-Null; Invoke-WebRequest https://github.com/lerocha/chinook-database/releases/download/v1.4.5/Chinook_SqlServer.sql -OutFile backups\Chinook_SqlServer.sql -UseBasicParsing`
       Warn them it replaces any database called `Chinook` on that server. Then they open it in SSMS (**File > Open > File**; give them its full path), connect to the sandbox server and run it. It runs from their PC, so a server in a container needs no copying. Success: the Messages tab shows no red errors. When they say *done*, ask them to refresh **Databases** in Object Explorer (right-click, **Refresh**) and check that `Chinook` is listed. If it isn't, the script didn't run against that server: they run it again there. Then continue as in 1, with `Chinook` as the source.
     - **AdventureWorks:** it has full-text indexes, so if `has_full_text` was 0, suggest Chinook instead. Say you'll start the download in their browser, then run:
       `Start-Process https://github.com/Microsoft/sql-server-samples/releases/download/adventureworks/AdventureWorks2016.bak`
       `AdventureWorks2016.bak` restores on every SQL Server the script supports (2016 SP2 and later). Microsoft's other versions are on https://learn.microsoft.com/en-us/sql/samples/adventureworks-install-configure; their file names all carry a year. Then continue as in 2, with `AdventureWorks2016.bak` as the file name.

   It must have real tables. Never create an empty Dev database.
4. **Size:** "Is it large or complex? For example thousands of objects, several filegroups, or references to other databases or linked servers. (1 yes, 2 no, 3 not sure)" Backup as Baseline handles both; it's built for this. Use the answer to set expectations:
   - **Large:** copying and restoring take longer.
   - **Complex:** after the capture, look for objects that depend on other databases or linked servers, and ask whether to leave them out.
   - If they mention a simpler database too, say it makes an easier first run (Redgate's POC advice), but don't push.
5. **Names:** propose `<Name>_Dev`, `_Test`, `_Prod`, `_Shadow`, `_Check` and `_Build` (Oracle: uppercase; PostgreSQL and MySQL: lowercase, as their notes say), and ask whether those are OK. One line each: Dev is the development database, a copy of their source database: developers make changes there, and Flyway reads those changes to write migrations. Test and Prod are pretend deployment targets. Shadow, Check and Build are scratch databases Flyway restores from your baseline.

## 4. Create the sandbox databases (they run it)

Fill in the values at the top of `Scripts/CreateSandboxDatabases.sql`:
- `@SourceDatabase` **or** `@SourceBackupFile`
- `@Prefix`
- `@BaselineBackupFile` (default `<Prefix>_FlywayBaseline.bak`, which lands in the server's default backup folder)

Tell them you did. Then ask them to open it in SSMS or Azure Data Studio, connect to the sandbox server and run it. Explain in a few lines:
- It makes a **dataless backup** of their database: a structure-only copy made with `DBCC CLONEDATABASE`, backed up to a file. That's the baseline Flyway restores whenever it needs a clean starting point, through its `backup` provisioner, which Redgate labels preview. Point them to Redgate's guide to using a backup as a baseline, which this step follows: https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database
- It restores the baseline as Dev, Test and Prod, and creates empty Shadow, Check and Build.
- Starting from a `.bak` with data, it restores that temporarily, copies the structure, then drops it.
- It never changes their database or backup file, and never overwrites an existing database.

Success ends with "Done." in the Messages tab. Ask them to say *done*, or paste the error. You don't need the baseline path it prints: step 5 uses the `@BaselineBackupFile` value you filled in. If it fails, start with the simplest cause:
- **Needs sysadmin:** use a server where they're an administrator, or a DBA runs it.
- **`@SourceDatabase was not found`:** use the exact name; the message lists similar names on the server.
- **Can't read the `.bak`** ("Cannot open backup device"): operating system error 2 means no file by that name, so check the exact name, year included. Error 5 means SQL Server can't read that folder (usually Downloads). Either way, move the file into the default backup folder and use the file name alone.
- **"Cannot open backup device" on the baseline:** use a file name alone, or a folder the service account can write to.
- **Backup from a newer SQL Server version:** they need a sandbox server of the same version or newer.
- **Encrypted (TDE) backup, or not enough disk space for the temporary restore:** ask a DBA for a dataless backup instead.
- **"A database snapshot cannot be created" (Msg 1823)**, often with operating system error 31: the server's data folder can't hold the snapshot the structure copy needs. This is common with SQL Server in a container whose data folder is a Windows folder mounted into it. Don't try to fix the server. Say so in one line and switch to "If a backup isn't possible" at the end.

## 5. Connect Flyway

Say: "I'll add your databases to `flyway.toml` so Flyway knows where they are." Replace the commented template at the bottom with all six environments in one go, then list what you added. SQL Server URL: `jdbc:sqlserver://<server>;databaseName=<db>;encrypt=optional;integratedSecurity=true;trustServerCertificate=true` (leave out `integratedSecurity=true` for SQL logins). Use the server from step 3, exactly. For a named instance (`<host>\<instance>`, such as `localhost\SQLEXPRESS`), write `jdbc:sqlserver://<host>;instanceName=<instance>;databaseName=<db>;…`. Never put a backslash in a `flyway.toml` URL: in a double-quoted TOML string it's an escape character, so Flyway rejects the file.

| Environment | Database | Settings |
|---|---|---|
| `development` | Dev | none |
| `shadow`, `Check`, `Build` | Shadow, Check, Build | `provisioner = "backup"` plus the block below |
| `Test`, `Prod` | Test, Prod | none, ever |

Add this under each of shadow, Check and Build. Use single quotes so Windows paths need no escaping:
```toml
[environments.shadow.resolvers.backup]
backupFilePath = '<the @BaselineBackupFile value>'
backupVersion = "001"
sqlserver.generateWithMove = true
```
A file name alone (the default) works: SQL Server looks for it in its default backup folder, which is where the script saved it. Keep these environment names, because the pipelines use them.

**SQL login:** say no passwords go in project files, and ask: "Do you use the same login for all these databases? (1 yes, 2 no)". These steps need Flyway Desktop: if it isn't installed, download it for them first, as in step 9. Then give these steps, in exactly these words:
1. Open **Flyway Desktop**. On its home screen, under **Open existing project**, click **Open local file** (older versions: **Open project...**). Go to this project's folder, `<project folder>`, and choose `flyway.toml`.

   `<project folder>` is the full path of the current project's folder: the top of the repo for the main project, or `<repo>\flyway-projects\<Name>`.

   Fill in the full path. On Windows, first copy it to their clipboard as in step 9, and add: "The path is on your clipboard: paste it into the **File name** box and press Enter."
2. **Ignore "Start here".** Click **Environments** in the left-hand menu.
3. Click **development**, enter the username and password, and save. If they answered 2, repeat for every environment.

If they answered 1, once development is saved, copy its `user` and `password` lines in `flyway.user.toml` (git-ignored) under each other environment there. The password line is only a reference to Desktop's secret store. Tell them you did.

**Check the connection:** run `flyway info -environment=development`. It should connect and list no migrations yet. Don't go on to step 6 until it does. If it fails:
- **`Cannot open database "<Prefix>_Dev" requested by the login`:** the sandbox databases don't exist on that server. Step 4's script didn't run there, or stopped before "Done.". Go back to step 4; never carry on without them.
- **`The TCP/IP connection to the host … has failed`:** Flyway connects over TCP/IP, which new Express and Developer installs turn off. They turn it on in SQL Server Configuration Manager (**SQL Server Network Configuration**, **Protocols for <instance>**, **TCP/IP**, **Enable**), then restart the SQL Server service in **Services**.
- **It can't reach a named instance:** the SQL Server Browser service is probably off: use the instance's TCP port instead (`<host>:<port>`). It's in SQL Server Configuration Manager, under the instance's **TCP/IP** protocol, **IP Addresses**, **IPAll**.
- **Anything else:** the troubleshoot skill.

## 6. Capture your database (the schema model)

Say: "I'll read your Dev database and save its structure as files in `schema-model/`. It only reads Dev and takes a minute or two." Run:
```powershell
flyway diff model "-diff.source=development" "-diff.target=schemaModel"
```
Summarise in plain words: roughly how many tables, views and procedures, and anything odd (for complex databases, objects that reference other databases or linked servers). Show them where the files are, so they can open one: link the `schema-model/` folder and list its subfolders with file counts, for example `schema-model/Tables/` (71 files). Do the same whenever Flyway writes files: give each new migration's path as a link. Ask: "Does that look right? Anything Flyway should ignore, like another team's schema?" If yes, add it to `Filter.scpf` and run it again. If nothing was captured, Dev has no tables, so go back and fix the source. Never create objects yourself.

**SQL Server: permissions and made-up names.** Watch for two kinds of noise, here and in every later comparison:
- `GRANT` or `DENY` permissions they didn't expect. Permissions usually differ between Dev, Test and Prod, and a DBA or a separate script manages them.
- Differences where only a constraint or index name differs, like `DF__Orders__Creat__19B5BC39`. SQL Server makes these names up when a constraint is created without one, so they differ in every database. Naming constraints explicitly is the long-term fix.

If either shows up, offer to have Flyway ignore it. With their OK, set `ignorePermissions` or `ignoreSystemNamedConstraintAndIndexNames` to `true` under `[redgateCompare.sqlserver.options.ignores]` in `flyway.toml`, then run the comparison again. Users and role memberships are already ignored.

(If the Flyway MCP server is connected, you may use its develop-migrations tools for this and step 8 instead.)

## 7. Set the baseline

Explain in one line: "Your baseline backup is the starting point, so Flyway only deploys changes from here on."
1. **Prove Flyway can use the backup.** Say: "I'll ask Flyway to restore your baseline into the Shadow database. It only touches Shadow and takes a minute or two." Run `flyway info -environment=shadow`. It should show Shadow at version 001. If it fails, the usual causes are a `backupFilePath` the SQL Server can't read (it's a path on the server) or a login that can't restore databases. See the troubleshoot skill.
2. **Mark Test and Prod.** They were restored from the same backup, so they're already at the starting point and only need marking. Ask them to run this in a terminal opened in this folder (PowerShell, Command Prompt or any other) or their AI tool's own terminal if it has one, not in SSMS. "It records that each database is at the baseline. It changes no tables."
   ```powershell
   flyway baseline -environment=Test -baselineVersion=001
   flyway baseline -environment=Prod -baselineVersion=001
   ```
   Success says "Successfully baselined schema with version: 001" for each. When they say *done*, carry on.

## 8. Your first migration

Ask them to make one small, harmless change in **Dev**, such as adding a nullable column or a new table. Offer to write the SQL for them to run. When they say done:
1. **Capture:** run `flyway diff model "-diff.source=development" "-diff.target=schemaModel"` and show the change.
2. **Generate:** say "Flyway now restores the shadow from your baseline, compares it with your schema model, and writes the migration and its undo script. It takes a couple of minutes." Run:
   ```powershell
   flyway diff generate "-diff.source=schemaModel" "-diff.target=migrations" "-diff.buildEnvironment=shadow" "-generate.types=versioned,undo" "-generate.description=<short_name>"
   ```
   If `migrations/` has no `V` scripts yet, add `"-generate.version=002"` so it lands above the baseline (001).
3. **Show** the new `V` and `U` files and explain each in a sentence: "Flyway wrote these, not us."
4. **Self-check:** run `flyway diff "-diff.source=schemaModel" "-diff.target=migrations" "-diff.buildEnvironment=shadow"`. It should find no differences. That proves the baseline plus the migration rebuild Dev's structure. It shows the script runs, not that it's safe at production volume.

If something fails, follow the troubleshoot skill. Common causes: invalid objects, or objects that depend on another database or a filtered object.

## 9. Try the workflows yourself

First celebrate in one line, then ask: "Your Flyway project works. What next?
1. Try the everyday workflows yourself, with me guiding: check, deploy, catch drift and undo (default)
2. Skip them and set up a pipeline now"
- **2:** note in the profile that they skipped the workflows, then go to step 10. They've already said yes, so ask its first question without *Not now*.
- **1:** carry on below.

Walk them through four short workflows on **Test**, one per message, in this order. They run each command themselves, because it changes Test (rule 4): in a terminal in this folder, or their AI tool's own terminal if it has one. Before each, say in one or two lines what it shows and what success looks like. Afterwards, read the report's `.json` where there is one, explain the result in two or three lines, and ask: "1 Next: <next workflow> (default) 2 Stop here". On Oracle, leave `-code` out of the `check` commands.
1. **Check before you deploy.** One report on what deploying would do: the pending migration, drift on Test, code review and the exact SQL that would run. Flyway builds it on the Check database, so Test doesn't change.
   ```powershell
   flyway check -dryrun -changes -drift -code -environment=Test "-check.buildEnvironment=Check" "-reportFilename=reports/Test-check.html"; Invoke-Item reports/Test-check.html
   ```
   For drift, Flyway rebuilds Check at Test's version and compares Test with it, because `flyway.toml` names Check as the build environment. So even this first check is a full drift check, and Test should show none.
2. **Deploy.** It runs the pending migration on Test, then saves a snapshot of Test's structure: a record of exactly what was deployed. Drift checks can compare with it, but this project's compare with Check instead, as in 1.
   ```powershell
   flyway info migrate info -environment=Test "-migrate.saveSnapshot=true"
   ```
   Success says "Successfully applied 1 migration", and the last table shows `002` as Success.
3. **Catch drift.** Give them one harmless change to run on Test in their database tool, outside Flyway: a nullable column on a real table from the schema model, such as `ALTER TABLE <schema>.<table> ADD DriftDemo int NULL;` (Oracle: `ALTER TABLE <table> ADD (DriftDemo NUMBER);`). Then:
   ```powershell
   flyway check -drift -environment=Test "-reportFilename=reports/Test-drift.html"; Invoke-Item reports/Test-drift.html
   ```
   The report shows the column nobody deployed. Flyway also writes a `drift-resolution/` folder: `revertDrift.sql`, which would undo the drift, an "incorporate" script, which would keep it as a migration, and on SQL Server and Oracle a filter file. Say it's for reading only. It's git-ignored and emptied on every drift check. Its `V…` script never goes into `migrations/` as it is, even when its number matches the next migration's. They then drop the column the same way they added it. In real life, drift is brought into Dev as a migration, reverted, or accepted (library file 14, section 6).
4. **Undo, then deploy again.** Undo runs the `U` script Flyway wrote alongside the migration, taking Test back to 001:
   ```powershell
   flyway info undo info -environment=Test "-undo.saveSnapshot=true"
   ```
   Success says "Successfully undid 1 migration". Then they deploy again with the command in 2. Undo suits test environments; in production, the usual fix is a new migration.

After the fourth, offer Prod: "Want to release it to Prod the same way? First the report, then the deployment." Give them the commands in full, one at a time, so Prod's report doesn't overwrite Test's:
```powershell
flyway check -dryrun -changes -drift -code -environment=Prod "-check.buildEnvironment=Check" "-reportFilename=reports/Prod-check.html"; Invoke-Item reports/Prod-check.html
flyway info migrate info -environment=Prod "-migrate.saveSnapshot=true"
```
Note in the profile which workflows they tried. If they ask, Redgate's POC workflow page covers the same ground, plus `target` and `cherryPick`: https://documentation.red-gate.com/fd/flyway-poc-worfkflow-325421946.html

If they deploy from Flyway Desktop, warn them in one sentence first: if Desktop offers to "baseline and continue", stop and tell you rather than accept it. Test and Prod are already baselined, so that prompt means Desktop can't see their history, and accepting it could baseline at the wrong version (library file 08, section 18). If it appears, treat it as a problem and follow the troubleshoot skill.

**When they finish or stop, offer Flyway Desktop,** so they can see the same project in Redgate's app. First find out whether it's installed: on Windows, run the lookup below; on macOS or Linux, ask. Then offer the right thing:
- **Installed:** "Would you like me to start Flyway Desktop, Redgate's app for Flyway, and help you open your project in it? The project is already set up for it. 1 Yes (default) 2 Not now"
- **Not installed:** "Flyway Desktop, Redgate's app for Flyway, isn't installed yet. Shall I download it for you? Your project is already set up for it. 1 Yes, start the download (default) 2 Not now". Put the installers page in the message too, so they have the link whatever they choose: https://documentation.red-gate.com/fd/installers-172490864.html

**The lookup (Windows).** It reads the installed-programs list, the one exception to "don't search the machine":
```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object DisplayName -like 'Flyway Desktop*' | Select-Object -First 1 -ExpandProperty InstallLocation
```
No output means it isn't installed. Otherwise the app is `<InstallLocation>\flyway-desktop\Flyway Desktop.exe`.

- **Start the download:** say you're starting it in their browser, then run:
  - Windows: `Start-Process https://download.red-gate.com/Flyway_Desktop.exe`
  - macOS: `open https://download.red-gate.com/FlywayDesktopDarwinArm64.dmg` (Apple silicon) or `open https://download.red-gate.com/FlywayDesktopDarwinX64.dmg` (Intel)
  - Linux: give them the installers page.

  They run the installer from their Downloads folder and sign in with their Redgate account. Never run the installer yourself. When they say *done*, run the lookup again and open it.
- **Open it:** Flyway Desktop ignores a project path given on its command line, so it can't load the project by itself. Get them as close as you can:
  1. Say you're starting Flyway Desktop and copying the path of this project's `flyway.toml` to their clipboard. On Windows, run `Set-Clipboard -Value '<project folder>\flyway.toml'`, then `Start-Process "<app>"`. Some AI tools close programs they start when the command ends. If it doesn't stay open, start it with `Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = '"<app>"' }`, or ask them to start it from the Start menu. On macOS or Linux, they start it themselves.
  2. Tell them how to open the project, printing the full paths: "On Flyway Desktop's home screen, under **Open existing project**, click **Open local file** (older versions: **Open project...**). Go to this project's folder, `<project folder>`, and choose `flyway.toml`." On Windows, add: "The full path is on your clipboard, so you can paste it into the **File name** box and press Enter." If Desktop asks them to sign in, they use their Redgate account. If a page says "Start here", they can ignore it.
  3. Ask them to say *done* once the project is open. Never say it's loaded until they confirm.
- **Once it's open:** **Schema model** compares Dev with `schema-model/` and **Generate migrations** writes migrations, the same work you did in step 8. Desktop and the command line share this project's files.
- **Not now:** they can say *desktop* any time, and the link is in your message.

Once Desktop is sorted, ask: "What next?
1. Set up a pipeline, so each new migration is checked and deployed to Test automatically (default)
2. That's all for now"
- **1:** go to step 10. They've already said yes, so ask its first question without *Not now*.
- **2:** go to the wrap-up.

## 10. Pipeline (optional)

Offer this once step 8 works and they've finished with step 9, or straight away if they chose to skip ahead to it there. Coming from "If they already have a Flyway project", start at the first question without *Not now*. The pipeline file goes where `pipelines/README.md` says for the tool and the project (for an existing project outside this repo, in that project's folder), with `Test` and `Check` swapped for their environment names. Everything for it is in `pipelines/`: read `pipelines/README.md`, then the chosen tool's `README.md`, and follow it. The pipeline is deliberately basic. It builds a report on the **Check** database (changes, drift, code review and the SQL to run), then deploys to one downstream environment, **Test**. Prod stays manual. Code-review findings are reported but don't stop the deployment; `pipelines/README.md` says how to make them stop it, if they ask.

**Only for a project that works.** They can say *pipeline* at any time, so check first, quietly. A pipeline built around a project that isn't ready can only fail. All of these must hold:
- `flyway.toml` has its environments, with the real server and database names (no `<…>` placeholders).
- `flyway info -environment=development` connects (for an existing project, its development environment, whatever it's called).
- Sandbox only: `project-profile.md` shows Test and Prod baselined, and `flyway info -environment=shadow` restores the baseline. If the baseline backup was never made, that restore fails with "Cannot open backup device".

If one fails, say in one line what's missing, and that the pipeline runs against it, so it comes first. Then go back to the first unfinished step.

1. **Offer:** "Would you like help with a pipeline, so each new migration gets a report and is deployed to Test automatically?
   1. Yes, on this machine. I can set the whole thing up for you, out of the box: the pipeline, the repo, and step-by-step help installing the tool (default)
   2. Yes, with the CI/CD tool my team already uses
   3. Not now"

   If 3, go to the wrap-up.
2. **Tool:**
   - **After 1:** "Which shall we set up? 1 GitHub Actions: code on GitHub, runner on this machine (default) 2 Azure DevOps: a free online organisation, agent on this machine 3 Jenkins: everything on this machine, no online account 4 GitLab: GitLab.com, runner on this machine"
   - **After 2:** "Which tool does your team use? 1 GitHub Actions 2 Azure DevOps 3 Jenkins 4 GitLab 5 Something else (name it)". Option 5 uses `pipelines/other/`.
3. **Where things live:** the code and the pipeline are sometimes in different places, so ask about each, one at a time.
   - **Code:** "Where will this project's code live?" Offer only the places the tool supports, with its own as the default:
     - GitHub Actions: GitHub only, so don't ask.
     - GitLab: GitLab only, so don't ask.
     - Azure DevOps: Azure Repos or GitHub.
     - Jenkins and other tools: any Git server. With Jenkins they can also keep it only on this machine, which is the default after 1.
   - **Pipeline (after 2 only):** "Will the pipeline file live in this project's repo, or in a separate repo your team keeps pipelines in? 1 This project's repo (default) 2 A separate repo (name it)". The tool's README says what changes for a separate repo.

   Record the tool, the route, and where the code and the pipeline live in the Pipeline row of `project-profile.md`.
4. **Build it.** Do everything that doesn't need their accounts, secrets or admin rights, and tell them what you did:
   - **The pipeline file:** each project gets its own, set to the project's folder with `PROJECT_PATH` (`.` for the main project, `flyway-projects/<Name>` for the others) and triggered only by changes to that folder's `migrations/` or `flyway.toml`. `pipelines/README.md`, "Several projects in one repo", says where each tool's copy goes.
     - For GitHub Actions, copy `pipelines/github-actions/flyway.yml` to `.github/workflows/flyway.yml` for the main project, or `.github/workflows/flyway-<Name>.yml` for a project in `flyway-projects/<Name>/`. For the main project, the other tools' files stay where they are.
     - Tailor it from `flyway.toml` and the profile. For a SQL login in Jenkins, uncomment the login lines; the other tools pick the login secrets up once they're set. For Oracle, remove `-code` and pass `FLYWAY_CHECK_CONNECT` from a secret. For a separate pipeline repo, a runner label or another agent pool, make the change the README describes.
   - **A repo of its own:** the project needs a home of its own, unless the code stays only on this machine. Look at `git -C <folder> remote -v`:
     - **`origin` is the sandbox repo** (`RG-AutoPilot/Flyway-QuickStart`): this folder is a clone of it. They create an empty private repo and send you its URL; you run `git remote rename origin sandbox` and `git remote add origin <url>`.
     - **`origin` is another repo:** it already has a home, for example their own copy made with GitHub's **Use this template**, or an existing project's repo. Keep it. If it's on GitHub and holds this sandbox, say in one line that it should be private, because it will hold their server and database names.
     - **No remote:** they create an empty private repo and send you its URL; you run `git remote add origin <url>`.
     - **Not a Git repo** (this sandbox downloaded as a ZIP, or an existing project's folder): ask before running `git init -b main` there. `-b main` names the branch the pipelines run on. Then they create an empty private repo and send you its URL; you run `git remote add origin <url>`.

     Either way, first ask: "May I commit your project so it can be pushed? It includes `flyway.toml` (server and database names, no passwords), the schema model, the migrations and the pipeline. 1 Yes (default) 2 I'll commit it myself". Then they run `git push -u origin main` (or `git push` once it's set up), which may ask them to sign in.
   - **The Redgate token:** when you reach the secrets step, say you'll open Redgate's personal access token page in their browser, then run `Start-Process 'https://identityprovider.red-gate.com/personaltokens?returnUrl=https%3A%2F%2Fportal.red-gate.com%2Fproducts'` (macOS: `open`, Linux: `xdg-open`). Put the link in your message too. They sign in with the Redgate account that holds their Enterprise licence, create a token and copy it straight away, because it's shown only once. Then they paste it into the `FLYWAY_TOKEN` secret themselves. Never ask to see it. `FLYWAY_EMAIL` is the email of that same Redgate account (their Redgate ID), not another work address. On GitHub, say plainly that both are **Repository secrets** (the **Secrets** tab, **New repository secret**), not **Environment secrets**: both jobs need them, and only the deploy job runs in an environment.
   - **After 1:** walk them through the README's "Set it up on this machine", one step per message. They run the installers and registration commands and enter every secret themselves. Never run an installer yourself, and never see a token. The runner or agent runs in a terminal window as them, so Windows sign-in and Flyway work as they do now. Tell them it only picks up runs while that window stays open.
   - **After 2:** walk them through the README's "Use your team's…" section, one step per message. If someone else runs the tool, offer to write a short note for them listing the runner, secrets and pipeline path it needs.
5. **First run:** they start it by hand. Nothing is pending, so it only proves the runner, licence, connections and report; they open the report from the run's artifacts. Then the real thing:
   - In the sandbox, they make another small change in Dev, and you capture it and generate the next migration as in step 8. In an existing project, they generate one the way they usually do.
   - With their OK, you commit it, and they push.
   - The pipeline builds the report on Check and deploys to Test.
   - They confirm with `flyway info -environment=Test`.

   Prod stays manual.

If a run fails, follow the troubleshoot skill. The usual causes are:
- a runner that can't reach the server, or whose account has no access to the databases. A runner installed as a service runs as another Windows account (`NT AUTHORITY\NETWORK SERVICE` by default), so Windows sign-in fails there even though it works for them.
- a missing secret
- Flyway not on the runner's `PATH`
- on GitHub Actions, Windows blocking PowerShell scripts ("running scripts is disabled on this system"): see the troubleshoot skill
- a baseline backup that doesn't exist on the server ("Cannot open backup device"): see the check at the top of this step.

The baseline backup must be readable by the SQL Server the pipeline connects to. On the same server, that's already the case.

**After a fix, say exactly how it runs again.** A push starts the pipeline only when it changes the project's `migrations/` or `flyway.toml` (Jenkins: any new commit). Never say a run will start unless the fix touches one of those. Otherwise, once they've pushed, they start a fresh run by hand: **Run workflow** (GitHub), **Run pipeline** (Azure DevOps, GitLab) or **Build Now** (Jenkins). Not **Re-run** or **Retry**: those repeat the failed run's commit, without the fix.

## 11. Wrap-up

Congratulate them. Summarise what they have in a few lines: a Flyway project on their own database, a baseline backup, the migrations, what they tested and the pipeline. If they set up a runner or agent on this machine, remind them it runs only while its window is open, and they start it again with the same command. Update `project-profile.md`. Remind them kindly that this was a sandbox. For real use, they build the project with their DBAs and their Redgate SE, taking the baseline from their real production structure. Offer follow-ups: another change, a filter, reference data tables, a QA stage, the pipeline if they skipped it, or another database as its own project in this repo (`new project`).

## Add a database project

For a second (or later) database, in its own folder `flyway-projects/<Name>/` with its own pipeline. Use it when they say `new project`, "add another database", or pick it under "Which project?". The main project at the top of the repo is never made this way: it ships ready.

If the current project hasn't generated its first migration yet, say once that finishing one project first is the easier route (rule 8), and carry on if they still want the new one.

1. **Name:** "What shall we call the new project? It becomes the folder `flyway-projects/<Name>` and the project's name in Flyway Desktop. Letters, numbers, `-` and `_`, no spaces." If you already know their database's name, offer it as the default; otherwise offer none. It must not match an existing folder in `flyway-projects/`.
2. **Platform:** ask step 3's platform question. It sets `init.databaseType`: SQL Server `SqlServer`, Oracle `Oracle`, PostgreSQL `PostgreSql`, MySQL `MySql`. Options 5 to 7 go as step 3 says.
3. **Never overwrite.** If `flyway-projects/<Name>/flyway.toml` exists, stop: `flyway init` replaces an existing `flyway.toml` without asking. Ask for another name.
4. **Create it.** Say: "I'll create the folder `flyway-projects/<Name>` and ask Flyway to set up an empty `<platform>` project in it. It only writes files in that folder." Then run (the folder must exist first, or `init` fails):
   ```powershell
   New-Item -ItemType Directory flyway-projects\<Name> | Out-Null
   flyway init "-workingDirectory=flyway-projects/<Name>" "-init.projectName=<Name>" "-init.databaseType=<SqlServer|Oracle|PostgreSql|MySql>"
   ```
   Success says `Successfully initialized project at path: …\flyway-projects\<Name>\flyway.toml`. Flyway writes `flyway.toml` with the platform's comparison settings, `flyway.user.toml` (git-ignored), `.gitignore`, empty `migrations/` and `schema-model/`, a filter file (`Filter.scpf` on SQL Server, `filter.rgf` on PostgreSQL and MySQL) and, on Oracle, `callbacks/` with a script that recompiles invalid objects after each deployment. On Oracle, `flyway.toml` names filter files (`Filter.scpf`, `IgnoreRules.scpf`) that don't exist yet; that's expected, and Flyway Desktop's filter creates them if they're ever needed.
5. **Add the sandbox settings** to its `flyway.toml`. Edit in place and keep everything else Flyway wrote:
   - Under `[flyway]`: set `outOfOrder = false`. Remove `callbackLocations` unless the project has a `callbacks/` folder (Oracle), so Flyway doesn't report a missing folder on every run.
   - Add these two tables:
     ```toml
     [flyway.check]
     rulesLocation = "../../Rules"
     rulesConfig = "../../sqlfluff.cfg"
     buildEnvironment = "Check"

     [flywayDesktop.generate]
     undoScripts = true
     ```
     On Oracle, leave out the two rules lines: the shared rules are T-SQL (see `oracle.md`). The `../../` paths point at the shared rules at the top of the repo.
   - Under `[flywayDesktop]`: add `enableMigrations = true` and `deploymentPlatform = "PowerShell"`.
   - PostgreSQL only: under the existing `[redgateCompare.postgresql.options.ignores]`, set `ignoreNewlinesInTextObjects = "all"`. Never add a second header for a table that's already in the file: Flyway rejects the file.
   - Add this placeholder line at the end yourself (`flyway init` doesn't write it): `# ENVIRONMENTS - intentionally empty. Your AI assistant adds them with you during setup.` Step 5 replaces it with the environments.

   Then check the file: `flyway --version "-workingDirectory=flyway-projects/<Name>"`. An `Error parsing config file` line names the line to fix.
6. **Progress:** copy `Documentation/project-profile-template.md` to `flyway-projects/<Name>/project-profile.md`, fill in the platform, and add the project to the "Other projects in this repo" table in `Documentation/project-profile.md`. Tell them what you created.
7. **Carry on with step 3** for this project, skipping the platform question. Differences from the main project:
   - **Names:** the database prefix must differ from every other project's. Read the other projects' `flyway.toml` URLs.
   - **Step 4:** copy the platform's script from `Scripts/` into `flyway-projects/<Name>/` and fill in the copy, so each project keeps its own values. Start from the shipped version (`git show HEAD:Scripts/<script>`) if the one in `Scripts/` holds another project's values. They run the copy from the top of the repo, so its `backups/` paths still work: for example `psql … -f flyway-projects/<Name>/CreateSandboxDatabases-PostgreSQL.sql` or `@flyway-projects/<Name>/CreateSandboxDatabases-Oracle.sql`. If the copy's header comment has a run command naming `Scripts/…` (the Oracle, PostgreSQL and MySQL scripts do; the SQL Server one is opened in SSMS, so it has none), change it to the copy's path, so the file says how to run itself. In SSMS they open the copy.
   - **Baseline files carry the project's name:** SQL Server's `<Prefix>_FlywayBaseline.bak` and PostgreSQL's and MySQL's `backups/<name>_schema.sql` already do. Oracle uses `<name>_baseline.dmp` and project-specific connect variables (see `oracle.md`).
   - **Step 5:** skip the platform notes' "replace everything above the environments section": `flyway init` wrote the platform settings and item 5 added the sandbox ones. Only add the environments, in place of the placeholder line. On Oracle, each environment gets `schemas = [ "<SCHEMA>" ]`, as in `oracle.md`; never put `schemas` under `[flyway]`, which Flyway rejects.
   - **Every command** gets `"-workingDirectory=flyway-projects/<Name>"`, and the user's commands start with `Set-Location flyway-projects\<Name>`, as "One repo, several database projects" says.

## If they already have a Flyway project

They skip the sandbox and go straight to a pipeline. Say in one line: "Great, we'll set up a pipeline for your project. I'll only read its settings, and change nothing until you agree."
1. **Where it is:** "What's the full path of the folder that contains your project's `flyway.toml`? If it's only in a remote repo, clone it first." For Flyway Desktop's **Sample project** (Flyway AutoPilot, which Desktop sets up for you), add: "Flyway Desktop's home screen shows it under **Recent projects**." From here on, you may also work in that folder.
2. **Read it:** read its `flyway.toml`, never `flyway.user.toml`. Note:
   - the database platform
   - the environment names, and which ones have a `provisioner`
   - whether the URLs use Windows sign-in (`integratedSecurity=true`) or need a login
   - any pipeline files it already has, such as `.github/workflows/` or an `AzureDevOps/` folder. Flyway AutoPilot projects, such as the Sample project, usually come with their own.

   Summarise in two or three plain lines. If the file holds a password, don't repeat it, and suggest moving it to a secret. The check report and drift need Flyway Enterprise.

   **Not a working project yet?** If its `flyway.toml` has no environments (this sandbox's own folder before setup, for example), there's nothing to build a pipeline for yet. Say so in one line, and offer the sandbox setup instead (step 3). Otherwise, check it connects: run `flyway info "-workingDirectory=<folder>" -environment=<its development environment>`. If it doesn't, sort that out first with the troubleshoot skill.

   **It has a pipeline for their tool already?** Ask once you know the tool (step 10, question 2): "Your project already has a `<tool>` pipeline, `<file>`. 1 Add this sandbox's simpler one alongside it: a report, then a deployment to one test environment (default) 2 Help me with mine instead". For 2, use its own comments and Redgate's guides, and this repo's tool README for the runner and secrets; don't rewrite it. On GitHub, every file in `.github/workflows/` is a workflow, so check whether theirs also starts on pushes; if it does, say both will run.
3. **Where to deploy:** "Which environment should the pipeline deploy to?" List their environments, numbered, with a test one as the default. It must be a test environment. If they pick production, or one with real customer data, stop kindly (rule 1).
4. **The report's scratch database:** the change report needs an environment Flyway can rebuild (one with a `provisioner`), other than development and shadow, which belong to the developers. If they have one, offer it as the default. Otherwise ask: "The report needs an empty scratch database Flyway can rebuild. 1 I'll add a Check environment: you create an empty database, and I add it to `flyway.toml`, set up like your shadow (default) 2 Leave out the change report; you still get drift, code review and the SQL to run"
   - **1:** they create the empty database on the target's server; give them the one-line `CREATE DATABASE`. When they say *done*, and once they agree to the change, add `[environments.Check]` with its URL and the same `provisioner` and resolver block as their shadow.
   - **2:** in the pipeline file, remove `-changes`, `"-check.buildEnvironment=Check"` and the Check login arguments.
5. **Record and go on:** in `project-profile.md`, note the starting point (existing project at its path), the target and the report environment. Then go to the Pipeline step.

## If a backup isn't possible (Azure SQL Database or Managed Instance, or the structure copy fails)

Use a baseline script instead and say so in one line: "Flyway will write your starting point as a SQL script instead of using a backup." The changes:
- **Step 4:** Dev, Test and Prod are full copies of their database, data included, plus empty Shadow, Check and Build. So the source must hold nothing sensitive; a sample is fine. If it's their own database, ask first: "On this route, Dev, Test and Prod hold a full copy of your database, data included. Does it hold anything sensitive? 1 No, carry on (default) 2 Yes". For 2, suggest a sample instead, or a dataless backup from their DBA (step 3, option 3), which this route then copies as it is.
  - **On Azure:** they make the three copies their usual way, such as the portal's Copy, and create the three empty databases.
  - **Elsewhere:** fill in `Scripts/CreateSandboxDatabases-NoClone.sql` with the same source and prefix as the first script, and tell them you did. Never write your own script for this. They run it in SSMS like the first one. It backs up the source to a temporary file (copy-only, so their own backups are unaffected), restores that as Dev, Test and Prod, and creates the empty three. Success ends with "Done." and the temporary backup's path, which they can delete. It fails for the same simple causes as step 4's list.
- **Step 5:** shadow, Check and Build get `provisioner = "clean"` and no resolver block.
- **Before step 7, if `has_full_text` was 0:** say in one line that this server can't build full-text indexes, so Flyway will leave them out. With their OK, set `ignoreFullTextIndexing = true` in `flyway.toml`. After generating the baseline, search it for `CONTAINS` and `FREETEXT`; leave any procedures that use them out with `Filter.scpf`, then generate it again.
- **Step 7, item 1:** instead, say "I'll write the baseline script into `migrations/`. It only reads Dev." Then run:
  ```powershell
  flyway diff generate "-diff.source=development" "-diff.target=empty" "-generate.types=baseline" "-generate.description=Baseline" "-generate.version=001"
  ```
  Show the `B001…` file and summarise it. If Flyway added a timestamp to its version, use that full version, quoted, in the `baseline` commands.
- **Then prove it rebuilds Dev, before anything changes in Dev.** Say: "I'll build the Shadow database from that script and compare it with Dev. It only changes Shadow." Run `flyway diff "-diff.source=development" "-diff.target=migrations" "-diff.buildEnvironment=shadow"`. It should find no differences.
  - **Full-text objects still fail to build** (a full-text catalog or index, or procedures using `CONTAINSTABLE` or `FREETEXTTABLE`): the server has no Full-Text Search, which is common in containers. With their OK, set `ignoreFullTextIndexing = true` in `flyway.toml`, leave the procedures out with `Filter.scpf`, generate the baseline again, and repeat the check.
  - After changing the baseline or a filter, add `"-diff.rebuild=true"` so Flyway rebuilds Shadow instead of reusing it.
  - Get the baseline right here. Never regenerate it after they've changed Dev, or their change becomes part of the starting point and Test and Prod no longer match it.
- Item 2 (marking Test and Prod) is unchanged.

## Commands the user can type

`done`, `where am I`, `next`, `back`, `skip`, `desktop` (open the project in Flyway Desktop, downloading it first if needed), `pipeline` (set up a pipeline), `new project` (add another database as its own project in `flyway-projects/`), `problem` (switch to the troubleshoot skill), `more` (fuller detail), `end`.

## Where to look for detail

- Library `Documentation/FlywayAIDump/` (SQL Server): concepts 02, install and licence 04, POC plan 05, baselines and Backup as Baseline 07, developer workflows 08, `flyway.toml` 10, pipelines 11 and 12, checks 13, drift and undo 14, MCP server 20, errors 22 and 23.
- Redgate: Backup as Baseline (https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database) and the POC checklist (https://documentation.red-gate.com/fd/poc-checklist-317493040.html).
- Oracle: `oracle.md`. PostgreSQL and MySQL: `postgresql-mysql.md`. Each lists the Redgate pages it relies on.
- Pipelines: `pipelines/README.md` and each tool's `README.md`. Redgate: Flyway AutoPilot (https://documentation.red-gate.com/flyway/getting-started-with-flyway/first-steps-flyway-autopilot-a-beginners-guide) and the sample pipelines (https://github.com/red-gate/Flyway-Sample-Pipelines).
