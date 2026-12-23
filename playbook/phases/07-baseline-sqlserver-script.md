# Phase 07: Set the baseline with a script (SQL Server)

Use this when "Baseline method" is `baseline script` (Azure SQL, or the structure copy failed). Flyway writes the starting point as a SQL script in `migrations/`.

Goal: a `B001…` baseline script that rebuilds Dev exactly, and Test and Prod marked as starting from it.

**From `project-profile.md` you need:** `has_full_text` (in "Server kind"), and the database names.

**Rules for this phase:**
- You run `flyway diff` and `flyway diff generate` against development and shadow only. Never hand-write or edit the baseline script.
- The user runs `flyway baseline` on Test and Prod. Never run it yourself, even if asked: say you're blocked from changing their deployment targets, and guide them instead.
- Ask before changing `flyway.toml` or `Filter.scpf`, then say what you changed.
- One question per message. End every message with exactly what to reply.

Explain in one line: "Your baseline script is the starting point, so Flyway only deploys changes from here on."

## A. Full-text first (only if `has_full_text` was 0)

Say in one line that this server can't build full-text indexes, so Flyway will leave them out. With their OK, set `ignoreFullTextIndexing = true` under `[redgateCompare.sqlserver.options.ignores]` in `flyway.toml` (it's already there as `false`; change it, don't add a second line). After generating the baseline (B), search it for `CONTAINS` and `FREETEXT`; leave any procedures that use them out with `Filter.scpf`, then generate it again.

## B. Write the baseline script

Say: "I'll write the baseline script into `migrations/`. It only reads Dev." Run:

```powershell
flyway diff generate "-diff.source=development" "-diff.target=empty" "-generate.types=baseline" "-generate.description=Baseline" "-generate.version=001"
```

Show the `B001…` file as a link and summarise it in a few plain lines. If Flyway added a timestamp to its version, use that full version, quoted, in the `baseline` commands in D.

## C. Prove it rebuilds Dev, before anything changes in Dev

Say: "I'll build the Shadow database from that script and compare it with Dev. It only changes Shadow." Run:

```powershell
flyway diff "-diff.source=development" "-diff.target=migrations" "-diff.buildEnvironment=shadow"
```

Success: no differences.

| Problem | Fix |
|---|---|
| Full-text objects fail to build (a full-text catalog or index, or procedures using `CONTAINSTABLE` or `FREETEXTTABLE`) | The server has no Full-Text Search, common in containers. With their OK, set `ignoreFullTextIndexing = true` in `flyway.toml`, leave the procedures out with `Filter.scpf`, generate the baseline again (B), and repeat this check. |
| Differences after you changed the baseline or a filter | Add `"-diff.rebuild=true"` to the command, so Flyway rebuilds Shadow instead of reusing it. |
| Anything else | Open `playbook/troubleshoot.md`. |

Get the baseline right here. **Never regenerate it after they've changed Dev**, or their change becomes part of the starting point and Test and Prod no longer match it.

## D. Mark Test and Prod

They're full copies of the same source, so they're already at the starting point and only need marking. Ask them to run these in a terminal opened in this folder (PowerShell, Command Prompt or any other) or their AI tool's own terminal if it has one, **not in SSMS**. For a project in `flyway-projects/<Name>/`, they run `Set-Location flyway-projects\<Name>` first.

> It records that each database is at the baseline. It changes no tables.
>
> ```powershell
> flyway baseline -environment=Test -baselineVersion=001
> flyway baseline -environment=Prod -baselineVersion=001
> ```
>
> Success says "Successfully baselined schema with version: 001" for each. Reply **done**, or paste the error.

If the baseline's version carried a timestamp, use that full version, quoted, instead of `001`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

When they say *done*, in `project-profile.md`:
- Set "Baseline set (Test and Prod marked)" to **done**.
- If you changed filters or `ignoreFullTextIndexing`, note it under "Things Flyway ignores (filters)".
- Set `Next: 08-first-migration.md`.

Tell them in one line that next they'll make a small change in Dev and Flyway will write the migration, and open that file.
