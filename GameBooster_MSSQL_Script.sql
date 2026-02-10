-- =============================================
-- GameBooster MSSQL Server Veritabanı Oluşturma Scripti
-- =============================================

-- Veritabanını oluştur
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'GameBoosterDB')
BEGIN
    CREATE DATABASE GameBoosterDB;
END
GO

USE GameBoosterDB;
GO

-- =============================================
-- 1. ASP.NET CORE IDENTITY TABLOLARI
-- =============================================

-- Roller Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetRoles]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetRoles] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [Name] NVARCHAR(256) NULL,
        [NormalizedName] NVARCHAR(256) NULL,
        [ConcurrencyStamp] NVARCHAR(MAX) NULL,
        CONSTRAINT [PK_AspNetRoles] PRIMARY KEY CLUSTERED ([Id] ASC)
    );
    
    CREATE NONCLUSTERED INDEX [IX_AspNetRoles_NormalizedName] ON [dbo].[AspNetRoles]([NormalizedName] ASC);
END
GO

-- Kullanıcılar Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetUsers]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetUsers] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [FirstName] NVARCHAR(MAX) NOT NULL DEFAULT '',
        [LastName] NVARCHAR(MAX) NOT NULL DEFAULT '',
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETDATE(),
        [UserName] NVARCHAR(256) NULL,
        [NormalizedUserName] NVARCHAR(256) NULL,
        [Email] NVARCHAR(256) NULL,
        [NormalizedEmail] NVARCHAR(256) NULL,
        [EmailConfirmed] BIT NOT NULL DEFAULT 0,
        [PasswordHash] NVARCHAR(MAX) NULL,
        [SecurityStamp] NVARCHAR(MAX) NULL,
        [ConcurrencyStamp] NVARCHAR(MAX) NULL,
        [PhoneNumber] NVARCHAR(MAX) NULL,
        [PhoneNumberConfirmed] BIT NOT NULL DEFAULT 0,
        [TwoFactorEnabled] BIT NOT NULL DEFAULT 0,
        [LockoutEnd] DATETIMEOFFSET NULL,
        [LockoutEnabled] BIT NOT NULL DEFAULT 0,
        [AccessFailedCount] INT NOT NULL DEFAULT 0,
        CONSTRAINT [PK_AspNetUsers] PRIMARY KEY CLUSTERED ([Id] ASC)
    );
    
    CREATE NONCLUSTERED INDEX [IX_AspNetUsers_Email] ON [dbo].[AspNetUsers]([NormalizedEmail] ASC);
    CREATE NONCLUSTERED INDEX [IX_AspNetUsers_UserName] ON [dbo].[AspNetUsers]([NormalizedUserName] ASC);
END
GO

-- Kullanıcı Rolleri Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetUserRoles]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetUserRoles] (
        [UserId] INT NOT NULL,
        [RoleId] INT NOT NULL,
        CONSTRAINT [PK_AspNetUserRoles] PRIMARY KEY CLUSTERED ([UserId] ASC, [RoleId] ASC),
        CONSTRAINT [FK_AspNetUserRoles_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[AspNetRoles]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_AspNetUserRoles_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[AspNetUsers]([Id]) ON DELETE CASCADE
    );
    
    CREATE NONCLUSTERED INDEX [IX_AspNetUserRoles_RoleId] ON [dbo].[AspNetUserRoles]([RoleId] ASC);
END
GO

-- Kullanıcı Claims Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetUserClaims]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetUserClaims] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [UserId] INT NOT NULL,
        [ClaimType] NVARCHAR(MAX) NULL,
        [ClaimValue] NVARCHAR(MAX) NULL,
        CONSTRAINT [PK_AspNetUserClaims] PRIMARY KEY CLUSTERED ([Id] ASC),
        CONSTRAINT [FK_AspNetUserClaims_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[AspNetUsers]([Id]) ON DELETE CASCADE
    );
    
    CREATE NONCLUSTERED INDEX [IX_AspNetUserClaims_UserId] ON [dbo].[AspNetUserClaims]([UserId] ASC);
END
GO

-- Rol Claims Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetRoleClaims]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetRoleClaims] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [RoleId] INT NOT NULL,
        [ClaimType] NVARCHAR(MAX) NULL,
        [ClaimValue] NVARCHAR(MAX) NULL,
        CONSTRAINT [PK_AspNetRoleClaims] PRIMARY KEY CLUSTERED ([Id] ASC),
        CONSTRAINT [FK_AspNetRoleClaims_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[AspNetRoles]([Id]) ON DELETE CASCADE
    );
    
    CREATE NONCLUSTERED INDEX [IX_AspNetRoleClaims_RoleId] ON [dbo].[AspNetRoleClaims]([RoleId] ASC);
END
GO

-- Kullanıcı Girişleri Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetUserLogins]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetUserLogins] (
        [LoginProvider] NVARCHAR(450) NOT NULL,
        [ProviderKey] NVARCHAR(450) NOT NULL,
        [ProviderDisplayName] NVARCHAR(MAX) NULL,
        [UserId] INT NOT NULL,
        CONSTRAINT [PK_AspNetUserLogins] PRIMARY KEY CLUSTERED ([LoginProvider] ASC, [ProviderKey] ASC),
        CONSTRAINT [FK_AspNetUserLogins_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[AspNetUsers]([Id]) ON DELETE CASCADE
    );
    
    CREATE NONCLUSTERED INDEX [IX_AspNetUserLogins_UserId] ON [dbo].[AspNetUserLogins]([UserId] ASC);
END
GO

-- Kullanıcı Tokenları Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AspNetUserTokens]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AspNetUserTokens] (
        [UserId] INT NOT NULL,
        [LoginProvider] NVARCHAR(450) NOT NULL,
        [Name] NVARCHAR(450) NOT NULL,
        [Value] NVARCHAR(MAX) NULL,
        CONSTRAINT [PK_AspNetUserTokens] PRIMARY KEY CLUSTERED ([UserId] ASC, [LoginProvider] ASC, [Name] ASC),
        CONSTRAINT [FK_AspNetUserTokens_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[AspNetUsers]([Id]) ON DELETE CASCADE
    );
END
GO

-- =============================================
-- 2. UYGULAMA TABLOLARI
-- =============================================

-- GPU (Ekran Kartı) Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[GPUs]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[GPUs] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [ModelName] NVARCHAR(255) NOT NULL,
        [Vram] INT NOT NULL, -- GB cinsinden
        [BusWidth] INT NOT NULL, -- Bit cinsinden
        [MaxFrequency] INT NOT NULL, -- MHz cinsinden
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_GPUs] PRIMARY KEY CLUSTERED ([Id] ASC)
    );
    
    CREATE UNIQUE NONCLUSTERED INDEX [IX_GPUs_ModelName] ON [dbo].[GPUs]([ModelName] ASC);
END
GO

-- CPU (İşlemci) Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CPUs]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[CPUs] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [ModelName] NVARCHAR(255) NOT NULL,
        [CoreCount] INT NOT NULL, -- Çekirdek Sayısı
        [Frequency] FLOAT NOT NULL, -- GHz cinsinden
        [L3Cache] INT NOT NULL, -- MB cinsinden
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_CPUs] PRIMARY KEY CLUSTERED ([Id] ASC)
    );
    
    CREATE UNIQUE NONCLUSTERED INDEX [IX_CPUs_ModelName] ON [dbo].[CPUs]([ModelName] ASC);
END
GO

-- Oyunlar Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Games]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[Games] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [Name] NVARCHAR(255) NOT NULL,
        [ImageUrl] NVARCHAR(500) NULL,
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_Games] PRIMARY KEY CLUSTERED ([Id] ASC)
    );
END
GO

-- Kullanıcı Sistemleri Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[UserSystems]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[UserSystems] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [SystemName] NVARCHAR(255) NOT NULL DEFAULT 'My Gaming Rig',
        [RamAmount] INT NOT NULL, -- GB cinsinden
        [AppUserId] INT NOT NULL,
        [GPUId] INT NOT NULL,
        [CPUId] INT NOT NULL,
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_UserSystems] PRIMARY KEY CLUSTERED ([Id] ASC),
        CONSTRAINT [FK_UserSystems_AspNetUsers_AppUserId] FOREIGN KEY ([AppUserId]) REFERENCES [dbo].[AspNetUsers]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_UserSystems_GPUs_GPUId] FOREIGN KEY ([GPUId]) REFERENCES [dbo].[GPUs]([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_UserSystems_CPUs_CPUId] FOREIGN KEY ([CPUId]) REFERENCES [dbo].[CPUs]([Id]) ON DELETE NO ACTION,
        CONSTRAINT [CK_RamAmount_Positive] CHECK ([RamAmount] > 0)
    );
    
    CREATE NONCLUSTERED INDEX [IX_UserSystems_AppUserId] ON [dbo].[UserSystems]([AppUserId] ASC);
    CREATE NONCLUSTERED INDEX [IX_UserSystems_GPUId] ON [dbo].[UserSystems]([GPUId] ASC);
    CREATE NONCLUSTERED INDEX [IX_UserSystems_CPUId] ON [dbo].[UserSystems]([CPUId] ASC);
END
GO

-- FPS Tahmin Logları Tablosu
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PredictionLogs]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[PredictionLogs] (
        [Id] INT IDENTITY(1,1) NOT NULL,
        [AppUserId] INT NULL, -- Giriş yapmadıysa null olabilir
        [GameName] NVARCHAR(255) NOT NULL,
        [GpuModel] NVARCHAR(255) NOT NULL,
        [CpuModel] NVARCHAR(255) NOT NULL,
        [RamAmount] INT NOT NULL,
        [PredictedFps] FLOAT NOT NULL, -- ML Modelinden gelen cevap
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT [PK_PredictionLogs] PRIMARY KEY CLUSTERED ([Id] ASC),
        CONSTRAINT [FK_PredictionLogs_AspNetUsers_AppUserId] FOREIGN KEY ([AppUserId]) REFERENCES [dbo].[AspNetUsers]([Id]) ON DELETE SET NULL
    );
    
    CREATE NONCLUSTERED INDEX [IX_PredictionLogs_AppUserId] ON [dbo].[PredictionLogs]([AppUserId] ASC);
END
GO

-- =============================================
-- 3. VIEW'LER (Görünümler)
-- =============================================

-- View 1: Sistem Detayları
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_SystemDetails')
    DROP VIEW [dbo].[vw_SystemDetails];
GO

CREATE VIEW [dbo].[vw_SystemDetails]
AS
SELECT 
    us.Id, 
    us.SystemName, 
    u.UserName, 
    g.ModelName AS GpuName, 
    c.ModelName AS CpuName, 
    us.RamAmount,
    us.CreatedDate
FROM UserSystems us
INNER JOIN AspNetUsers u ON us.AppUserId = u.Id
INNER JOIN GPUs g ON us.GPUId = g.Id
INNER JOIN CPUs c ON us.CPUId = c.Id;
GO

-- View 2: GPU Performans Sıralaması
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_GpuPerformance')
    DROP VIEW [dbo].[vw_GpuPerformance];
GO

CREATE VIEW [dbo].[vw_GpuPerformance]
AS
SELECT ModelName, Vram, MaxFrequency 
FROM GPUs 
WHERE Vram >= 8
ORDER BY Vram DESC, MaxFrequency DESC;
GO

-- View 3: Kullanıcı İstatistikleri
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_UserStats')
    DROP VIEW [dbo].[vw_UserStats];
GO

CREATE VIEW [dbo].[vw_UserStats]
AS
SELECT 
    u.Id,
    u.UserName, 
    u.Email,
    COUNT(us.Id) as SystemCount
FROM AspNetUsers u
LEFT JOIN UserSystems us ON u.Id = us.AppUserId
GROUP BY u.Id, u.UserName, u.Email;
GO

-- View 4: Yüksek RAM'li Sistemler
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_HighEndSystems')
    DROP VIEW [dbo].[vw_HighEndSystems];
GO

CREATE VIEW [dbo].[vw_HighEndSystems]
AS
SELECT 
    us.*,
    u.UserName,
    g.ModelName AS GpuName,
    c.ModelName AS CpuName
FROM UserSystems us
INNER JOIN AspNetUsers u ON us.AppUserId = u.Id
INNER JOIN GPUs g ON us.GPUId = g.Id
INNER JOIN CPUs c ON us.CPUId = c.Id
WHERE us.RamAmount >= 32;
GO

-- View 5: İşlemci Önbellek Raporu
IF EXISTS (SELECT * FROM sys.views WHERE name = 'vw_CpuCacheReport')
    DROP VIEW [dbo].[vw_CpuCacheReport];
GO

CREATE VIEW [dbo].[vw_CpuCacheReport]
AS
SELECT 
    ModelName, 
    CoreCount, 
    L3Cache,
    Frequency
FROM CPUs
ORDER BY L3Cache DESC;
GO

-- =============================================
-- 4. STORED PROCEDURES (Saklı Yordamlar)
-- =============================================

-- SP 1: Belirli bir RAM miktarının üzerindeki sistemleri getir
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_GetSystemsByMinRam]') AND type in (N'P', N'PC'))
    DROP PROCEDURE [dbo].[sp_GetSystemsByMinRam];
GO

CREATE PROCEDURE [dbo].[sp_GetSystemsByMinRam]
    @MinRam INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        us.*,
        u.UserName,
        g.ModelName AS GpuName,
        c.ModelName AS CpuName
    FROM UserSystems us
    INNER JOIN AspNetUsers u ON us.AppUserId = u.Id
    INNER JOIN GPUs g ON us.GPUId = g.Id
    INNER JOIN CPUs c ON us.CPUId = c.Id
    WHERE us.RamAmount >= @MinRam
    ORDER BY us.RamAmount DESC;
END
GO

-- SP 2: Bir kullanıcının toplam sistem sayısını getir
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[sp_CountUserSystems]') AND type in (N'P', N'PC'))
    DROP PROCEDURE [dbo].[sp_CountUserSystems];
GO

CREATE PROCEDURE [dbo].[sp_CountUserSystems]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT COUNT(*) AS SystemCount 
    FROM UserSystems 
    WHERE AppUserId = @UserId;
END
GO

-- =============================================
-- 5. FUNCTIONS (Fonksiyonlar)
-- =============================================

-- Function 1: Basit FPS Skoru Hesapla
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fn_CalculateSimpleScore]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
    DROP FUNCTION [dbo].[fn_CalculateSimpleScore];
GO

CREATE FUNCTION [dbo].[fn_CalculateSimpleScore]
(
    @Vram INT,
    @Cores INT
)
RETURNS INT
AS
BEGIN
    RETURN (@Vram * 10) + (@Cores * 5);
END
GO

-- Function 2: GPU Tam Adını Getir
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[fn_GetGpuDescription]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
    DROP FUNCTION [dbo].[fn_GetGpuDescription];
GO

CREATE FUNCTION [dbo].[fn_GetGpuDescription]
(
    @ModelName NVARCHAR(255),
    @Vram INT
)
RETURNS NVARCHAR(300)
AS
BEGIN
    RETURN @ModelName + ' (' + CAST(@Vram AS NVARCHAR(10)) + ' GB VRAM)';
END
GO

-- =============================================
-- 6. SEED DATA (Başlangıç Verileri)
-- =============================================

-- GPU Verileri
IF NOT EXISTS (SELECT * FROM GPUs WHERE ModelName = 'Nvidia RTX 3060')
    INSERT INTO GPUs (ModelName, Vram, BusWidth, MaxFrequency, CreatedDate) VALUES
    ('Nvidia RTX 3060', 12, 192, 1777, GETDATE());

IF NOT EXISTS (SELECT * FROM GPUs WHERE ModelName = 'Nvidia RTX 4090')
    INSERT INTO GPUs (ModelName, Vram, BusWidth, MaxFrequency, CreatedDate) VALUES
    ('Nvidia RTX 4090', 24, 384, 2520, GETDATE());

IF NOT EXISTS (SELECT * FROM GPUs WHERE ModelName = 'AMD Radeon RX 6600')
    INSERT INTO GPUs (ModelName, Vram, BusWidth, MaxFrequency, CreatedDate) VALUES
    ('AMD Radeon RX 6600', 8, 128, 2491, GETDATE());
GO

-- CPU Verileri
IF NOT EXISTS (SELECT * FROM CPUs WHERE ModelName = 'Intel Core i5-12400F')
    INSERT INTO CPUs (ModelName, CoreCount, Frequency, L3Cache, CreatedDate) VALUES
    ('Intel Core i5-12400F', 6, 4.4, 18, GETDATE());

IF NOT EXISTS (SELECT * FROM CPUs WHERE ModelName = 'AMD Ryzen 5 5600')
    INSERT INTO CPUs (ModelName, CoreCount, Frequency, L3Cache, CreatedDate) VALUES
    ('AMD Ryzen 5 5600', 6, 4.4, 32, GETDATE());
GO

-- Oyun Verileri
IF NOT EXISTS (SELECT * FROM Games WHERE Name = 'Cyberpunk 2077')
    INSERT INTO Games (Name, ImageUrl, CreatedDate) VALUES
    ('Cyberpunk 2077', NULL, GETDATE());

IF NOT EXISTS (SELECT * FROM Games WHERE Name = 'Red Dead Redemption 2')
    INSERT INTO Games (Name, ImageUrl, CreatedDate) VALUES
    ('Red Dead Redemption 2', NULL, GETDATE());

IF NOT EXISTS (SELECT * FROM Games WHERE Name = 'Call of Duty: Warzone')
    INSERT INTO Games (Name, ImageUrl, CreatedDate) VALUES
    ('Call of Duty: Warzone', NULL, GETDATE());
GO

-- Roller
IF NOT EXISTS (SELECT * FROM AspNetRoles WHERE NormalizedName = 'ADMIN')
    INSERT INTO AspNetRoles (Name, NormalizedName, ConcurrencyStamp) VALUES
    ('Admin', 'ADMIN', NEWID());

IF NOT EXISTS (SELECT * FROM AspNetRoles WHERE NormalizedName = 'MEMBER')
    INSERT INTO AspNetRoles (Name, NormalizedName, ConcurrencyStamp) VALUES
    ('Member', 'MEMBER', NEWID());
GO

-- Admin Kullanıcısı (Şifre hash'i Identity tarafından oluşturulacak)
IF NOT EXISTS (SELECT * FROM AspNetUsers WHERE UserName = 'admin@gmail.com')
BEGIN
    INSERT INTO AspNetUsers (
        UserName, 
        NormalizedUserName, 
        Email, 
        NormalizedEmail, 
        EmailConfirmed, 
        FirstName, 
        LastName, 
        CreatedDate,
        SecurityStamp,
        ConcurrencyStamp
    ) VALUES (
        'admin@gmail.com',
        'ADMIN@GMAIL.COM',
        'admin@gmail.com',
        'ADMIN@GMAIL.COM',
        1,
        'Admin',
        'Admin',
        GETDATE(),
        NEWID(),
        NEWID()
    );
    
    -- Admin Kullanıcısını Admin Rolüne Ekle
    INSERT INTO AspNetUserRoles (UserId, RoleId)
    SELECT u.Id, r.Id
    FROM AspNetUsers u
    CROSS JOIN AspNetRoles r
    WHERE u.UserName = 'admin@gmail.com' AND r.NormalizedName = 'ADMIN';
END
GO

-- =============================================
-- 7. PERFORMANS İYİLEŞTİRMELERİ
-- =============================================

-- Composite Index: Kullanıcı sistemlerini tarihe göre sıralama için
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_UserSystems_AppUserId_CreatedDate')
    CREATE NONCLUSTERED INDEX [IX_UserSystems_AppUserId_CreatedDate] 
    ON [dbo].[UserSystems]([AppUserId] ASC, [CreatedDate] DESC);
GO

-- Composite Index: GPU performans sorguları için
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_GPUs_Vram_MaxFrequency')
    CREATE NONCLUSTERED INDEX [IX_GPUs_Vram_MaxFrequency] 
    ON [dbo].[GPUs]([Vram] DESC, [MaxFrequency] DESC);
GO

-- Composite Index: CPU performans sorguları için
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_CPUs_CoreCount_L3Cache')
    CREATE NONCLUSTERED INDEX [IX_CPUs_CoreCount_L3Cache] 
    ON [dbo].[CPUs]([CoreCount] DESC, [L3Cache] DESC);
GO

-- =============================================
-- 8. VERİTABANI İSTATİSTİKLERİ
-- =============================================

SELECT 
    t.name AS 'Tablo Adı',
    p.rows AS 'Satır Sayısı',
    CAST(ROUND(((SUM(a.total_pages) * 8) / 1024.00), 2) AS NUMERIC(36, 2)) AS 'Boyut (MB)'
FROM sys.tables t
INNER JOIN sys.indexes i ON t.object_id = i.object_id
INNER JOIN sys.partitions p ON i.object_id = p.object_id AND i.index_id = p.index_id
INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
WHERE t.is_ms_shipped = 0
GROUP BY t.name, p.rows
ORDER BY SUM(a.total_pages) DESC;
GO

-- =============================================
-- SCRIPT TAMAMLANDI
-- =============================================

PRINT 'GameBoosterDB veritabanı başarıyla oluşturuldu!';
GO

