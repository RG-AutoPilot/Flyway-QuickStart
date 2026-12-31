# Phase 07: Set the baseline (Oracle)

Goal: Flyway can restore the Data Pump baseline into Shadow, and Test and Prod are marked as starting from it.

**From `project-profile.md` you need:** the dump file and the baseline method, and whether this is the main project or one in `flyway-projects/<Name>/`.

**Rules for this phase:**
- You run `flyway info` only against `shadow`. The user runs `baseline` on Test and Prod, never you, even if asked.
- Never ask to see a password or a connect variable's value.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

Explain in one line: "Your baseline dump is the starting point, so Flyway only deploys changes from here on."

For a project in `flyway-projects/<Name>/`, add `"-workingDirectory=flyway-projects/<Name>"` to your command, and start the user's commands with `Set-Location flyway-projects\<Name>`.

## A. Prove Flyway can use the dump

Say: "I'll ask Flyway to restore your baseline into the Shadow database. It only touches Shadow and takes a minute or two." Run:

```powershell
flyway info -environment=shadow
```

Success: it shows Shadow at version 001. This also proves the `${env.FLYWAY_SHADOW_CONNECT}` connect variable works.

| Error or symptom | Cause and fix |
|---|---|
| The connect variable is empty or not found | They haven't set `FLYWAY_SHADOW_CONNECT` (or `FLYWAY_<NAME>_SHADOW_CONNECT`), or the terminal and AI tool weren't restarted after setting it. |
| `ORA-39087` or `ORA-29283` | The `FLYWAY_DUMP` folder doesn't exist on the database server, or Oracle can't read it. |
| A login that can't import | The schema user is missing `IMP_FULL_DATABASE` or rights on `FLYWAY_DUMP`: the create script grants them, so check it finished in every PDB. |
| Anything else | Open `playbook/troubleshoot.md`. |

## B. Baseline script instead (only if the profile's Baseline method is "baseline script")

Data Pump isn't available to them, so Flyway writes the starting point as a SQL script instead, and shadow, Check and Build use `provisioner = "clean"`. Say: "I'll write the baseline script into `migrations/`. It only reads Dev." Run:

```powershell
flyway diff generate "-diff.source=development" "-diff.target=empty" "-generate.types=baseline" "-generate.description=Baseline" "-generate.version=001"
```

Show the `B001…` file and summarise it. If Flyway added a timestamp to its version, use that full version, quoted, in the `baseline` commands in C. Then say: "I'll build the Shadow database from that script and compare it with Dev. It only changes Shadow." Run:

```powershell
flyway diff "-diff.source=development" "-diff.target=migrations" "-diff.buildEnvironment=shadow"
```

It should find no differences. After changing the baseline or a filter, add `"-diff.rebuild=true"`. Get the baseline right now: never regenerate it after they've changed Dev.

## C. Mark Test and Prod (they run it)

Test and Prod were imported from the same dump, so they're already at the starting point and only need marking. Ask them to run this in a terminal opened in this folder (PowerShell or any other), or their AI tool's own terminal, not in SQL Developer or SQL*Plus. Say: "It records that each database is at the baseline. It changes no tables."

```powershell
flyway baseline -environment=Test -baselineVersion=001
flyway baseline -environment=Prod -baselineVersion=001
```

Success says "Successfully baselined schema with version: 001" for each. Ask them to reply **done**, or paste the error.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`, set "Baseline set (Test and Prod marked)" to **done**, and `Next: 08-first-migration.md`.

Tell them in one line: the baseline is set, and next they'll make a small change in Dev for Flyway to turn into a migration. Ask them to reply **next**.
