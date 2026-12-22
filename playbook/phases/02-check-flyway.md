# Phase 02: Check Flyway

Goal: the Flyway command line is installed and signed in to Flyway Enterprise. Do it quietly: if all is well, one line is enough.

**From `project-profile.md` you need:** the starting point (`new sandbox` or `existing project`).

**Rules for this phase:**
- You run `flyway --version` and the Flyway Desktop lookup. The user runs the installer and the sign-in.
- Never ask for, show or store a password, token or permit.
- Never edit `flyway.toml` here.

## A. Is Flyway installed?

Say you're checking Flyway is installed, then run:

```powershell
flyway --version
```

| Result | What to do |
|---|---|
| Not found | Ask them to run the command below in PowerShell in this folder. It installs the Flyway CLI to `C:\FlywayCLI` for their user. `-ExecutionPolicy Bypass` lets this one script run on a PC that blocks PowerShell scripts, which is Windows' default. Then they restart the terminal and the AI tool, and reply **done**. Run `flyway --version` again. |
| Says Community, or asks to sign in | They run `flyway auth -IAgreeToTheEula`. It opens a browser to sign in with the Redgate account that holds their Enterprise licence. Backup as Baseline needs Enterprise. Run `flyway --version` again. |
| Complains about a setting in `flyway.toml` | Their Flyway is too old. They update it. Don't edit the file. |
| Shows Enterprise | Go to B. |

The installer command:

```powershell
$env:FLYWAY_PATH_LOCATION='User'; powershell -ExecutionPolicy Bypass -File .\Scripts\Flyway_DownloadAndInstallCLI.ps1
```

If the installer says "running scripts is disabled on this system", they ran it without `-ExecutionPolicy Bypass`: give them the command above again.

## B. Flyway Desktop (Windows only)

Say you're checking the installed-programs list for Flyway Desktop, then run:

```powershell
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object DisplayName -like 'Flyway Desktop*' | Select-Object -First 1 -ExpandProperty InstallLocation
```

No output means it isn't installed. Note in the profile whether it is. If it isn't, say in one line that you'll download it for them when it's useful (it's needed for SQL logins and handy for trying things in a UI), and that they can say **desktop** any time.

On macOS or Linux, skip this.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Welcome and Flyway check" to **done**, noting the Flyway edition and whether Flyway Desktop is installed.
- Starting point `new sandbox`: set `Next: 03-platform.md`.
- Starting point `existing project`: set `Next: existing-project.md`.

If everything was fine, just say "Flyway's installed and ready" and open the next file straight away.
