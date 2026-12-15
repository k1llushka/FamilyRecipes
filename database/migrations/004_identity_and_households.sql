-- Этап 5: идентификация пользователей, домохозяйства и сессии.
-- Идемпотентно: существующие таблицы и данные не удаляются.
IF OBJECT_ID(N'dbo.AppUsers', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.AppUsers(
    Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_AppUsers PRIMARY KEY,
    Email nvarchar(160) NOT NULL CONSTRAINT UQ_AppUsers_Email UNIQUE,
    PasswordHash nvarchar(512) NOT NULL,
    DisplayName nvarchar(120) NOT NULL,
    CreatedAt datetime2 NOT NULL CONSTRAINT DF_AppUsers_CreatedAt DEFAULT SYSUTCDATETIME(),
    IsActive bit NOT NULL CONSTRAINT DF_AppUsers_IsActive DEFAULT 1
  );
END;
IF OBJECT_ID(N'dbo.Households', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.Households(
    Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Households PRIMARY KEY,
    Name nvarchar(160) NOT NULL,
    OwnerUserId int NOT NULL,
    CreatedAt datetime2 NOT NULL CONSTRAINT DF_Households_CreatedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Households_Owner FOREIGN KEY(OwnerUserId) REFERENCES dbo.AppUsers(Id)
  );
END;
IF OBJECT_ID(N'dbo.HouseholdMemberships', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.HouseholdMemberships(
    HouseholdId int NOT NULL,
    UserId int NOT NULL,
    Role nvarchar(24) NOT NULL CONSTRAINT DF_HouseholdMemberships_Role DEFAULT N'Member',
    JoinedAt datetime2 NOT NULL CONSTRAINT DF_HouseholdMemberships_JoinedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_HouseholdMemberships PRIMARY KEY(HouseholdId,UserId),
    CONSTRAINT FK_HouseholdMemberships_Household FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id) ON DELETE CASCADE,
    CONSTRAINT FK_HouseholdMemberships_User FOREIGN KEY(UserId) REFERENCES dbo.AppUsers(Id) ON DELETE CASCADE
  );
END;
IF OBJECT_ID(N'dbo.RefreshSessions', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.RefreshSessions(
    Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_RefreshSessions PRIMARY KEY,
    UserId int NOT NULL,
    TokenHash nvarchar(128) NOT NULL CONSTRAINT UQ_RefreshSessions_TokenHash UNIQUE,
    ExpiresAt datetime2 NOT NULL,
    CreatedAt datetime2 NOT NULL CONSTRAINT DF_RefreshSessions_CreatedAt DEFAULT SYSUTCDATETIME(),
    RevokedAt datetime2 NULL,
    CONSTRAINT FK_RefreshSessions_User FOREIGN KEY(UserId) REFERENCES dbo.AppUsers(Id) ON DELETE CASCADE
  );
END;
IF OBJECT_ID(N'dbo.HouseholdInvites', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.HouseholdInvites(
    Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_HouseholdInvites PRIMARY KEY,
    HouseholdId int NOT NULL,
    Email nvarchar(160) NOT NULL,
    TokenHash nvarchar(128) NOT NULL CONSTRAINT UQ_HouseholdInvites_TokenHash UNIQUE,
    Status nvarchar(24) NOT NULL CONSTRAINT DF_HouseholdInvites_Status DEFAULT N'Pending',
    ExpiresAt datetime2 NOT NULL,
    CreatedByUserId int NOT NULL,
    CreatedAt datetime2 NOT NULL CONSTRAINT DF_HouseholdInvites_CreatedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_HouseholdInvites_Household FOREIGN KEY(HouseholdId) REFERENCES dbo.Households(Id) ON DELETE CASCADE,
    CONSTRAINT FK_HouseholdInvites_Creator FOREIGN KEY(CreatedByUserId) REFERENCES dbo.AppUsers(Id)
  );
END;
