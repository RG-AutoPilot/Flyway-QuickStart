# Phase 05: Connect Flyway (PostgreSQL)

Goal: `flyway.toml` is set up for PostgreSQL and knows the six sandbox databases, the login is saved in Flyway Desktop, and Flyway can reach Dev.

**From `project-profile.md` you need:** the server and port, the database names, and the dump file (`backups/<name>_schema.sql`).

**Rules for this phase:**
- You edit `flyway.toml`. Never put a password in it, or in any file. Logins always go through Flyway Desktop.
- The only Flyway command you run here is `flyway info -environment=development`.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Project settings (main project only)

**A project in `flyway-projects/<Name>/`:** skip to B. `flyway init` already wrote the PostgreSQL settings.

**The main project:** the shipped `flyway.toml` is for SQL Server. Ask:

> The project's settings are for SQL Server. May I switch them to PostgreSQL? It replaces the settings at the top of `flyway.toml`; nothing else changes.
> 1. Yes (default)
> 2. No
>
> Reply 1 or 2.

**Stop here:** send this question on its own and wait for the reply. Don't change `flyway.toml` in this turn. Only after they answer 1, replace the settings below and then write the environments in B.

With their OK, replace everything above the line starting `# ENVIRONMENTS` with the text below. Keep the existing `id` value. This drops the `[flyway.sqlserver…]` and `[redgateCompare.sqlserver…]` sections.

```toml
databaseType = "PostgreSql"
id = "<keep the existing id>"
name = "Flyway Setup Sandbox"

[flyway]
locations = [ "filesystem:migrations" ]
mixed = true
outOfOrder = false
schemaModelLocation = "schema-model"
validateMigrationNaming = true

  [flyway.check]
  rulesLocation = "Rules"
  rulesConfig = "sqlfluff.cfg"
  buildEnvironment = "Check"

[flywayDesktop]
enableMigrations = true
developmentEnvironment = "development"
shadowEnvironment = "shadow"
deploymentPlatform = "PowerShell"

  [flywayDesktop.generate]
  undoScripts = true

[redgateCompare]
filterFile = "filter.rgf"

[redgateCompare.postgresql.options.ignores]
ignoreNewlinesInTextObjects = "all"
```

## B. Write the environments

Say: "I'll add your databases to `flyway.toml` so Flyway knows where they are."

**Schemas:** read the dump in `backups/`. List each schema it creates (`CREATE SCHEMA` lines), plus `public` if it has objects there. Flyway keeps its history table in the first one. Every environment gets the same list.

Replace the line starting `# ENVIRONMENTS` and the comment block below it (main project), or the placeholder line (a project in `flyway-projects/`), with the text below. Fill in `<host>`, the port if it isn't 5432, `<name>` and the schemas.

```toml
[environments.development]
url = "jdbc:postgresql://<host>:5432/<name>_dev"
schemas = [ "public" ]

[environments.shadow]
url = "jdbc:postgresql://<host>:5432/<name>_shadow"
schemas = [ "public" ]
provisioner = "clean"

[environments.Check]
url = "jdbc:postgresql://<host>:5432/<name>_check"
schemas = [ "public" ]
provisioner = "clean"

[environments.Build]
url = "jdbc:postgresql://<host>:5432/<name>_build"
schemas = [ "public" ]
provisioner = "clean"

[environments.Test]
url = "jdbc:postgresql://<host>:5432/<name>_test"
schemas = [ "public" ]

[environments.Prod]
url = "jdbc:postgresql://<host>:5432/<name>_prod"
schemas = [ "public" ]
```

Development, Test and Prod never get a provisioner. Keep the environment names exactly as written: the pipelines use them. Use your file-editing tool, not a PowerShell command, so the file gets no hidden byte-order mark.

Tell the user in one line which six databases you added.

## C. Save the login in Flyway Desktop

Say that passwords never go in project files, so Flyway Desktop stores the login. Ask:

> Do you use the same login for all six databases?
> 1. Yes (default)
> 2. No
>
> Reply 1 or 2.

**Is Flyway Desktop installed?** On macOS or Linux, ask. On Windows, say you're checking the installed-programs list, then run:

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object DisplayName -like 'Flyway Desktop*' | Select-Object -First 1 -ExpandProperty InstallLocation
```

- **Not installed:** say you're starting the download in their browser, then run `Start-Process https://download.red-gate.com/Flyway_Desktop.exe` (macOS: `open https://download.red-gate.com/FlywayDesktopDarwinArm64.dmg` on Apple silicon, `open https://download.red-gate.com/FlywayDesktopDarwinX64.dmg` on Intel; Linux: give them https://documentation.red-gate.com/fd/installers-172490864.html). They install it, sign in with their Redgate account and reply **done**. Never run the installer yourself. Then run the lookup again. Once it's found, update any profile note that says Desktop isn't installed.
- **A folder:** the app is `<that folder>\flyway-desktop\Flyway Desktop.exe`.

**Open it.** On Windows, say you're starting Flyway Desktop and copying the project's path to their clipboard, then run:

```powershell
Set-Clipboard -Value '<project folder>\flyway.toml'
Start-Process "<app>"
```

`<project folder>` is the full path of the top of the repo (or `<repo>\flyway-projects\<Name>`). If Desktop doesn't stay open, or on macOS or Linux, they start it themselves.

Then send these steps, in these words:

> 1. On Flyway Desktop's home screen, under **Open existing project**, click **Open local file** (older versions: **Open project...**). Go to `<project folder>` and choose `flyway.toml`. (Windows: the path is on your clipboard; paste it into the **File name** box and press Enter.)
> 2. Ignore "Start here". Click **Environments** in the left-hand menu.
> 3. Click **development**, enter your username and password, and save.
>
> Reply **done** when it's saved.

- **Answer 2 (different logins):** add "Repeat step 3 for every environment" before *done*.
- **Answer 1 (same login):** when they say *done*, open `flyway.user.toml`. Copy the `user` and `password` lines under development to each of the other five environments there. If `flyway.user.toml` isn't there, or has no `user` line under development, Desktop hasn't saved the login yet: ask them to click **Save** on **development** again and reply **done**. Only ever copy the lines Desktop saved: never type a username or password into the file yourself. The password line is only a reference to Desktop's secret store. Tell them you did.

## D. Check the connection

Say you're checking Flyway can reach Dev. Run:

```powershell
flyway info -environment=development
```

Success: it connects and lists no migrations. Go to Finish.

If it fails, give the one matching fix in one plain sentence, then run the same command again:

| Error contains | Cause and fix |
|---|---|
| database "<name>_dev" does not exist | The sandbox databases aren't on that server. Set `Next: 04-create-postgresql.md` and go back to it. |
| password authentication failed | The login saved in Flyway Desktop is wrong. They fix it there (C, step 3). |
| Connection refused | Check the host and port in the URLs. |
| `Error parsing config file` | You wrote the file wrongly. Read the line it names and fix it. Never add a second header for a table already in the file. |
| Anything else | Open `playbook/troubleshoot.md`. |

Two failed fixes: open `playbook/troubleshoot.md`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Flyway connected (`flyway.toml`)" to **done**.
- Set `Next: 06-capture.md`.

Tell them in one line: Flyway can reach Dev, and next you'll read Dev's structure into the project. Ask them to reply **next**.
