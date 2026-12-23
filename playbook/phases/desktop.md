# Flyway Desktop: install and open the project

Goal: Flyway Desktop, Redgate's app for Flyway, is installed and has this project open. Use it whenever the user says **desktop**, or a phase sends you here.

**From `project-profile.md` you need:** the current project's folder.

**Rules for this file:**
- Never run an installer yourself. You may start the download and start the app.
- The installed-programs lookup below is the one exception to "don't search the machine".
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Is it installed?

**Windows:** say you're checking the installed-programs list, then run:

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object DisplayName -like 'Flyway Desktop*' | Select-Object -First 1 -ExpandProperty InstallLocation
```

No output means it isn't installed. Otherwise the app is `<InstallLocation>\flyway-desktop\Flyway Desktop.exe`.

**macOS or Linux:** ask whether it's installed.

## B. Offer

**Installed:**

> Would you like me to start Flyway Desktop, Redgate's app for Flyway, and help you open your project in it? The project is already set up for it.
> 1. Yes (default)
> 2. Not now
>
> Reply 1 or 2.

**Not installed:**

> Flyway Desktop, Redgate's app for Flyway, isn't installed yet. Shall I download it for you? Your project is already set up for it. Installers: https://documentation.red-gate.com/fd/installers-172490864.html
> 1. Yes, start the download (default)
> 2. Not now
>
> Reply 1 or 2.

**Not now:** they can say *desktop* any time, and the link is in your message. Go to Finish.

## C. Download

Say you're starting the download in their browser, then run:
- Windows: `Start-Process https://download.red-gate.com/Flyway_Desktop.exe`
- macOS: `open https://download.red-gate.com/FlywayDesktopDarwinArm64.dmg` (Apple silicon) or `open https://download.red-gate.com/FlywayDesktopDarwinX64.dmg` (Intel)
- Linux: give them the installers page: https://documentation.red-gate.com/fd/installers-172490864.html

They run the installer from their Downloads folder and sign in with their Redgate account. Ask them to reply **done**. Then run the lookup in A again and go to D.

## D. Open it

Flyway Desktop ignores a project path given on its command line, so it can't load the project by itself. Get them as close as you can.

`<project folder>` is the full path of the current project's folder: the top of the repo for the main project, or `<repo>\flyway-projects\<Name>`.

1. Say you're starting Flyway Desktop and copying the path of this project's `flyway.toml` to their clipboard. On Windows, run:

   ```powershell
   Set-Clipboard -Value '<project folder>\flyway.toml'
   Start-Process "<app>"
   ```

   Some AI tools close programs they start when the command ends. If it doesn't stay open, run:

   ```powershell
   Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = '"<app>"' }
   ```

   or ask them to start it from the Start menu. On macOS or Linux, they start it themselves.

2. Send these words, with the full paths filled in:

   > On Flyway Desktop's home screen, under **Open existing project**, click **Open local file** (older versions: **Open project...**). Go to this project's folder, `<project folder>`, and choose `flyway.toml`.

   On Windows, add: "The full path is on your clipboard, so you can paste it into the **File name** box and press Enter." If Desktop asks them to sign in, they use their Redgate account. If a page says "Start here", they can ignore it.

3. Ask them to reply **done** once the project is open. Never say it's loaded until they confirm.

## E. Once it's open

Tell them: **Schema model** compares Dev with `schema-model/`, and **Generate migrations** writes migrations, the same work you did on the command line. Desktop and the command line share this project's files.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

On Windows, note in `project-profile.md` whether Flyway Desktop is installed (in the decision log). Don't change `Next:`. Go back to the `Next:` file, or to the phase that sent you here, and carry on.
