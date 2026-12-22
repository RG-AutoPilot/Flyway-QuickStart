# Add a database project

Goal: a second (or later) database gets its own Flyway project in `flyway-projects/<Name>/`, with its own settings, progress file and, later, pipeline.

## Working in a project under flyway-projects/<Name>

Every phase file applies to it unchanged, except: run every Flyway command from the top of the repo with `"-workingDirectory=flyway-projects/<Name>"` added. Commands you give the user start with `Set-Location flyway-projects\<Name>` (once per terminal window), and report paths are then relative to that folder. Its `flyway.toml`, `flyway.user.toml`, `schema-model/`, `migrations/`, filter file, `reports/` and `project-profile.md` are the copies in that folder. In Flyway Desktop, they open `flyway-projects\<Name>\flyway.toml`. Its database prefix must differ from every other project's.

**From `project-profile.md` (main project) you need:** whether the current project has generated its first migration, and the "Other projects in this repo" table.

**Rules for this file:**
- `flyway init` only in a new, empty folder under `flyway-projects/`: it overwrites an existing `flyway.toml` without asking.
- Never invent a TOML key. Never add a second header for a table that's already in the file: Flyway rejects the file.
- Use your file-editing tool, not a shell command, to write files (UTF-8, no byte-order mark).
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Finish one first?

If the current project hasn't generated its first migration yet, say once that finishing one project first is the easier route. Carry on if they still want the new one.

## B. Name

> What shall we call the new project? It becomes the folder `flyway-projects/<Name>` and the project's name in Flyway Desktop. Letters, numbers, `-` and `_`, no spaces.
>
> Reply with the name.

If you already know their database's name, offer it as the default; otherwise offer none. It must not match an existing folder in `flyway-projects/`. **If `flyway-projects/<Name>/flyway.toml` exists, stop** and ask for another name.

## C. Platform

> Which platform is the new database on?
> 1. SQL Server (default)
> 2. Oracle
> 3. PostgreSQL
> 4. MySQL
> 5. Something else (name it)
>
> Reply 1 to 5.

It sets `init.databaseType`: SQL Server `SqlServer`, Oracle `Oracle`, PostgreSQL `PostgreSql`, MySQL `MySql`. For 5, say kindly that this sandbox's guided setup covers SQL Server, Oracle, PostgreSQL and MySQL, and point them to Redgate's supported databases page: https://documentation.red-gate.com/flyway/getting-started-with-flyway/system-requirements/supported-databases-and-versions

## D. Create it

Say: "I'll create the folder `flyway-projects/<Name>` and ask Flyway to set up an empty `<platform>` project in it. It only writes files in that folder." Then run (the folder must exist first, or `init` fails):

```powershell
New-Item -ItemType Directory flyway-projects\<Name> | Out-Null
flyway init "-workingDirectory=flyway-projects/<Name>" "-init.projectName=<Name>" "-init.databaseType=<SqlServer|Oracle|PostgreSql|MySql>"
```

Success says `Successfully initialized project at path: …\flyway-projects\<Name>\flyway.toml`. Flyway writes `flyway.toml` with the platform's comparison settings, `flyway.user.toml` (git-ignored), `.gitignore`, empty `migrations/` and `schema-model/`, a filter file (`Filter.scpf` on SQL Server, `filter.rgf` on PostgreSQL and MySQL) and, on Oracle, `callbacks/` with a script that recompiles invalid objects after each deployment. On Oracle, `flyway.toml` names filter files (`Filter.scpf`, `IgnoreRules.scpf`) that don't exist yet; that's expected, and Flyway Desktop's filter creates them if they're ever needed.

## E. Add the sandbox settings

Edit its `flyway.toml` in place and keep everything else Flyway wrote:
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

  **Oracle:** leave out the two rules lines: the shared rules are T-SQL. The `../../` paths point at the shared rules at the top of the repo.
- Under `[flywayDesktop]`: add `enableMigrations = true` and `deploymentPlatform = "PowerShell"`.
- **PostgreSQL only:** under the existing `[redgateCompare.postgresql.options.ignores]`, set `ignoreNewlinesInTextObjects = "all"`.
- Add this placeholder line at the end yourself (`flyway init` doesn't write it): `# ENVIRONMENTS - intentionally empty. Your AI assistant adds them with you during setup.`

Then check the file:

```powershell
flyway --version "-workingDirectory=flyway-projects/<Name>"
```

An `Error parsing config file` line names the line to fix.

## F. Progress

Copy `Documentation/project-profile-template.md` to `flyway-projects/<Name>/project-profile.md`, fill in the platform, and add the project to the "Other projects in this repo" table in `Documentation/project-profile.md`. Tell them what you created.

## G. What's different in the later phases (write these into the new profile's decision log)

- **Names:** the database prefix must differ from every other project's. Read the other projects' `flyway.toml` URLs.
- **Create-databases script:** copy the platform's script from `Scripts/` into `flyway-projects/<Name>/` and fill in the copy, so each project keeps its own values. Start from the shipped version (`git show HEAD:Scripts/<script>`) if the one in `Scripts/` holds another project's values. They run the copy from the top of the repo, so its `backups/` paths still work: for example `psql … -f flyway-projects/<Name>/CreateSandboxDatabases-PostgreSQL.sql` or `@flyway-projects/<Name>/CreateSandboxDatabases-Oracle.sql`. If the copy's header comment has a run command naming `Scripts/…` (Oracle, PostgreSQL and MySQL do; SQL Server's is opened in SSMS), change it to the copy's path. In SSMS they open the copy.
- **Baseline files carry the project's name:** SQL Server's `<Prefix>_FlywayBaseline.bak` and PostgreSQL's and MySQL's `backups/<name>_schema.sql` already do. Oracle uses `<name>_baseline.dmp` (lowercase) and the connect variables `FLYWAY_<NAME>_SHADOW_CONNECT`, `FLYWAY_<NAME>_CHECK_CONNECT` and `FLYWAY_<NAME>_BUILD_CONNECT` (uppercase).
- **Connect Flyway:** skip any "replace everything above the environments section": `flyway init` wrote the platform settings and E added the sandbox ones. Only add the environments, in place of the placeholder line. **Oracle:** each environment gets `schemas = [ "<SCHEMA>" ]`; never put `schemas` under `[flyway]`, which Flyway rejects.
- **Every command** gets `"-workingDirectory=flyway-projects/<Name>"`, and the user's commands start with `Set-Location flyway-projects\<Name>`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

From now on the current project is `flyway-projects/<Name>`. In its `project-profile.md`, set `Next:` from the platform, skipping the platform question there:

| Platform | Next |
|---|---|
| SQL Server | `Next: 03-about-sqlserver.md` |
| Oracle | `Next: 03-about-oracle.md` |
| PostgreSQL | `Next: 03-about-postgresql.md` |
| MySQL | `Next: 03-about-mysql.md` |

Tell them in one line that the project is created, and that next you'll ask about the database it starts from. Ask them to reply **next**.
