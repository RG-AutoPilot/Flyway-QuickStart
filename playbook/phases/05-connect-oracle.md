# Phase 05: Connect Flyway (Oracle)

Goal: `flyway.toml` knows the six sandbox PDBs, Flyway Desktop holds the login, and Flyway can reach Dev.

**From `project-profile.md` you need:** host and port, the sandbox name (`<NAME>`), the schema (`<SCHEMA>`), the dump file name, and whether this is the main project or one in `flyway-projects/<Name>/`.

**Rules for this phase:**
- You edit `flyway.toml`, with the user's agreement. Never put a password in it, or in any file.
- The only Flyway command you run here is `flyway info -environment=development`.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. The project settings (main project only)

The shipped `flyway.toml` is for SQL Server. Ask:

> The project file is set up for SQL Server. May I switch it to Oracle? It keeps the project's id and drops the SQL Server settings.
> 1. Yes (default)
> 2. No
>
> Reply 1 or 2.

**Stop here:** send this question on its own and wait for the reply. Don't change `flyway.toml` in this turn. Only after they answer 1, replace the settings below and then write the environments in B.

With their OK, replace everything above the environments section with the block below. Keep the existing `id`, and drop the `[flyway.sqlserver…]` and `[redgateCompare.sqlserver…]` sections:

```toml
databaseType = "Oracle"
id = "<keep the existing id>"
name = "Flyway Setup Sandbox"

[flyway]
locations = [ "filesystem:migrations" ]
mixed = true
outOfOrder = false
schemaModelLocation = "schema-model"
validateMigrationNaming = true

  [flyway.check]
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
```

**A project in `flyway-projects/<Name>/`:** skip this section, because `flyway init` already wrote the Oracle settings. Go to B.

## B. Write the environments

Say: "I'll add your databases to `flyway.toml` so Flyway knows where they are."

Replace the commented environments block (from the dashed `# ----` line just above `# ENVIRONMENTS` to the end of the file) with the text below. Fill in `<host>`, `<port>`, `<NAME>` (uppercase) and `<SCHEMA>` (uppercase). `schemas` goes on each environment: never under `[flyway]`, which Flyway rejects ("Unknown: 'flyway.schemas'").

For a project in `flyway-projects/<Name>/`, also change: `flyway_baseline.dmp` to `<name>_baseline.dmp` (lowercase, for example `hr_baseline.dmp`), and the three connect variables to `FLYWAY_<NAME>_SHADOW_CONNECT`, `FLYWAY_<NAME>_CHECK_CONNECT` and `FLYWAY_<NAME>_BUILD_CONNECT` (uppercase). If the user brought their own dump file, use its name.

If the profile's Baseline method is "baseline script" (Data Pump isn't available to them): shadow, Check and Build get `provisioner = "clean"` and no `resolvers.backup` blocks.

```toml
[environments.development]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_DEV"
schemas = [ "<SCHEMA>" ]

[environments.shadow]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_SHADOW"
schemas = [ "<SCHEMA>" ]
provisioner = "backup"

  [environments.shadow.resolvers.backup]
  backupFilePath = "FLYWAY_DUMP:flyway_baseline.dmp"
  backupVersion = "001"
  oracle.connectionIdentifier = "${env.FLYWAY_SHADOW_CONNECT}"
  oracle.importContent = "METADATA_ONLY"

[environments.Check]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_CHECK"
schemas = [ "<SCHEMA>" ]
provisioner = "backup"

  [environments.Check.resolvers.backup]
  backupFilePath = "FLYWAY_DUMP:flyway_baseline.dmp"
  backupVersion = "001"
  oracle.connectionIdentifier = "${env.FLYWAY_CHECK_CONNECT}"
  oracle.importContent = "METADATA_ONLY"

[environments.Build]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_BUILD"
schemas = [ "<SCHEMA>" ]
provisioner = "backup"

  [environments.Build.resolvers.backup]
  backupFilePath = "FLYWAY_DUMP:flyway_baseline.dmp"
  backupVersion = "001"
  oracle.connectionIdentifier = "${env.FLYWAY_BUILD_CONNECT}"
  oracle.importContent = "METADATA_ONLY"

[environments.Test]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_TEST"
schemas = [ "<SCHEMA>" ]

[environments.Prod]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_PROD"
schemas = [ "<SCHEMA>" ]
```

Keep the environment names exactly as written: the pipelines use them. Use your file-editing tool, not a PowerShell command, so the file gets no hidden byte-order mark. Tell the user in one line which six PDBs you added.

Note for you: using `${env.…}` here is not from Redgate's docs. Phase 07's `flyway info -environment=shadow` confirms it works.

## C. The connect variables (they set them)

Data Pump's connection identifier carries a password (`<SCHEMA>/<password>@<host>:<port>/<NAME>_SHADOW`, or an Oracle Wallet alias), so it never goes in a file. Tell them to set three user environment variables themselves, one per scratch PDB: `FLYWAY_SHADOW_CONNECT`, `FLYWAY_CHECK_CONNECT` and `FLYWAY_BUILD_CONNECT` (in a `flyway-projects/<Name>/` project, the `FLYWAY_<NAME>_…_CONNECT` names), each set to `<SCHEMA>/<password>@<host>:<port>/<NAME>_SHADOW`, `…_CHECK` or `…_BUILD`. Then they restart the terminal and the AI tool so it sees them. Never ask to see the values. Ask them to reply **done**.

## D. The login, in Flyway Desktop

Oracle logins always go through Flyway Desktop. The schema user and its password are the same in every PDB, so it's one login for all six.

**Is Flyway Desktop installed?** On Windows, say you're checking the installed-programs list, then run:

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object DisplayName -like 'Flyway Desktop*' | Select-Object -First 1 -ExpandProperty InstallLocation
```

- **No output:** say you're starting the download in their browser, run `Start-Process https://download.red-gate.com/Flyway_Desktop.exe`, and ask them to install it, sign in with their Redgate account and reply **done**. Never run the installer yourself. Then run the lookup again. Once it's found, update any profile note that says Desktop isn't installed. On macOS or Linux, give them https://documentation.red-gate.com/fd/installers-172490864.html.
- **A folder:** the app is `<that folder>\flyway-desktop\Flyway Desktop.exe`.

**Open it.** Say you're starting Flyway Desktop and copying the project's path to their clipboard. Run:

```powershell
Set-Clipboard -Value '<project folder>\flyway.toml'
Start-Process "<app>"
```

`<project folder>` is the full path of the top of the repo (or `<repo>\flyway-projects\<Name>`). If Desktop doesn't stay open, ask them to start it from the Start menu. Then send:

> 1. On Flyway Desktop's home screen, under **Open existing project**, click **Open local file** (older versions: **Open project...**). The path is on your clipboard: paste it into the **File name** box and press Enter.
> 2. Ignore "Start here". Click **Environments** in the left-hand menu.
> 3. Click **development**, enter the schema user's name (`<SCHEMA>`) and the password you gave it, and save.
>
> Reply **done** when it's saved.

When they say *done*, open `flyway.user.toml`. Copy the `user` and `password` lines under development to each of the other five environments there. If `flyway.user.toml` isn't there, or has no `user` line under development, Desktop hasn't saved the login yet: ask them to click **Save** on **development** again and reply **done**. Only ever copy the lines Desktop saved: never type a username or password into the file yourself. The password line is only a reference to Desktop's secret store. Tell them you did.

## E. Check the connection

Say you're checking Flyway can reach Dev. Run:

```powershell
flyway info -environment=development
```

Success: it connects and lists no migrations. If it fails:

| Error contains | Cause and fix |
|---|---|
| `Unknown: 'flyway.schemas'` | `schemas` is under `[flyway]`. Move it onto each environment. |
| `Error parsing config file` | You wrote the file wrongly. Read the line it names and fix it. |
| Anything else | Open `playbook/troubleshoot.md`. |

Two failed fixes: open `playbook/troubleshoot.md`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`, set "Flyway connected (`flyway.toml`)" to **done**, and `Next: 06-capture.md`.

Tell them in one line: Flyway can reach Dev, and next you'll read Dev's structure into the project. Ask them to reply **next**.
