IF DB_ID(N'fitnessapp') IS NULL
BEGIN
    CREATE DATABASE fitnessapp;
END;
GO

USE fitnessapp;
GO

IF OBJECT_ID(N'dbo.users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.users (
        id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        name NVARCHAR(100) NOT NULL,
        email NVARCHAR(100) NOT NULL,
        hashed_password NVARCHAR(255) NOT NULL,
        created_at DATETIME2 NOT NULL CONSTRAINT DF_users_created_at DEFAULT (SYSUTCDATETIME())
    );

    CREATE UNIQUE INDEX UX_users_email ON dbo.users (email);
END;
GO

IF OBJECT_ID(N'dbo.activities', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.activities (
        id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        user_id INT NOT NULL,
        date DATE NOT NULL CONSTRAINT DF_activities_date DEFAULT (CAST(GETDATE() AS DATE)),
        activity_type NVARCHAR(100) NOT NULL,
        duration_minutes INT NOT NULL,
        calories_burned FLOAT NOT NULL,
        steps INT NULL,
        CONSTRAINT FK_activities_users_user_id FOREIGN KEY (user_id) REFERENCES dbo.users (id)
            ON DELETE CASCADE
    );

    CREATE INDEX IX_activities_user_id ON dbo.activities (user_id);
    CREATE INDEX IX_activities_user_id_date ON dbo.activities (user_id, date);
END;
GO
