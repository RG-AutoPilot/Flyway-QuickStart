# Phase 08: Your first migration

Goal: the user changes Dev, Flyway writes the migration and its undo script, and a self-check proves they rebuild Dev.

**From `project-profile.md` you need:** the platform and the database names.

**Rules for this phase:**
- Flyway writes the migrations. Never hand-write or edit a migration, and never change one that has been applied.
- You run `flyway diff`, `diff model` and `diff generate` only, against `development` and `shadow`. Never run SQL against their databases: give them the SQL and they run it.
- On Windows PowerShell, wrap every Flyway argument that contains a dot in double quotes, as below.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

**A project in `flyway-projects/<Name>/`:** add `"-workingDirectory=flyway-projects/<Name>"` to every Flyway command, and look in that folder's `schema-model/` and `migrations/`.

## A. A small change in Dev

Ask them to make one small, harmless change in **Dev**, such as adding a nullable column or a new table:

> Make one small change in your Dev database, such as a new nullable column or a new table. Shall I write the SQL for you?
> 1. Yes, write it for me (default)
> 2. I'll write it myself
>
> Reply 1 or 2, then **done** once you've run it on Dev.

For 1, write the SQL for a real table in `schema-model/` and tell them to run it on Dev only, in their database tool (SSMS or Azure Data Studio on SQL Server; SQL Developer on Oracle; psql or pgAdmin on PostgreSQL; mysql or MySQL Workbench on MySQL).

## B. Capture

When they say *done*, run:

```powershell
flyway diff model "-diff.source=development" "-diff.target=schemaModel"
```

Show the change in plain words.

## C. Generate

Say: "Flyway now restores the shadow from your baseline, compares it with your schema model, and writes the migration and its undo script. It takes a couple of minutes." Run:

```powershell
flyway diff generate "-diff.source=schemaModel" "-diff.target=migrations" "-diff.buildEnvironment=shadow" "-generate.types=versioned,undo" "-generate.description=<short_name>"
```

If `migrations/` has no `V` scripts yet, add `"-generate.version=002"` so it lands above the baseline (001).

If your AI tool has the Flyway MCP server connected, you may use its develop-migrations tools for B and C instead.

## D. Show

Link the new `V` and `U` files and explain each in a sentence: the `V` script makes the change, the `U` script undoes it. Say: "Flyway wrote these, not us."

## E. Self-check

Run:

```powershell
flyway diff "-diff.source=schemaModel" "-diff.target=migrations" "-diff.buildEnvironment=shadow"
```

It should find no differences. That proves the baseline plus the migration rebuild Dev's structure. Say plainly that it shows the script runs, not that it's safe at production volume.

If something fails, the common causes are invalid objects, or objects that depend on another database or a filtered object. Otherwise open `playbook/troubleshoot.md`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "First migration generated" to **done**.
- Set `Next: 09-workflows.md`.

Tell them in one line: their Flyway project works, and next they can try deploying, checking, drift and undo themselves. Ask them to reply **next**.
