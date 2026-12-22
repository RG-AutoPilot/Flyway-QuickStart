# Phase 04: Create the sandbox PDBs (Oracle)

Goal: six sandbox PDBs exist, and Dev, Test and Prod hold the source schema's structure from one Data Pump dump: the baseline.

**From `project-profile.md` you need:** host and port, the sandbox name (`<NAME>`), the source schema (`<SCHEMA>`) and where it is (PDB service, dump file, or HR).

**Rules for this phase:**
- They run every command here, not you. You only fill in the script's values.
- Never put a password in a command or a file: the tools prompt for it.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

They need SQLcl or SQL*Plus, plus `expdp` and `impdp` on the machine they run them from (Oracle Instant Client Tools; see "Install Oracle Data Pump Tools" on https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-an-oracle-data-pump-export-dump-file-to-baseline-a-database, which Redgate labels **preview**).

## A. The dump folder

Ask:

> Which folder on the database server should Data Pump use? Oracle must be able to read and write it. On a local Oracle Database Free install, any folder the `oracle` user owns works. It must already exist.
>
> Reply with the folder's full path, as the database server sees it.

Data Pump only reads and writes there. Record it as the "Baseline backup or dump file" row's folder.

## B. Fill in and run the script

Fill in the three values at the top of `Scripts/CreateSandboxDatabases-Oracle.sql` with your file-editing tool: `name` (`<NAME>`, uppercase), `schema` (`<SCHEMA>`, uppercase) and `dump_folder` (the folder from A). Tell them you did.

For a project in `flyway-projects/<Name>/`: copy the script into `flyway-projects/<Name>/` and fill in the copy instead (start from `git show HEAD:Scripts/CreateSandboxDatabases-Oracle.sql` if the one in `Scripts/` holds another project's values). Change the run command in its header comment to the copy's path, and give them that path below.

Explain in a few lines: it creates the six empty PDBs, keeps them open after a restart, and in each one creates the schema user (with the rights Flyway and Data Pump need, including `IMP_FULL_DATABASE`, which Redgate's page asks for) and the `FLYWAY_DUMP` directory object. It asks for two passwords: one for each PDB's admin user, and one for the schema user, which they'll also enter in Flyway Desktop. It doesn't touch the source, and stops at the first error.

They connect as SYSDBA to the root container (`FREE` on Oracle Database Free) and run it from the top of this repo:

```
sql sys@//<host>:<port>/FREE as sysdba
@Scripts/CreateSandboxDatabases-Oracle.sql
```

(`sqlplus` works the same way.)

## C. The source's directory object (answers 1 and 4 only)

Skip this if they brought a dump file. In the source PDB, as `SYSTEM` or `ADMIN`, they run:

```sql
CREATE DIRECTORY FLYWAY_DUMP AS '<the same dump folder>';
```

## D. Export the structure (answers 1, 3 and 4)

`CONTENT=METADATA_ONLY` means no table rows. As `SYSTEM` or `ADMIN` of the source PDB:

```
expdp <login>@//<host>:<port>/<source service> SCHEMAS=<SCHEMA> DIRECTORY=FLYWAY_DUMP DUMPFILE=flyway_baseline.dmp CONTENT=METADATA_ONLY
```

- With a dump file of their own (answer 2), skip this and use its file name instead of `flyway_baseline.dmp` from here on.
- For a project in `flyway-projects/<Name>/`, use `<name>_baseline.dmp`, lowercase (for example `hr_baseline.dmp`), instead of `flyway_baseline.dmp`, here and in every later command.

## E. Import it into Dev, Test and Prod

So all three start identical. `CONTENT=METADATA_ONLY` leaves any rows behind, even from a full dump. As the schema user:

```
impdp <SCHEMA>@//<host>:<port>/<NAME>_DEV SCHEMAS=<SCHEMA> DIRECTORY=FLYWAY_DUMP DUMPFILE=flyway_baseline.dmp CONTENT=METADATA_ONLY
impdp <SCHEMA>@//<host>:<port>/<NAME>_TEST SCHEMAS=<SCHEMA> DIRECTORY=FLYWAY_DUMP DUMPFILE=flyway_baseline.dmp CONTENT=METADATA_ONLY
impdp <SCHEMA>@//<host>:<port>/<NAME>_PROD SCHEMAS=<SCHEMA> DIRECTORY=FLYWAY_DUMP DUMPFILE=flyway_baseline.dmp CONTENT=METADATA_ONLY
```

Tell them first: an `ORA-31684` "already exists" line for the user is expected, because the script made the user first. Shadow, Check and Build stay empty: Flyway restores the dump into them itself.

Ask them to reply **done**, or paste the error.

## F. If it fails

Give the one matching fix in one plain sentence, simplest cause first:

| Error contains | Cause and fix |
|---|---|
| `Fill in the values…` or `Connect to the root container…` | What it says; nothing was created. |
| `db_create_file_dest is not set` | The database doesn't name new files itself. This is a DBA decision on their own server, so don't change it for them: ask their DBA or SE, or use Oracle Database Free on their own machine. |
| `ORA-65012` (a PDB already exists) | A leftover from an earlier try. Pick another name, or they drop the leftover PDBs themselves (`ALTER PLUGGABLE DATABASE <pdb> CLOSE;` then `DROP PLUGGABLE DATABASE <pdb> INCLUDING DATAFILES;`). Check the names with them first. |
| `ORA-39087` or `ORA-29283` | Directory or file problem: the folder doesn't exist on the database server, or Oracle can't read or write it. |
| `ORA-00959` (tablespace doesn't exist) during `impdp` | Their schema uses a tablespace other than `USERS`. Add `REMAP_TABLESPACE=<their tablespace>:USERS` to each `impdp` command. |
| A limit error creating a PDB | Stop and point them to their Redgate SE. |
| Anything else | Open `playbook/troubleshoot.md`. |

Two failed fixes: open `playbook/troubleshoot.md`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`: set "Baseline backup or dump file" to `FLYWAY_DUMP:flyway_baseline.dmp` (or their file name) and the dump folder, and "Sandbox databases created" to **done**. Set `Next: 05-connect-oracle.md`.

Tell them in one line: the sandbox PDBs are ready, and next you'll connect Flyway to them. Ask them to reply **next**.
