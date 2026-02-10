-- =============================================
-- GameBooster MySQL Veritabanı Oluşturma Scripti
-- =============================================

-- Veritabanını oluştur
CREATE DATABASE IF NOT EXISTS GameBoosterDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE GameBoosterDB;

-- =============================================
-- 1. ASP.NET CORE IDENTITY TABLOLARI
-- =============================================

-- Roller Tablosu
CREATE TABLE IF NOT EXISTS AspNetRoles (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(256) NULL,
    NormalizedName VARCHAR(256) NULL,
    ConcurrencyStamp VARCHAR(500) NULL,
    INDEX IX_AspNetRoles_NormalizedName (NormalizedName)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kullanıcılar Tablosu
CREATE TABLE IF NOT EXISTS AspNetUsers (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(255) NOT NULL DEFAULT '',
    LastName VARCHAR(255) NOT NULL DEFAULT '',
    CreatedDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UserName VARCHAR(256) NULL,
    NormalizedUserName VARCHAR(256) NULL,
    Email VARCHAR(256) NULL,
    NormalizedEmail VARCHAR(256) NULL,
    EmailConfirmed TINYINT(1) NOT NULL DEFAULT 0,
    PasswordHash VARCHAR(500) NULL,
    SecurityStamp VARCHAR(500) NULL,
    ConcurrencyStamp VARCHAR(500) NULL,
    PhoneNumber VARCHAR(255) NULL,
    PhoneNumberConfirmed TINYINT(1) NOT NULL DEFAULT 0,
    TwoFactorEnabled TINYINT(1) NOT NULL DEFAULT 0,
    LockoutEnd DATETIME NULL,
    LockoutEnabled TINYINT(1) NOT NULL DEFAULT 0,
    AccessFailedCount INT NOT NULL DEFAULT 0,
    INDEX IX_AspNetUsers_Email (NormalizedEmail),
    INDEX IX_AspNetUsers_UserName (NormalizedUserName)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kullanıcı Rolleri Tablosu
CREATE TABLE IF NOT EXISTS AspNetUserRoles (
    UserId INT NOT NULL,
    RoleId INT NOT NULL,
    PRIMARY KEY (UserId, RoleId),
    FOREIGN KEY (UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE,
    FOREIGN KEY (RoleId) REFERENCES AspNetRoles(Id) ON DELETE CASCADE,
    INDEX IX_AspNetUserRoles_RoleId (RoleId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kullanıcı Claims Tablosu
CREATE TABLE IF NOT EXISTS AspNetUserClaims (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    UserId INT NOT NULL,
    ClaimType VARCHAR(500) NULL,
    ClaimValue VARCHAR(500) NULL,
    FOREIGN KEY (UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE,
    INDEX IX_AspNetUserClaims_UserId (UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Rol Claims Tablosu
CREATE TABLE IF NOT EXISTS AspNetRoleClaims (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    RoleId INT NOT NULL,
    ClaimType VARCHAR(500) NULL,
    ClaimValue VARCHAR(500) NULL,
    FOREIGN KEY (RoleId) REFERENCES AspNetRoles(Id) ON DELETE CASCADE,
    INDEX IX_AspNetRoleClaims_RoleId (RoleId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kullanıcı Girişleri Tablosu
CREATE TABLE IF NOT EXISTS AspNetUserLogins (
    LoginProvider VARCHAR(255) NOT NULL,
    ProviderKey VARCHAR(255) NOT NULL,
    ProviderDisplayName VARCHAR(500) NULL,
    UserId INT NOT NULL,
    PRIMARY KEY (LoginProvider, ProviderKey),
    FOREIGN KEY (UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE,
    INDEX IX_AspNetUserLogins_UserId (UserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kullanıcı Tokenları Tablosu
CREATE TABLE IF NOT EXISTS AspNetUserTokens (
    UserId INT NOT NULL,
    LoginProvider VARCHAR(255) NOT NULL,
    Name VARCHAR(255) NOT NULL,
    Value VARCHAR(500) NULL,
    PRIMARY KEY (UserId, LoginProvider, Name),
    FOREIGN KEY (UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 2. UYGULAMA TABLOLARI
-- =============================================

-- GPU (Ekran Kartı) Tablosu
CREATE TABLE IF NOT EXISTS GPUs (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    ModelName VARCHAR(255) NOT NULL,
    Vram INT NOT NULL COMMENT 'GB cinsinden',
    BusWidth INT NOT NULL COMMENT 'Bit cinsinden',
    MaxFrequency INT NOT NULL COMMENT 'MHz cinsinden',
    CreatedDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE INDEX IX_GPUs_ModelName (ModelName)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- CPU (İşlemci) Tablosu
CREATE TABLE IF NOT EXISTS CPUs (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    ModelName VARCHAR(255) NOT NULL,
    CoreCount INT NOT NULL COMMENT 'Çekirdek Sayısı',
    Frequency DOUBLE NOT NULL COMMENT 'GHz cinsinden',
    L3Cache INT NOT NULL COMMENT 'MB cinsinden',
    CreatedDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE INDEX IX_CPUs_ModelName (ModelName)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Oyunlar Tablosu
CREATE TABLE IF NOT EXISTS Games (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    ImageUrl VARCHAR(500) NULL,
    CreatedDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Kullanıcı Sistemleri Tablosu
CREATE TABLE IF NOT EXISTS UserSystems (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    SystemName VARCHAR(255) NOT NULL DEFAULT 'My Gaming Rig',
    RamAmount INT NOT NULL COMMENT 'GB cinsinden',
    AppUserId INT NOT NULL,
    GPUId INT NOT NULL,
    CPUId INT NOT NULL,
    CreatedDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (AppUserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE,
    FOREIGN KEY (GPUId) REFERENCES GPUs(Id) ON DELETE RESTRICT,
    FOREIGN KEY (CPUId) REFERENCES CPUs(Id) ON DELETE RESTRICT,
    INDEX IX_UserSystems_AppUserId (AppUserId),
    INDEX IX_UserSystems_GPUId (GPUId),
    INDEX IX_UserSystems_CPUId (CPUId),
    CONSTRAINT CK_RamAmount_Positive CHECK (RamAmount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- FPS Tahmin Logları Tablosu
CREATE TABLE IF NOT EXISTS PredictionLogs (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    AppUserId INT NULL COMMENT 'Giriş yapmadıysa null olabilir',
    GameName VARCHAR(255) NOT NULL,
    GpuModel VARCHAR(255) NOT NULL,
    CpuModel VARCHAR(255) NOT NULL,
    RamAmount INT NOT NULL,
    PredictedFps DOUBLE NOT NULL COMMENT 'ML Modelinden gelen cevap',
    CreatedDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (AppUserId) REFERENCES AspNetUsers(Id) ON DELETE SET NULL,
    INDEX IX_PredictionLogs_AppUserId (AppUserId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 3. VIEW'LER (Görünümler)
-- =============================================

-- View 1: Sistem Detayları (Kullanıcı, GPU, CPU birleşimi)
CREATE OR REPLACE VIEW vw_SystemDetails AS
SELECT 
    us.Id, 
    us.SystemName, 
    u.UserName, 
    g.ModelName AS GpuName, 
    c.ModelName AS CpuName, 
    us.RamAmount,
    us.CreatedDate
FROM UserSystems us
JOIN AspNetUsers u ON us.AppUserId = u.Id
JOIN GPUs g ON us.GPUId = g.Id
JOIN CPUs c ON us.CPUId = c.Id;

-- View 2: GPU Performans Sıralaması
CREATE OR REPLACE VIEW vw_GpuPerformance AS
SELECT ModelName, Vram, MaxFrequency 
FROM GPUs 
WHERE Vram >= 8
ORDER BY Vram DESC, MaxFrequency DESC;

-- View 3: Kullanıcı İstatistikleri (Kim kaç sistem kaydetmiş?)
CREATE OR REPLACE VIEW vw_UserStats AS
SELECT 
    u.Id,
    u.UserName, 
    u.Email,
    COUNT(us.Id) as SystemCount
FROM AspNetUsers u
LEFT JOIN UserSystems us ON u.Id = us.AppUserId
GROUP BY u.Id, u.UserName, u.Email;

-- View 4: Yüksek RAM'li Sistemler
CREATE OR REPLACE VIEW vw_HighEndSystems AS
SELECT 
    us.*,
    u.UserName,
    g.ModelName AS GpuName,
    c.ModelName AS CpuName
FROM UserSystems us
JOIN AspNetUsers u ON us.AppUserId = u.Id
JOIN GPUs g ON us.GPUId = g.Id
JOIN CPUs c ON us.CPUId = c.Id
WHERE us.RamAmount >= 32;

-- View 5: İşlemci Önbellek Raporu
CREATE OR REPLACE VIEW vw_CpuCacheReport AS
SELECT 
    ModelName, 
    CoreCount, 
    L3Cache,
    Frequency
FROM CPUs
ORDER BY L3Cache DESC;

-- =============================================
-- 4. STORED PROCEDURES (Saklı Yordamlar)
-- =============================================

DELIMITER //

-- SP 1: Belirli bir RAM miktarının üzerindeki sistemleri getir
CREATE PROCEDURE IF NOT EXISTS sp_GetSystemsByMinRam(IN MinRam INT)
BEGIN
    SELECT 
        us.*,
        u.UserName,
        g.ModelName AS GpuName,
        c.ModelName AS CpuName
    FROM UserSystems us
    JOIN AspNetUsers u ON us.AppUserId = u.Id
    JOIN GPUs g ON us.GPUId = g.Id
    JOIN CPUs c ON us.CPUId = c.Id
    WHERE us.RamAmount >= MinRam
    ORDER BY us.RamAmount DESC;
END //

-- SP 2: Bir kullanıcının toplam sistem sayısını getir
CREATE PROCEDURE IF NOT EXISTS sp_CountUserSystems(IN UserId INT)
BEGIN
    SELECT COUNT(*) AS SystemCount 
    FROM UserSystems 
    WHERE AppUserId = UserId;
END //

DELIMITER ;

-- =============================================
-- 5. FUNCTIONS (Fonksiyonlar)
-- =============================================

DELIMITER //

-- Function 1: Basit FPS Skoru Hesapla (Matematiksel)
CREATE FUNCTION IF NOT EXISTS fn_CalculateSimpleScore(Vram INT, Cores INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    RETURN (Vram * 10) + (Cores * 5);
END //

-- Function 2: GPU Tam Adını Getir (Formatlı String)
CREATE FUNCTION IF NOT EXISTS fn_GetGpuDescription(ModelName VARCHAR(255), Vram INT)
RETURNS VARCHAR(300)
DETERMINISTIC
READS SQL DATA
BEGIN
    RETURN CONCAT(ModelName, ' (', CAST(Vram AS CHAR), ' GB VRAM)');
END //

DELIMITER ;

-- =============================================
-- 6. SEED DATA (Başlangıç Verileri)
-- =============================================

-- GPU Verileri
INSERT INTO GPUs (ModelName, Vram, BusWidth, MaxFrequency, CreatedDate) VALUES
('Nvidia RTX 3060', 12, 192, 1777, NOW()),
('Nvidia RTX 4090', 24, 384, 2520, NOW()),
('AMD Radeon RX 6600', 8, 128, 2491, NOW())
ON DUPLICATE KEY UPDATE ModelName = ModelName;

-- CPU Verileri
INSERT INTO CPUs (ModelName, CoreCount, Frequency, L3Cache, CreatedDate) VALUES
('Intel Core i5-12400F', 6, 4.4, 18, NOW()),
('AMD Ryzen 5 5600', 6, 4.4, 32, NOW())
ON DUPLICATE KEY UPDATE ModelName = ModelName;

-- Oyun Verileri
INSERT INTO Games (Name, ImageUrl, CreatedDate) VALUES
('Cyberpunk 2077', NULL, NOW()),
('Red Dead Redemption 2', NULL, NOW()),
('Call of Duty: Warzone', NULL, NOW())
ON DUPLICATE KEY UPDATE Name = Name;

-- Roller
INSERT INTO AspNetRoles (Name, NormalizedName, ConcurrencyStamp) VALUES
('Admin', 'ADMIN', UUID()),
('Member', 'MEMBER', UUID())
ON DUPLICATE KEY UPDATE Name = Name;

-- Admin Kullanıcısı (Şifre: Admin123 - Hash'lenmiş olarak eklenmeli)
-- Not: Gerçek projede Identity'nin PasswordHasher'ı kullanılmalı
-- Burada örnek olarak bırakıldı, gerçek şifre hash'i Identity tarafından oluşturulacak
INSERT INTO AspNetUsers (
    UserName, 
    NormalizedUserName, 
    Email, 
    NormalizedEmail, 
    EmailConfirmed, 
    FirstName, 
    LastName, 
    CreatedDate,
    PasswordHash,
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
    NOW(),
    NULL, -- PasswordHash Identity tarafından oluşturulacak
    UUID(),
    UUID()
)
ON DUPLICATE KEY UPDATE UserName = UserName;

-- Admin Kullanıcısını Admin Rolüne Ekle
INSERT INTO AspNetUserRoles (UserId, RoleId)
SELECT u.Id, r.Id
FROM AspNetUsers u
CROSS JOIN AspNetRoles r
WHERE u.UserName = 'admin@gmail.com' AND r.NormalizedName = 'ADMIN'
ON DUPLICATE KEY UPDATE UserId = UserId;

-- =============================================
-- 7. PERFORMANS İYİLEŞTİRMELERİ
-- =============================================

-- Composite Index: Kullanıcı sistemlerini tarihe göre sıralama için
CREATE INDEX IF NOT EXISTS IX_UserSystems_AppUserId_CreatedDate 
ON UserSystems(AppUserId, CreatedDate DESC);

-- Composite Index: GPU ve CPU performans sorguları için
CREATE INDEX IF NOT EXISTS IX_GPUs_Vram_MaxFrequency 
ON GPUs(Vram DESC, MaxFrequency DESC);

CREATE INDEX IF NOT EXISTS IX_CPUs_CoreCount_L3Cache 
ON CPUs(CoreCount DESC, L3Cache DESC);

-- =============================================
-- 8. VERİTABANI İSTATİSTİKLERİ
-- =============================================

-- Tablo boyutlarını göster
SELECT 
    TABLE_NAME AS 'Tablo Adı',
    ROUND(((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024), 2) AS 'Boyut (MB)',
    TABLE_ROWS AS 'Satır Sayısı'
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'GameBoosterDB'
ORDER BY (DATA_LENGTH + INDEX_LENGTH) DESC;

-- =============================================
-- SCRIPT TAMAMLANDI
-- =============================================

SELECT 'GameBoosterDB veritabanı başarıyla oluşturuldu!' AS 'Durum';

