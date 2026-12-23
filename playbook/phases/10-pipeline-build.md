# Phase 10b: Pipeline: build it and run it

Goal: the pipeline file is in place, the repo has a home, the user has set up the tool and secrets, and a real run deploys a new migration to Test.

**From `project-profile.md` you need:** the Pipeline row (tool, route, where the code and the pipeline live), the platform, the current project's folder, and for an existing project its target and report environments.

**Rules for this phase:**
- Do everything that doesn't need their accounts, secrets or admin rights, and tell them what you did. Never run an installer, never see a token.
- Commit only once they agree. They run `git push`.
- Never run `migrate`, `undo` or `baseline` yourself. Prod stays manual.
- One question per message (or one setup step per message), ending with exactly what to reply.

Read `pipelines/README.md` first, then `pipelines/<tool>/README.md` for the chosen tool.

## A. The pipeline file

Each project gets its own pipeline file, set to the project's folder with `PROJECT_PATH` (`.` for the main project, `flyway-projects/<Name>` for the others) and triggered only by changes to that folder's `migrations/` or `flyway.toml`. "Several projects in one repo" in `pipelines/README.md` says where each tool's copy goes.
- **GitHub Actions:** copy `pipelines/github-actions/flyway.yml` to `.github/workflows/flyway.yml` for the main project, or `.github/workflows/flyway-<Name>.yml` for a project in `flyway-projects/<Name>/`.
- **Other tools, main project:** the file stays where it is.
- **An existing project outside this repo:** the file goes in that project's folder.

Tailor it from `flyway.toml` and the profile:
- Swap `Test` and `Check` for their environment names if they differ.
- **SQL login in Jenkins:** uncomment the login lines. The other tools pick the login secrets up once they're set.
- **Oracle:** remove `-code` from the check command, and pass `FLYWAY_CHECK_CONNECT` (`FLYWAY_<NAME>_CHECK_CONNECT` for a project in `flyway-projects/<Name>/`) from a secret to the check step as an environment variable, so Data Pump can restore Check. Also add `TARGET_DATABASE_USERNAME` and `TARGET_DATABASE_PASSWORD` as secrets.
- **PostgreSQL and MySQL:** set the `TARGET_DATABASE_USERNAME` and `TARGET_DATABASE_PASSWORD` secrets, because these logins always have passwords.
- **No report database** (existing project, choice 2): remove `-changes`, `"-check.buildEnvironment=Check"` and the Check login arguments.
- A separate pipeline repo, a runner label or another agent pool: make the change the tool's README describes.

## B. A repo of its own

The project needs a home of its own, unless the code stays only on this machine. Look at `git -C <folder> remote -v`:
- **`origin` is the sandbox repo** (`RG-AutoPilot/Flyway-QuickStart`): this folder is a clone of it. They create an empty private repo and send you its URL; you run `git remote rename origin sandbox` and `git remote add origin <url>`.
- **`origin` is another repo:** it already has a home, for example their own copy made with GitHub's **Use this template**, or an existing project's repo. Keep it. If it's on GitHub and holds this sandbox, say in one line that it should be private, because it will hold their server and database names.
- **No remote:** they create an empty private repo and send you its URL; you run `git remote add origin <url>`.
- **Not a Git repo** (downloaded as a ZIP, or an existing project's folder): ask before running `git init -b main` there. `-b main` names the branch the pipelines run on. Then they create an empty private repo and send you its URL; you run `git remote add origin <url>`.

Either way, first ask:

> May I commit your project so it can be pushed? It includes `flyway.toml` (server and database names, no passwords), the schema model, the migrations and the pipeline.
> 1. Yes (default)
> 2. I'll commit it myself
>
> Reply 1 or 2.

Then they run `git push -u origin main` (or `git push` once it's set up), which may ask them to sign in.

## C. The Redgate token

When you reach the secrets step, say you'll open Redgate's personal access token page in their browser, then run:

```powershell
Start-Process 'https://identityprovider.red-gate.com/personaltokens?returnUrl=https%3A%2F%2Fportal.red-gate.com%2Fproducts'
```

(macOS: `open`, Linux: `xdg-open`.) Put the link in your message too. They sign in with the Redgate account that holds their Enterprise licence, create a token and copy it straight away, because it's shown only once. They paste it into the `FLYWAY_TOKEN` secret themselves. Never ask to see it. `FLYWAY_EMAIL` is the email of that same Redgate account (their Redgate ID), not another work address.

**GitHub:** say plainly that both are **Repository secrets** (the **Secrets** tab, **New repository secret**), not **Environment secrets**: both jobs need them, and only the deploy job runs in an environment.

## D. Set up the tool

- **Route 1 (this machine):** walk them through the README's "Set it up on this machine", one step per message. They run the installers and registration commands and enter every secret themselves. The runner or agent runs in a terminal window as them, so Windows sign-in and Flyway work as they do now. Tell them it only picks up runs while that window stays open.
- **Route 2 (team's tool):** walk them through the README's "Use your team's…" section, one step per message. If someone else runs the tool, offer to write a short note for them listing the runner, secrets and pipeline path it needs.

## E. First run

They start it by hand. Nothing is pending, so it only proves the runner, licence, connections and report; they open the report from the run's artifacts. Then the real thing:
1. In the sandbox, they make another small change in Dev, and you capture it and generate the next migration (the commands in `08-first-migration.md`, sections B and C). In an existing project, they generate one the way they usually do.
2. With their OK, you commit it, and they push.
3. The pipeline builds the report on Check and deploys to Test.
4. They confirm with `flyway info -environment=Test`.

Prod stays manual.

## F. If a run fails

| Symptom | Cause and fix |
|---|---|
| Can't reach the server, or `Login failed for user 'NT AUTHORITY\NETWORK SERVICE'` | The runner can't reach the server, or its account has no access. A runner installed as a service runs as another Windows account (`NT AUTHORITY\NETWORK SERVICE` by default), so Windows sign-in fails there though it works for them. Run it as them in a terminal window, or give that account access. |
| A secret is missing or empty | They add it in the tool (names above). |
| `flyway` not recognised | Flyway isn't on the runner's `PATH`. |
| "running scripts is disabled on this system" (GitHub Actions) | Windows blocks PowerShell scripts. They run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once, as the runner's account, then start a fresh run. |
| "Cannot open backup device" | The baseline backup doesn't exist on that server. Go back to the readiness checks in `10-pipeline.md`. |
| Anything else | `playbook/troubleshoot.md` |

The baseline backup must be readable by the SQL Server the pipeline connects to. On the same server, that's already the case.

**After a fix, say exactly how it runs again.** A push starts the pipeline only when it changes the project's `migrations/` or `flyway.toml` (Jenkins: any new commit). Never say a run will start unless the fix touches one of those. Otherwise, once they've pushed, they start a fresh run by hand: **Run workflow** (GitHub), **Run pipeline** (Azure DevOps, GitLab) or **Build Now** (Jenkins). Not **Re-run** or **Retry**: those repeat the failed run's commit, without the fix.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Pipeline (optional)" to **done**, with the tool and where it runs.
- Set `Next: 11-wrap-up.md`.

Tell them in one line that the pipeline works, and ask them to reply **next**.
