# Phase 06: Capture your database (the schema model)

Goal: Dev's structure is saved as files in `schema-model/`, and the user agrees it looks right.

**From `project-profile.md` you need:** the platform, the baseline method, and whether the database is large or complex.

**Rules for this phase:**
- The only Flyway command you run here is `flyway diff model` against `development`. It only reads Dev.
- Never create, change or drop objects yourself. Never run SQL against their databases.
- On Windows PowerShell, wrap every Flyway argument that contains a dot in double quotes, as below.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

**A project in `flyway-projects/<Name>/`:** add `"-workingDirectory=flyway-projects/<Name>"` to every Flyway command, and read `schema-model/` and the filter file in that folder.

## A. Capture

Say: "I'll read your Dev database and save its structure as files in `schema-model/`. It only reads Dev and takes a minute or two." Run:

```powershell
flyway diff model "-diff.source=development" "-diff.target=schemaModel"
```

If your AI tool has the Flyway MCP server connected, you may use its develop-migrations tools for this instead.

## B. Summarise

Summarise in plain words: roughly how many tables, views and procedures, and anything odd. For a large or complex database, look for objects that reference other databases or linked servers, and ask whether to leave them out.

Show them where the files are, so they can open one: link the `schema-model/` folder and list its subfolders with file counts, for example `schema-model/Tables/` (71 files).

**Nothing captured:** Dev has no tables. The source was wrong or empty: set `Next:` back to the platform's `04-create-<platform>.md` file and fix the source there. Never create objects yourself.

## C. Anything to ignore?

Ask:

> Does that look right? Is there anything Flyway should ignore, like another team's schema?
> 1. It looks right (default)
> 2. Ignore something (tell me what)
>
> Reply 1, or 2 and what to ignore.

For 2:
- **SQL Server:** add it to `Filter.scpf`, then run the command in A again.
- **Oracle, PostgreSQL and MySQL:** there's no `Filter.scpf`. They use Flyway Desktop's filter, which writes `filter.rgf` (`phases/desktop.md` opens Desktop). Then run the command in A again.

## D. SQL Server only: permissions and made-up names

Watch for two kinds of noise, here and in every later comparison:
- `GRANT` or `DENY` permissions they didn't expect. Permissions usually differ between Dev, Test and Prod, and a DBA or a separate script manages them.
- Differences where only a constraint or index name differs, like `DF__Orders__Creat__19B5BC39`. SQL Server makes these names up when a constraint is created without one, so they differ in every database. Naming constraints explicitly is the long-term fix.

If either shows up, ask:

> Flyway is picking up <permissions / made-up constraint names>, which usually differ between databases. Shall it ignore them?
> 1. Yes, ignore them (default)
> 2. No, keep them
>
> Reply 1 or 2.

For 1: under `[redgateCompare.sqlserver.options.ignores]` in `flyway.toml`, set `ignorePermissions` or `ignoreSystemNamedConstraintAndIndexNames` to `true`. Then run the command in A again. Users and role memberships are already ignored.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Schema model captured" to **done**.
- Record anything you filtered under "Things Flyway ignores (filters)".
- Set `Next:` from the platform and baseline method:

| Profile says | Next |
|---|---|
| SQL Server, Backup as Baseline | `Next: 07-baseline-sqlserver.md` |
| SQL Server, baseline script | `Next: 07-baseline-sqlserver-script.md` |
| Oracle | `Next: 07-baseline-oracle.md` |
| PostgreSQL | `Next: 07-baseline-postgresql.md` |
| MySQL | `Next: 07-baseline-mysql.md` |

Tell them in one line: their structure is captured, and next you'll set the baseline, the starting point Flyway builds on. Ask them to reply **next**.
