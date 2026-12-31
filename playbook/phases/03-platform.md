# Phase 03: Your database platform

Goal: you know which platform their database is on, and which set of phase files to follow.

**From `project-profile.md` you need:** the database platform, if they've already said.

**Rules for this phase:**
- Accept bundled answers, and skip the question if it's already answered.
- Never invent what Flyway supports: use the lists below and Redgate's supported databases page.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Ask

> Which platform is your database on?
> 1. SQL Server (default), including Azure SQL, Amazon RDS and Google Cloud
> 2. Oracle, including Autonomous Database, RAC/Exadata and Amazon RDS
> 3. PostgreSQL or compatible: Aurora, Azure, Google Cloud, Amazon RDS, EnterpriseDB, YugabyteDB, TimescaleDB, CockroachDB, Aurora DSQL
> 4. MySQL or compatible: MariaDB, Aurora, Azure, Google Cloud, Amazon RDS, Percona, SkySQL, SingleStore, TiDB, OceanBase
> 5. Data warehouse or analytics: Snowflake, Databricks, Redshift, BigQuery, Azure Synapse, Microsoft Fabric, ClickHouse
> 6. Another relational database: Db2 (LUW or z/OS), SAP HANA, Sybase ASE, Informix, Firebird, Google Cloud Spanner, SQLite, H2, HSQLDB, Derby, Ignite
> 7. NoSQL: MongoDB or Atlas, Amazon DocumentDB, Cassandra, Couchbase
>
> Reply with a number.

## B. What each answer means

- **1:** SQL Server. Go to Finish.
- **2, 3 or 4:** say in one line that their platform is fully guided here, so they don't need SQL Server.
  - **3, EnterpriseDB Extended Server:** say first that Flyway's support there is preview.
  - **CockroachDB, Aurora DSQL, SingleStore, TiDB and OceanBase** are Foundational only: treat them as 5 to 7.
- **5 to 7:** go to C.

## C. Platforms this sandbox doesn't guide

If it isn't clear which product, ask. Then say kindly that this sandbox's guided setup covers SQL Server, Oracle, PostgreSQL and MySQL, and tell them what Flyway offers on theirs, per Redgate's supported databases page (check their version there): https://documentation.red-gate.com/flyway/getting-started-with-flyway/system-requirements/supported-databases-and-versions
- **Advanced** (Flyway compares databases and writes the migrations, plus checks and drift): Snowflake and Databricks. Preview: Couchbase. In development: Fabric SQL Database.
- **Foundational only** (Flyway deploys migrations that people write; it doesn't write them or catch drift): everything else on the list.

Then ask:

> Two ways on from here:
> 1. Learn the workflows here first, on a free SQL Server Developer Edition with a sample database; the ideas carry over (default)
> 2. Ask your Redgate SE to set up a proof of concept on your platform
>
> Reply 1 or 2.

- **1:** record the platform as `SQL Server, for learning (real platform: <theirs>)`. In phase 03-about-sqlserver they use a sample database (option 4 there).
- **2:** note it in the profile, and wish them well. Set `Next: 11-wrap-up.md`.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Database platform" in the choices.
- Set "About your database" to **in progress**.
- Set the `Next:` line by platform:

| Platform | Next |
|---|---|
| SQL Server (including "for learning") | `Next: 03-about-sqlserver.md` |
| Oracle | `Next: 03-about-oracle.md` |
| PostgreSQL | `Next: 03-about-postgresql.md` |
| MySQL | `Next: 03-about-mysql.md` |

Open that file straight away; no need for them to reply first.
