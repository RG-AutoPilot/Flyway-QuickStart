# Phase 05: Connect Flyway (SQL Server)

Goal: `flyway.toml` knows the six sandbox databases, and Flyway can reach Dev.

**From `project-profile.md` you need:** the server, the sign-in (Windows or SQL login), the database prefix, the baseline backup file and the baseline method.

**Rules for this phase:**
- You edit `flyway.toml`. Never put a password in it, or in any file.
- The only Flyway command you run here is `flyway info -environment=development`.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Write the environments

Say: "I'll add your databases to `flyway.toml` so Flyway knows where they are."

In `flyway.toml`, replace everything from the dashed `# ----` line just above `# ENVIRONMENTS` to the end of the file with the text below. Fill in:
- `<host>`: the server from the profile.
  - `localhost` stays `localhost`.
  - A port written `localhost,1435` becomes `localhost:1435`.
  - A named instance `<host>\<instance>` becomes `<host>;instanceName=<instance>`: `localhost\SQLEXPRESS` becomes `localhost;instanceName=SQLEXPRESS`, and `LAP-042\SQLEXPRESS` becomes `LAP-042;instanceName=SQLEXPRESS`. Never put a backslash in a URL: Flyway rejects the file.
- `<Prefix>`: the database prefix from the profile.
- `<baseline file>`: the baseline backup file from the profile, for example `Sales_FlywayBaseline.bak`.
- **SQL login:** delete `integratedSecurity=true;` from all six URLs.
- **Baseline method is "baseline script":** in shadow, Check and Build, write `provisioner = "clean"` and leave out the three `resolvers.backup` blocks.

```toml
[environments.development]
url = "jdbc:sqlserver://<host>;databaseName=<Prefix>_Dev;encrypt=optional;integratedSecurity=true;trustServerCertificate=true"

[environments.shadow]
url = "jdbc:sqlserver://<host>;databaseName=<Prefix>_Shadow;encrypt=optional;integratedSecurity=true;trustServerCertificate=true"
provisioner = "backup"

[environments.shadow.resolvers.backup]
backupFilePath = '<baseline file>'
backupVersion = "001"
sqlserver.generateWithMove = true

[environments.Check]
url = "jdbc:sqlserver://<host>;databaseName=<Prefix>_Check;encrypt=optional;integratedSecurity=true;trustServerCertificate=true"
provisioner = "backup"

[environments.Check.resolvers.backup]
backupFilePath = '<baseline file>'
backupVersion = "001"
sqlserver.generateWithMove = true

[environments.Build]
url = "jdbc:sqlserver://<host>;databaseName=<Prefix>_Build;encrypt=optional;integratedSecurity=true;trustServerCertificate=true"
provisioner = "backup"

[environments.Build.resolvers.backup]
backupFilePath = '<baseline file>'
backupVersion = "001"
sqlserver.generateWithMove = true

[environments.Test]
url = "jdbc:sqlserver://<host>;databaseName=<Prefix>_Test;encrypt=optional;integratedSecurity=true;trustServerCertificate=true"

[environments.Prod]
url = "jdbc:sqlserver://<host>;databaseName=<Prefix>_Prod;encrypt=optional;integratedSecurity=true;trustServerCertificate=true"
```

Keep the environment names exactly as written: the pipelines use them. Use your file-editing tool, not a PowerShell command, so the file gets no hidden byte-order mark.

Tell the user in one line which six databases you added.

**Windows sign-in:** go to C. **SQL login:** go to B.

## B. SQL login: save it in Flyway Desktop

Say that passwords never go in project files, so Flyway Desktop stores the login. Ask:

> Do you use the same login for all six databases?
> 1. Yes (default)
> 2. No
>
> Reply 1 or 2.

**Is Flyway Desktop installed?** Say you're checking the installed-programs list, then run:

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object DisplayName -like 'Flyway Desktop*' | Select-Object -First 1 -ExpandProperty InstallLocation
```

- **No output:** it isn't installed. Say you're starting the download in their browser, run `Start-Process https://download.red-gate.com/Flyway_Desktop.exe`, and ask them to install it, sign in with their Redgate account and reply **done**. Never run the installer yourself. Then run the lookup again. Once it's found, update any profile note that says Desktop isn't installed.
- **A folder:** the app is `<that folder>\flyway-desktop\Flyway Desktop.exe`.

**Open it.** Say you're starting Flyway Desktop and copying the project's path to their clipboard. Run:

```powershell
Set-Clipboard -Value '<project folder>\flyway.toml'
Start-Process "<app>"
```

`<project folder>` is the full path of the top of the repo (or `<repo>\flyway-projects\<Name>` for a further project). If Desktop doesn't stay open, ask them to start it from the Start menu.

Then send these steps, in these words:

> 1. On Flyway Desktop's home screen, under **Open existing project**, click **Open local file** (older versions: **Open project...**). The path is on your clipboard: paste it into the **File name** box and press Enter.
> 2. Ignore "Start here". Click **Environments** in the left-hand menu.
> 3. Click **development**, enter your username and password, and save.
>
> Reply **done** when it's saved.

- **Answer 2 (different logins):** add "Repeat step 3 for every environment" before *done*.
- **Answer 1 (same login):** when they say *done*, open `flyway.user.toml`. Copy the `user` and `password` lines under development to each of the other five environments there. If `flyway.user.toml` isn't there, or has no `user` line under development, Desktop hasn't saved the login yet: ask them to click **Save** on **development** again and reply **done**. Only ever copy the lines Desktop saved: never type a username or password into the file yourself. The password line is only a reference to Desktop's secret store. Tell them you did.

## C. Check the connection

Say you're checking Flyway can reach Dev. Run:

```powershell
flyway info -environment=development
```

Success: it connects and lists no migrations. Go to D.

If it fails, give the one matching fix in one plain sentence, then run the same command again:

| Error contains | Cause and fix |
|---|---|
| `Cannot open database "<Prefix>_Dev" requested by the login` | The sandbox databases don't exist on that server. Set `Next: 04-create-sqlserver.md` and go back to it. Never carry on without them. |
| `The TCP/IP connection to the host` | TCP/IP is off, which is usual on new Express and Developer installs. They turn it on in SQL Server Configuration Manager (**SQL Server Network Configuration**, **Protocols for <instance>**, **TCP/IP**, **Enable**), then restart the SQL Server service in **Services**. |
| A named instance can't be reached | The SQL Server Browser service is probably off. Use the instance's port instead (`<host>:<port>`). It's in SQL Server Configuration Manager, under the instance's **TCP/IP**, **IP Addresses**, **IPAll**. |
| `Error parsing config file` | You wrote the file wrongly. Read the line it names, fix it, and check for a backslash in a URL. |
| Anything else | Open `playbook/troubleshoot.md`. |

Two failed fixes: open `playbook/troubleshoot.md`.

## D. Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Flyway connected (`flyway.toml`)" to **done**.
- Set `Next: 06-capture.md`.

Tell them in one line: Flyway can reach Dev, and next you'll read Dev's structure into the project. Ask them to reply **next**.
