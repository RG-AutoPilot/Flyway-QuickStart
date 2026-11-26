/* =============================================================================
   Flyway sandbox: create the sandbox pluggable databases (Oracle)

   Your AI assistant fills in the three values below. Then run this in SQLcl or
   SQL*Plus, connected as SYSDBA to the ROOT container of the sandbox database
   (on Oracle Database Free that's the FREE service), from the top of the repo:
     sql sys@//<host>:1521/FREE as sysdba        (or: sqlplus sys@//<host>:1521/FREE as sysdba)
     @Scripts/CreateSandboxDatabases-Oracle.sql
   It asks for two passwords and doesn't show them as you type. Never put a
   password in this file.

   What it does, for each of <NAME>_DEV, _TEST, _PROD, _SHADOW, _CHECK, _BUILD:
     1. Creates an empty pluggable database (PDB), opens it, and keeps it open
        after a restart.
     2. Creates your schema user in it, with what Flyway and Data Pump need.
     3. Creates the FLYWAY_DUMP directory object for the dump folder.
   It doesn't touch your source database. It stops at the first error, so an
   existing PDB with the same name is never changed.

   Then you import the structure into _DEV, _TEST and _PROD with impdp (your AI
   assistant gives you the commands). _SHADOW, _CHECK and _BUILD stay empty:
   Flyway restores the dump into them itself.
   ========================================================================== */

-- Sandbox name, uppercase (for example SALES):
DEFINE name = '<NAME>'
-- The schema to copy, uppercase (for example HR):
DEFINE schema = '<SCHEMA>'
-- The dump folder ON THE DATABASE SERVER (it must already exist there):
DEFINE dump_folder = '<folder on the database server>'

WHENEVER SQLERROR EXIT FAILURE
SET VERIFY OFF
SET FEEDBACK OFF

BEGIN
  IF '&name' LIKE '<%' OR '&schema' LIKE '<%' OR '&dump_folder' LIKE '<%' THEN
    raise_application_error(-20000, 'Fill in the values at the top of the script first.');
  END IF;
  IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'CDB$ROOT' THEN
    raise_application_error(-20001, 'Connect to the root container (on Oracle Database Free: the FREE service) as SYSDBA, not to a PDB.');
  END IF;
END;
/

DECLARE
  v_dest VARCHAR2(512);
BEGIN
  SELECT value INTO v_dest FROM v$parameter WHERE name = 'db_create_file_dest';
  IF v_dest IS NULL THEN
    raise_application_error(-20002, 'db_create_file_dest is not set, so Oracle cannot name the new PDB files. Nothing was created. Tell your AI assistant.');
  END IF;
END;
/

ACCEPT admin_pw  CHAR PROMPT 'Password for the PDB admin users (not shown): ' HIDE
ACCEPT schema_pw CHAR PROMPT 'Password for the &schema user in each sandbox PDB (not shown): ' HIDE

-- ---------------------------------------------------------------------------
PROMPT Creating &name._DEV...
CREATE PLUGGABLE DATABASE &name._DEV ADMIN USER &name._ADMIN IDENTIFIED BY "&admin_pw"
  DEFAULT TABLESPACE USERS DATAFILE SIZE 100M AUTOEXTEND ON;
ALTER PLUGGABLE DATABASE &name._DEV OPEN;
ALTER PLUGGABLE DATABASE &name._DEV SAVE STATE;
ALTER SESSION SET CONTAINER = &name._DEV;
CREATE USER &schema IDENTIFIED BY "&schema_pw" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE,
      CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM, CREATE MATERIALIZED VIEW TO &schema;
GRANT IMP_FULL_DATABASE TO &schema;
CREATE DIRECTORY FLYWAY_DUMP AS '&dump_folder';
GRANT READ, WRITE ON DIRECTORY FLYWAY_DUMP TO &schema;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ---------------------------------------------------------------------------
PROMPT Creating &name._TEST...
CREATE PLUGGABLE DATABASE &name._TEST ADMIN USER &name._ADMIN IDENTIFIED BY "&admin_pw"
  DEFAULT TABLESPACE USERS DATAFILE SIZE 100M AUTOEXTEND ON;
ALTER PLUGGABLE DATABASE &name._TEST OPEN;
ALTER PLUGGABLE DATABASE &name._TEST SAVE STATE;
ALTER SESSION SET CONTAINER = &name._TEST;
CREATE USER &schema IDENTIFIED BY "&schema_pw" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE,
      CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM, CREATE MATERIALIZED VIEW TO &schema;
GRANT IMP_FULL_DATABASE TO &schema;
CREATE DIRECTORY FLYWAY_DUMP AS '&dump_folder';
GRANT READ, WRITE ON DIRECTORY FLYWAY_DUMP TO &schema;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ---------------------------------------------------------------------------
PROMPT Creating &name._PROD...
CREATE PLUGGABLE DATABASE &name._PROD ADMIN USER &name._ADMIN IDENTIFIED BY "&admin_pw"
  DEFAULT TABLESPACE USERS DATAFILE SIZE 100M AUTOEXTEND ON;
ALTER PLUGGABLE DATABASE &name._PROD OPEN;
ALTER PLUGGABLE DATABASE &name._PROD SAVE STATE;
ALTER SESSION SET CONTAINER = &name._PROD;
CREATE USER &schema IDENTIFIED BY "&schema_pw" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE,
      CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM, CREATE MATERIALIZED VIEW TO &schema;
GRANT IMP_FULL_DATABASE TO &schema;
CREATE DIRECTORY FLYWAY_DUMP AS '&dump_folder';
GRANT READ, WRITE ON DIRECTORY FLYWAY_DUMP TO &schema;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ---------------------------------------------------------------------------
PROMPT Creating &name._SHADOW...
CREATE PLUGGABLE DATABASE &name._SHADOW ADMIN USER &name._ADMIN IDENTIFIED BY "&admin_pw"
  DEFAULT TABLESPACE USERS DATAFILE SIZE 100M AUTOEXTEND ON;
ALTER PLUGGABLE DATABASE &name._SHADOW OPEN;
ALTER PLUGGABLE DATABASE &name._SHADOW SAVE STATE;
ALTER SESSION SET CONTAINER = &name._SHADOW;
CREATE USER &schema IDENTIFIED BY "&schema_pw" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE,
      CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM, CREATE MATERIALIZED VIEW TO &schema;
GRANT IMP_FULL_DATABASE TO &schema;
CREATE DIRECTORY FLYWAY_DUMP AS '&dump_folder';
GRANT READ, WRITE ON DIRECTORY FLYWAY_DUMP TO &schema;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ---------------------------------------------------------------------------
PROMPT Creating &name._CHECK...
CREATE PLUGGABLE DATABASE &name._CHECK ADMIN USER &name._ADMIN IDENTIFIED BY "&admin_pw"
  DEFAULT TABLESPACE USERS DATAFILE SIZE 100M AUTOEXTEND ON;
ALTER PLUGGABLE DATABASE &name._CHECK OPEN;
ALTER PLUGGABLE DATABASE &name._CHECK SAVE STATE;
ALTER SESSION SET CONTAINER = &name._CHECK;
CREATE USER &schema IDENTIFIED BY "&schema_pw" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE,
      CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM, CREATE MATERIALIZED VIEW TO &schema;
GRANT IMP_FULL_DATABASE TO &schema;
CREATE DIRECTORY FLYWAY_DUMP AS '&dump_folder';
GRANT READ, WRITE ON DIRECTORY FLYWAY_DUMP TO &schema;
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- ---------------------------------------------------------------------------
PROMPT Creating &name._BUILD...
CREATE PLUGGABLE DATABASE &name._BUILD ADMIN USER &name._ADMIN IDENTIFIED BY "&admin_pw"
  DEFAULT TABLESPACE USERS DATAFILE SIZE 100M AUTOEXTEND ON;
ALTER PLUGGABLE DATABASE &name._BUILD OPEN;
ALTER PLUGGABLE DATABASE &name._BUILD SAVE STATE;
ALTER SESSION SET CONTAINER = &name._BUILD;
CREATE USER &schema IDENTIFIED BY "&schema_pw" DEFAULT TABLESPACE USERS QUOTA UNLIMITED ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE,
      CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM, CREATE MATERIALIZED VIEW TO &schema;
GRANT IMP_FULL_DATABASE TO &schema;
CREATE DIRECTORY FLYWAY_DUMP AS '&dump_folder';
GRANT READ, WRITE ON DIRECTORY FLYWAY_DUMP TO &schema;
ALTER SESSION SET CONTAINER = CDB$ROOT;

UNDEFINE admin_pw
UNDEFINE schema_pw
PROMPT Done. Tell your AI assistant.
