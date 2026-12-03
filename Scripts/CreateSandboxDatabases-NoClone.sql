/* =============================================================================
   Flyway sandbox: create the sandbox databases without a structure copy (SQL Server)

   Only for when CreateSandboxDatabases.sql stops at the structure copy with
   "A database snapshot cannot be created" (Msg 1823), which is common with
   SQL Server in a container. Your AI assistant fills in the values below. Then
   open this file in SSMS, connect to the sandbox server and run the whole script.

   Start from EITHER
     @SourceDatabase    your database, already on this server
     @SourceBackupFile  a backup (.bak) of your database, in a folder on this
                        server. A file name alone means the server's default
                        backup folder.

   What it does:
     1. From @SourceDatabase: backs it up to <Prefix>_FlywayTempCopy.bak in the
        server's default backup folder. It's a copy-only backup, so your own
        backups are unaffected. From @SourceBackupFile: uses that file as it is.
     2. Restores it as <Prefix>_Dev, <Prefix>_Test and <Prefix>_Prod, so all
        three start identical. These are FULL copies, data included, so use a
        sample database or one that holds nothing sensitive.
     3. Creates empty <Prefix>_Shadow, <Prefix>_Check and <Prefix>_Build for
        Flyway's own use.
   Flyway then writes the baseline as a SQL script from Dev, so this route
   needs no baseline backup.

   Your database and your backup file are only read. Databases that already
   exist are left alone, so it's safe to run again. The temporary backup file
   stays in the default backup folder: delete it whenever you like.
   Needs sysadmin on this server.
   ========================================================================== */
SET NOCOUNT ON;

DECLARE @SourceDatabase   sysname       = N'';          -- your database on this server, OR leave empty and use the next line
DECLARE @SourceBackupFile nvarchar(400) = N'';          -- the exact file name, e.g. N'Sales.bak' (in the default backup folder) or N'D:\Backups\Sales.bak', as this server sees it
DECLARE @Prefix           sysname       = N'<Prefix>';  -- 'Sales' gives Sales_Dev, Sales_Test ...

DECLARE @TempBackupFile nvarchar(400) = @Prefix + N'_FlywayTempCopy.bak',
        @DataPath       nvarchar(260) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS nvarchar(260)),
        @LogPath        nvarchar(260) = CAST(SERVERPROPERTY('InstanceDefaultLogPath') AS nvarchar(260)),
        @Started        datetime      = DATEADD(SECOND, -5, GETDATE()),
        @RestoreFrom    nvarchar(400),
        @Sql            nvarchar(max),
        @Move           nvarchar(max),
        @Similar        nvarchar(max) = N'',
        @Msg            nvarchar(2048),
        @Db             sysname,
        @FromCopy       bit,
        @i              int           = 1,
        @Try            int           = 0,
        @ReadOk         bit           = 0;
DECLARE @Targets TABLE (Ord int, Name sysname, FromCopy bit);

SELECT @SourceDatabase = ISNULL(@SourceDatabase, N''), @SourceBackupFile = ISNULL(@SourceBackupFile, N'');

IF @Prefix LIKE N'<%'
    THROW 50000, N'Fill in the values at the top of the script first.', 1;
IF (CASE WHEN @SourceDatabase = N'' THEN 0 ELSE 1 END) + (CASE WHEN @SourceBackupFile = N'' THEN 0 ELSE 1 END) <> 1
    THROW 50001, N'Set either @SourceDatabase or @SourceBackupFile (one of them, not both).', 1;
IF @SourceDatabase <> N'' AND DB_ID(@SourceDatabase) IS NULL
BEGIN
    -- Suggest close matches: sample databases carry a year, such as AdventureWorks2022
    SELECT @Similar = @Similar + CASE WHEN @Similar = N'' THEN N'' ELSE N', ' END + name
    FROM sys.databases
    WHERE database_id > 4 AND name LIKE N'%' + @SourceDatabase + N'%' AND name NOT LIKE @Prefix + N'[_]%';
    SET @Msg = LEFT(N'@SourceDatabase was not found on this server. Use the exact name shown in Object Explorer'
             + CASE WHEN @Similar <> N'' THEN N'. Similar names here: ' + @Similar ELSE N', or use @SourceBackupFile instead' END
             + N'.', 2000);
    THROW 50002, @Msg, 1;
END;
IF ISNULL(IS_SRVROLEMEMBER('sysadmin'), 0) = 0
    THROW 50003, N'This script needs sysadmin, to back up and restore databases. Use a server where you are an administrator (SQL Server Developer Edition on your own machine is ideal), or ask a DBA to run it.', 1;

PRINT N'Dev, Test and Prod will be full copies of your database, data included.';

/* 1. The copy to restore from ---------------------------------------------- */
IF @SourceDatabase <> N''
BEGIN
    PRINT N'Backing up ' + @SourceDatabase + N' to a temporary file (a big database takes a while)...';
    BACKUP DATABASE @SourceDatabase TO DISK = @TempBackupFile WITH COPY_ONLY, FORMAT, INIT;

    SELECT TOP (1) @RestoreFrom = mf.physical_device_name
    FROM msdb.dbo.backupset AS bs
    JOIN msdb.dbo.backupmediafamily AS mf ON mf.media_set_id = bs.media_set_id
    WHERE bs.database_name = @SourceDatabase AND bs.is_copy_only = 1 AND bs.backup_start_date >= @Started
    ORDER BY bs.backup_finish_date DESC;

    IF @RestoreFrom IS NULL
    BEGIN
        PRINT N'Stopped: the temporary backup failed. See the messages above.';
        PRINT N'"Cannot open backup device" means SQL Server cannot write to its default backup folder. Tell your assistant.';
        RETURN;
    END;
END
ELSE
    SET @RestoreFrom = @SourceBackupFile;

/* 2. Read the backup's file list --------------------------------------------- */
-- Newer SQL Server versions may return extra columns, so add spares and retry.
DROP TABLE IF EXISTS #FileList;
CREATE TABLE #FileList (
    LogicalName nvarchar(128) NULL, PhysicalName nvarchar(260) NULL, [Type] char(1) NULL, FileGroupName nvarchar(128) NULL,
    Size numeric(20,0) NULL, MaxSize numeric(20,0) NULL, FileId bigint NULL, CreateLSN numeric(25,0) NULL,
    DropLSN numeric(25,0) NULL, UniqueId uniqueidentifier NULL, ReadOnlyLSN numeric(25,0) NULL, ReadWriteLSN numeric(25,0) NULL,
    BackupSizeInBytes bigint NULL, SourceBlockSize int NULL, FileGroupId int NULL, LogGroupGUID uniqueidentifier NULL,
    DifferentialBaseLSN numeric(25,0) NULL, DifferentialBaseGUID uniqueidentifier NULL, IsReadOnly bit NULL, IsPresent bit NULL,
    TDEThumbprint varbinary(32) NULL, SnapshotUrl nvarchar(360) NULL);

WHILE @ReadOk = 0 AND @Try < 4
BEGIN
    BEGIN TRY
        INSERT #FileList EXEC sp_executesql N'RESTORE FILELISTONLY FROM DISK = @p;', N'@p nvarchar(400)', @p = @RestoreFrom;
        SET @ReadOk = 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 213
        BEGIN
            PRINT N'Stopped: SQL Server could not read the backup file (the error below shows the full path it tried).';
            PRINT N'- Operating system error 2: no file by that name there. Check the exact file name: sample backups carry a year, such as AdventureWorks2022.bak.';
            PRINT N'- Operating system error 5: SQL Server isn''t allowed to read that folder. Your Downloads folder is the usual culprit.';
            PRINT N'Either way: move the file into the server''s default backup folder and use the file name alone.';
            THROW;
        END;
        SET @Try += 1;
        SET @Sql = N'ALTER TABLE #FileList ADD Spare' + CAST(@Try AS nvarchar(10)) + N' nvarchar(4000) NULL;';
        EXEC (@Sql);
    END CATCH;
END;
IF @ReadOk = 0
BEGIN
    PRINT N'Stopped: could not read the backup''s file list. Tell your assistant.';
    RETURN;
END;

/* 3. Dev, Test and Prod from the copy; empty Shadow, Check and Build --------- */
INSERT @Targets (Ord, Name, FromCopy) VALUES
    (1, @Prefix + N'_Dev', 1), (2, @Prefix + N'_Test', 1), (3, @Prefix + N'_Prod', 1),
    (4, @Prefix + N'_Shadow', 0), (5, @Prefix + N'_Check', 0), (6, @Prefix + N'_Build', 0);

WHILE @i <= 6
BEGIN
    SELECT @Db = Name, @FromCopy = FromCopy FROM @Targets WHERE Ord = @i;

    IF DB_ID(@Db) IS NOT NULL
    BEGIN
        PRINT @Db + N' already exists, left as it is.';
    END
    ELSE IF @FromCopy = 1
    BEGIN
        -- Give each file a new name in the server's default folders
        SET @Move = N'';
        SELECT @Move = @Move + N', MOVE N''' + REPLACE(LogicalName, N'''', N'''''') + N''' TO N'''
             + REPLACE(CASE [Type] WHEN 'L' THEN @LogPath ELSE @DataPath END
                       + @Db + N'_' + CAST(FileId AS nvarchar(20))
                       + CASE [Type] WHEN 'D' THEN CASE WHEN FileId = 1 THEN N'.mdf' ELSE N'.ndf' END
                                     WHEN 'L' THEN N'.ldf' ELSE N'' END,
                       N'''', N'''''') + N''''
        FROM #FileList;

        PRINT N'Restoring ' + @Db + N'...';
        SET @Sql = N'RESTORE DATABASE ' + QUOTENAME(@Db) + N' FROM DISK = @p WITH RECOVERY' + @Move + N';';
        EXEC sp_executesql @Sql, N'@p nvarchar(400)', @p = @RestoreFrom;
        PRINT CASE WHEN ISNULL(CAST(DATABASEPROPERTYEX(@Db, 'Status') AS nvarchar(60)), N'') = N'ONLINE'
                   THEN N'Created ' + @Db + N' (a full copy, data included).'
                   ELSE N'Could not create ' + @Db + N'. See the messages above.' END;
    END
    ELSE
    BEGIN
        SET @Sql = N'CREATE DATABASE ' + QUOTENAME(@Db) + N';';
        EXEC (@Sql);
        PRINT N'Created empty ' + @Db + N'.';
    END;

    SET @i += 1;
END;

PRINT N'';
PRINT N'Done. Dev, Test and Prod are full copies (data included); Shadow, Check and Build are empty.';
IF @SourceDatabase <> N''
    PRINT N'The temporary backup is ' + @RestoreFrom + N'. Delete it whenever you like.';
PRINT N'Tell your assistant: Flyway writes the baseline script from Dev next.';
