# Phase 07: Set the baseline (PostgreSQL)

Goal: a baseline script `B001…` in `migrations/` that rebuilds Dev exactly, and Test and Prod marked as starting from it.

**From `project-profile.md` you need:** nothing new. The schema model must already be captured.

**Rules for this phase:**
- You run only `flyway diff` commands that read development and build shadow. Never run `baseline`, `migrate`, `clean` or `repair`.
- The user runs `baseline` on Test and Prod themselves.
- Never hand-write or edit the baseline script: Flyway writes it.

## A. Write the baseline script

Explain in one line: "Your baseline is the starting point, so Flyway only deploys changes from here on." Then say: "Your platform doesn't support Backup as Baseline, so Flyway will write your starting point as a SQL script into `migrations/`. It only reads Dev." Run:

```powershell
flyway diff generate "-diff.source=development" "-diff.target=empty" "-generate.types=baseline" "-generate.description=Baseline" "-generate.version=001"
```

Show the `B001…` file as a link and summarise it in two or three lines (roughly how many tables, views and functions). If Flyway added a timestamp to its version, note that full version: the `baseline` commands in C use it, quoted.

## B. Prove it rebuilds Dev

Do this before anything changes in Dev. Say: "I'll have Flyway build the Shadow database from that script and compare it with Dev. It only changes Shadow." Run:

```powershell
flyway diff "-diff.source=development" "-diff.target=migrations" "-diff.buildEnvironment=shadow"
```

Success: no differences. Go to C.

If it lists differences, show them. Usually they're objects to leave out with a filter, or objects that depend on another database. There's no `Filter.scpf` on PostgreSQL: to leave objects out, they use Flyway Desktop's filter, which writes `filter.rgf`. After changing a filter, generate the baseline again (A), then run B again with `"-diff.rebuild=true"` added, so Flyway rebuilds Shadow instead of reusing it.

Get the baseline right here. Never regenerate it after they've changed Dev, or their change becomes part of the starting point and Test and Prod no longer match it.

## C. Mark Test and Prod

Test and Prod were restored from the same dump, so they're already at the starting point and only need marking. Ask them to run this in a terminal opened in this folder, or their AI tool's own terminal, not in psql or pgAdmin. "It records that each database is at the baseline. It changes no tables."

```powershell
flyway baseline -environment=Test -baselineVersion=001
flyway baseline -environment=Prod -baselineVersion=001
```

If Flyway added a timestamp to the version in A, use that full version, quoted, in place of `001`.

Success says "Successfully baselined schema with version: 001" for each. Ask them to reply **done**, or paste the error. If it fails, open `playbook/troubleshoot.md`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Baseline set (Test and Prod marked)" to **done**.
- Add to the decision log: `<today> - baseline script B001 generated from Dev - PostgreSQL has no Backup as Baseline`.
- Set `Next: 08-first-migration.md`.

Tell them in one line: the baseline is set, and next they make a small change in Dev and Flyway writes the migration. Ask them to reply **next**.
