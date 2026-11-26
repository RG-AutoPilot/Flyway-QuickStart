# Oracle notes for the setup

Read this alongside `SKILL.md` when the user is on Oracle. The flow is the same; the baseline is a Data Pump dump instead of a `.bak`. The library in `Documentation/FlywayAIDump/` covers SQL Server only. For Oracle, rely on these Redgate pages and say plainly when something isn't covered:
- POC checklist: https://documentation.red-gate.com/fd/poc-checklist-317493040.html
- Data Pump dump as baseline (**preview**): https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-an-oracle-data-pump-export-dump-file-to-baseline-a-database

## About your database (SKILL.md step 3)

**Sandbox server**, instead of SKILL.md's question: "Which Oracle database should the sandbox go on? Pick one where you, or a DBA, can sign in as SYSDBA and create pluggable databases. Oracle Database Free on your own machine is ideal, and free; a dev/test instance is fine too. Never production. What's its host name and port?" The default port is 1521. Don't ask about Windows sign-in: Oracle logins always go through Flyway Desktop.

On Oracle Database Free, the root container's service is `FREE` and the database that comes with it is the pluggable database (PDB) `FREEPDB1`; each new PDB gets a service of the same name (Oracle's Database Free installation guide). Free is limited to 2 CPU cores, 2 GB of RAM and 12 GB of user data. Oracle's pages don't state a limit on the number of PDBs, so if creating one fails with a limit error, stop and point them to their Redgate SE.

**Your database:** the same four options, with a Data Pump dump in place of a `.bak`.
- **1 (already on that server):** ask for the service name of the PDB it's in (for example `FREEPDB1`) and the exact schema name, in uppercase. Don't mention SSMS. The schema is only read.
- **2 (a dump file):** they copy it into the dump folder (below) and tell you its exact file name and the schema it holds.
- **3 (another server):** they, or a DBA, export it there with the `expdp` command below, then copy the dump file into the dump folder on the sandbox server.
- **4:** the HR sample, below.

**Names:** uppercase, `<NAME>_DEV`, `_TEST`, `_PROD`, `_SHADOW`, `_CHECK` and `_BUILD`: one PDB per environment, as Redgate recommends, each holding the same schema. Start with one schema.

## Sample database (option 4)

Use Oracle's own **HR** sample schema (Oracle Database 19c and later) from https://github.com/oracle-samples/db-sample-schemas. Don't offer AdventureWorks on Oracle: it's a SQL Server backup.
1. They download the latest release from https://github.com/oracle-samples/db-sample-schemas/releases/latest (the **Source code (zip)** file) and unzip it.
2. Install HR in a PDB that is **not** one of the sandbox PDBs, for example `FREEPDB1`. That PDB becomes the source. Warn them first: if an `HR` schema already exists there, the script drops it and installs a fresh one.
3. In SQLcl or SQL*Plus, from the `human_resources` folder, connected as a user who can create users (`SYSTEM` or `ADMIN`) to that PDB, they run `@hr_install.sql`. It asks for a password for the new `HR` user, which they type themselves and never share, and a tablespace (press Enter for the default).
4. Carry on with `HR` as the schema and that PDB as the source.

## Create the sandbox PDBs and bring in the structure (they run it; SKILL.md step 4)

They need SQLcl or SQL*Plus, plus `expdp` and `impdp` on the machine they run them from (Oracle Instant Client Tools; see "Install Oracle Data Pump Tools" on the Redgate page above). Never put a password in a command or a file: the tools prompt for it.

**The dump folder.** Ask for a folder on the database server that the Oracle software can read and write (on a local Oracle Database Free install, any folder the `oracle` user owns). Data Pump only reads and writes there.

1. **The script.** Fill in the three values at the top of `Scripts/CreateSandboxDatabases-Oracle.sql` and tell them you did. They connect as SYSDBA to the root container (`FREE` on Oracle Database Free) and run it from this folder:
   ```
   sql sys@//<host>:<port>/FREE as sysdba
   @Scripts/CreateSandboxDatabases-Oracle.sql
   ```
   (`sqlplus` works the same way.) Explain in a few lines: it creates the six empty PDBs, keeps them open after a restart, and in each one creates the schema user (with the rights Flyway and Data Pump need, including `IMP_FULL_DATABASE`, which Redgate's page asks for) and the `FLYWAY_DUMP` directory object. It asks for two passwords: one for each PDB's admin user, and one for the schema user, which they'll also enter in Flyway Desktop. It doesn't touch the source, and stops at the first error.
2. **The source's directory object**, unless they brought a dump file (option 2 or 3). In the source PDB, as `SYSTEM` or `ADMIN`:
   ```sql
   CREATE DIRECTORY FLYWAY_DUMP AS '<the same dump folder>';
   ```
3. **Export the structure** (`CONTENT=METADATA_ONLY` means no table rows). As `SYSTEM` or `ADMIN` of the source PDB:
   ```
   expdp <login>@//<host>:<port>/<source service> SCHEMAS=<SCHEMA> DIRECTORY=FLYWAY_DUMP DUMPFILE=flyway_baseline.dmp CONTENT=METADATA_ONLY
   ```
   With a dump file of their own, use its file name instead of `flyway_baseline.dmp` from here on.
4. **Import it into Dev, Test and Prod**, so all three start identical. `CONTENT=METADATA_ONLY` leaves any rows behind, even from a full dump. As the schema user:
   ```
   impdp <SCHEMA>@//<host>:<port>/<NAME>_DEV SCHEMAS=<SCHEMA> DIRECTORY=FLYWAY_DUMP DUMPFILE=flyway_baseline.dmp CONTENT=METADATA_ONLY
   ```
   Repeat for `<NAME>_TEST` and `<NAME>_PROD`. An `ORA-31684` "already exists" line for the user is expected: the script made the user first.

Ask them to say *done*, or paste the error. Simplest cause first:
- **`Fill in the values…` or `Connect to the root container…`:** what it says; nothing was created.
- **`db_create_file_dest is not set`:** the database doesn't name new files itself. This is a DBA decision on their own server, so don't change it for them: ask their DBA or SE, or use Oracle Database Free on their own machine.
- **`ORA-65012` (a PDB already exists):** a leftover from an earlier try. Pick another name, or they drop the leftover PDBs themselves (`ALTER PLUGGABLE DATABASE <pdb> CLOSE;` then `DROP PLUGGABLE DATABASE <pdb> INCLUDING DATAFILES;`). Check the names with them first.
- **`ORA-39087` or `ORA-29283` (directory or file problems):** the folder doesn't exist on the database server, or Oracle can't read or write it.
- **`ORA-00959` (tablespace doesn't exist) during `impdp`:** their schema uses a tablespace other than `USERS`. Add `REMAP_TABLESPACE=<their tablespace>:USERS` to each `impdp` command.

## flyway.toml for Oracle (SKILL.md step 5)

**A project in `flyway-projects/<Name>/`** (made with `flyway init`, see `SKILL.md` "Add a database project"): skip the block below, because `init` already wrote the Oracle settings. Go straight to the six environments, with these changes so it doesn't collide with another Oracle project: `<name>_baseline.dmp`, lowercase (for example `hr_baseline.dmp`), instead of `flyway_baseline.dmp`, in the `expdp` and `impdp` commands too; and `FLYWAY_<NAME>_SHADOW_CONNECT`, `FLYWAY_<NAME>_CHECK_CONNECT` and `FLYWAY_<NAME>_BUILD_CONNECT`, uppercase, instead of the three connect variables.

**The main project:** the shipped `flyway.toml` is for SQL Server. With the user's agreement, replace everything above the environments section with this. Keep the existing `id`, and drop the `[flyway.sqlserver…]` and `[redgateCompare.sqlserver…]` sections:
```toml
databaseType = "Oracle"
id = "<keep the existing id>"
name = "Flyway Setup Sandbox"

[flyway]
locations = [ "filesystem:migrations" ]
mixed = true
outOfOrder = false
schemaModelLocation = "schema-model"
validateMigrationNaming = true

  [flyway.check]
  buildEnvironment = "Check"

[flywayDesktop]
enableMigrations = true
developmentEnvironment = "development"
shadowEnvironment = "shadow"
deploymentPlatform = "PowerShell"

  [flywayDesktop.generate]
  undoScripts = true

[redgateCompare]
filterFile = "filter.rgf"
```

Then replace the commented environments template with all six. `schemas` goes on each environment: Flyway rejects it under `[flyway]` ("Unknown: 'flyway.schemas'").
```toml
[environments.development]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_DEV"
schemas = [ "<SCHEMA>" ]

[environments.shadow]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_SHADOW"
schemas = [ "<SCHEMA>" ]
provisioner = "backup"

  [environments.shadow.resolvers.backup]
  backupFilePath = "FLYWAY_DUMP:flyway_baseline.dmp"
  backupVersion = "001"
  oracle.connectionIdentifier = "${env.FLYWAY_SHADOW_CONNECT}"
  oracle.importContent = "METADATA_ONLY"

[environments.Check]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_CHECK"
schemas = [ "<SCHEMA>" ]
provisioner = "backup"

  [environments.Check.resolvers.backup]
  backupFilePath = "FLYWAY_DUMP:flyway_baseline.dmp"
  backupVersion = "001"
  oracle.connectionIdentifier = "${env.FLYWAY_CHECK_CONNECT}"
  oracle.importContent = "METADATA_ONLY"

[environments.Build]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_BUILD"
schemas = [ "<SCHEMA>" ]
provisioner = "backup"

  [environments.Build.resolvers.backup]
  backupFilePath = "FLYWAY_DUMP:flyway_baseline.dmp"
  backupVersion = "001"
  oracle.connectionIdentifier = "${env.FLYWAY_BUILD_CONNECT}"
  oracle.importContent = "METADATA_ONLY"

[environments.Test]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_TEST"
schemas = [ "<SCHEMA>" ]

[environments.Prod]
url = "jdbc:oracle:thin:@//<host>:<port>/<NAME>_PROD"
schemas = [ "<SCHEMA>" ]
```
- Logins go through Flyway Desktop (`SKILL.md` step 5). The schema user and its password are the same in every PDB, so they answer 1 to "the same login for all".
- The connection identifier carries a password (`<SCHEMA>/<password>@<host>:<port>/<NAME>_SHADOW`, or an Oracle Wallet alias). So the user sets `FLYWAY_SHADOW_CONNECT`, `FLYWAY_CHECK_CONNECT` and `FLYWAY_BUILD_CONNECT` as environment variables themselves, and it never goes in a file.
- Not from Redgate docs: using `${env.…}` here. `SKILL.md` step 7 (`flyway info -environment=shadow`) confirms it works.

## Differences in the later steps

- No `Filter.scpf` in the main project: to leave objects out, use Flyway Desktop's filter, which writes `filter.rgf`. In a `flyway-projects/<Name>/` project, use Desktop's filter too and keep the filter setting `flyway init` wrote.
- `Rules/` and `sqlfluff.cfg` are T-SQL rules. Leave `-code` out of the `check` commands unless their SE has set up Oracle rules.
- If they try the drift check from the POC workflow, the manual change is an `ALTER TABLE … ADD` run in SQL Developer or SQL*Plus.
- If Data Pump isn't available to them, use the baseline-script fallback at the end of `SKILL.md`, with `provisioner = "clean"` on shadow, Check and Build.
- **Pipeline:** remove `-code` from the check command. Add `TARGET_DATABASE_USERNAME` and `TARGET_DATABASE_PASSWORD` as secrets, and `FLYWAY_CHECK_CONNECT` too (`FLYWAY_<NAME>_CHECK_CONNECT` for a project in `flyway-projects/<Name>/`), passed to the check step as an environment variable, so Data Pump can restore Check.
