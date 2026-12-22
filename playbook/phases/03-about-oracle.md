# Phase 03: About your database (Oracle)

Goal: you know the sandbox server, the source schema and the sandbox names, and they're in `project-profile.md`.

**From `project-profile.md` you need:** the platform (Oracle). Skip any question the profile, or the user, has already answered.

**Rules for this phase:**
- Sandbox only: a server where they, or a DBA, can create pluggable databases. Never production. If real production or customer data comes up, stop kindly.
- Never ask for, show or store a password. The Oracle tools prompt for them.
- You never run SQL against their databases. Give them the command and ask for the result.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

Background for you: the library in `Documentation/FlywayAIDump/` covers SQL Server only. For Oracle, rely on these Redgate pages and say plainly when something isn't covered:
- POC checklist: https://documentation.red-gate.com/fd/poc-checklist-317493040.html
- Data Pump dump as baseline (**preview**): https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-an-oracle-data-pump-export-dump-file-to-baseline-a-database

## A. Sandbox server

Ask:

> Which Oracle database should the sandbox go on? Pick one where you, or a DBA, can sign in as SYSDBA and create pluggable databases. Oracle Database Free on your own machine is ideal, and free; a dev/test instance is fine too. Never production. What's its host name and port? (The default port is 1521.)
>
> Reply with the host name and port.

Don't ask about Windows sign-in: Oracle logins always go through Flyway Desktop.

Facts for you, if they help: on Oracle Database Free, the root container's service is `FREE` and the database that comes with it is the pluggable database (PDB) `FREEPDB1`; each new PDB gets a service of the same name. Free is limited to 2 CPU cores, 2 GB of RAM and 12 GB of user data. Oracle's pages don't state a limit on the number of PDBs, so if creating one later fails with a limit error, stop and point them to their Redgate SE.

## B. Your database

Ask:

> Which existing schema should the sandbox start from? It's only the source: Flyway reads its structure once and never changes it. The setup copies that structure, never the data, into a new **Dev** database, where you make changes and Flyway picks them up. How shall we bring it in?
> 1. It's already on that server (default)
> 2. I have a Data Pump dump file of it
> 3. It's on another server
> 4. I'd rather use a sample (Oracle's HR schema)
>
> Reply 1, 2, 3 or 4.

- **1:** ask for the service name of the PDB it's in (for example `FREEPDB1`) and the exact schema name, in uppercase. Don't mention SSMS. Never guess or shorten a name. The schema is only read.
- **2:** they'll copy the dump into the dump folder in the next phase. Ask for its exact file name, copied rather than typed, and the schema it holds.
- **3:** they, or a DBA, export it there with `expdp` (the next phase gives the command), then copy the dump file into the dump folder on the sandbox server.
- **4:** go to C.

It must have real tables. Never create an empty Dev schema.

## C. The HR sample (answer 4 only)

Oracle's own HR sample schema (https://github.com/oracle-samples/db-sample-schemas): 7 tables, a view, sequences, procedures and triggers. It needs Oracle 19c or later; Oracle Database Free is fine.

1. Say you'll download Oracle's sample schemas into `backups/` (git-ignored) and unzip them, then run:
   ```powershell
   New-Item -ItemType Directory -Force backups | Out-Null; Invoke-WebRequest https://github.com/oracle-samples/db-sample-schemas/archive/refs/tags/v23.3.zip -OutFile backups\db-sample-schemas.zip -UseBasicParsing; Expand-Archive backups\db-sample-schemas.zip -DestinationPath backups -Force
   ```
   HR's scripts are in `backups\db-sample-schemas-23.3\human_resources`.
2. They install HR into an existing PDB that isn't one of the sandbox's (Oracle Database Free's is `FREEPDB1`), signed in as `SYSTEM` or another user that can create users. Warn them first that the overwrite question's default, YES, replaces any HR schema in that PDB. Then they run, in PowerShell, in that folder:
   ```
   sqlplus system@//<host>:<port>/<pdb> @hr_install.sql
   ```
   With SQLcl, they use `sql` instead of `sqlplus`. If neither is recognised, ask for the folder it's installed in, or they install SQLcl (https://www.oracle.com/database/sqldeveloper/technologies/sqlcl/).
   It asks for SYSTEM's password, then a new password for HR, a tablespace (Enter keeps the default) and whether to overwrite an existing HR schema. The passwords stay with them.
3. Success: it ends with a row-count check and "The installation of the sample schema is now finished". Then carry on as answer 1: the source schema is `HR` in that PDB.

## D. Size

Ask:

> Is it large or complex? For example thousands of objects, or references to other schemas or databases.
> 1. Yes
> 2. No (default)
> 3. Not sure
>
> Reply 1, 2 or 3.

Use the answer to set expectations: large means copying and restoring take longer; complex means that after the capture you'll look for objects that depend on other schemas or databases and ask whether to leave them out. If they mention a simpler schema too, say it makes an easier first run (Redgate's POC advice), but don't push.

## E. Names

Propose, in uppercase: `<NAME>_DEV`, `<NAME>_TEST`, `<NAME>_PROD`, `<NAME>_SHADOW`, `<NAME>_CHECK` and `<NAME>_BUILD`. Each is its own PDB, as Redgate recommends, holding the same schema. Start with one schema. One line each: Dev is where they make changes, and Flyway reads them to write migrations; Test and Prod are pretend deployment targets; Shadow, Check and Build are scratch databases Flyway restores from the baseline. Ask:

> Are those names OK?
> 1. Yes (default)
> 2. No, use this name instead: …
>
> Reply 1, or type the name.

For a project in `flyway-projects/<Name>/`, the name must differ from every other project's: read the other projects' `flyway.toml` URLs.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`, fill in the Choices rows: Server kind (host and port), Sign-in (database login, through Flyway Desktop), Source (PDB service and schema, dump file, or HR sample), Large or complex?, Baseline method (Data Pump), Database names. Set "About your database" to **done** and `Next: 04-create-oracle.md`.

Tell them in one line: next you'll create the six sandbox PDBs and copy the structure in. Ask them to reply **next**.
