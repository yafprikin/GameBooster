using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace GameBooster.Data.Migrations
{
    public partial class AddDatabaseObjects : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // View 1: Sistem Detayları (Kullanıcı, GPU, CPU birleşimi)
            migrationBuilder.Sql(@"
                CREATE VIEW vw_SystemDetails AS
                SELECT 
                    us.Id, 
                    us.SystemName, 
                    u.UserName, 
                    g.ModelName AS GpuName, 
                    c.ModelName AS CpuName, 
                    us.RamAmount
                FROM UserSystems us
                JOIN AspNetUsers u ON us.AppUserId = u.Id
                JOIN GPUs g ON us.GPUId = g.Id
                JOIN CPUs c ON us.CPUId = c.Id;
            ");

            // View 2: GPU Performans Sıralaması
            migrationBuilder.Sql(@"
                CREATE VIEW vw_GpuPerformance AS
                SELECT ModelName, Vram, MaxFrequency 
                FROM GPUs 
                WHERE Vram >= 8;
            ");

            // View 3: Kullanıcı İstatistikleri (Kim kaç sistem kaydetmiş?)
            migrationBuilder.Sql(@"
                CREATE VIEW vw_UserStats AS
                SELECT u.UserName, COUNT(us.Id) as SystemCount
                FROM AspNetUsers u
                LEFT JOIN UserSystems us ON u.Id = us.AppUserId
                GROUP BY u.UserName;
            ");

            // View 4: Yüksek RAM'li Sistemler
            migrationBuilder.Sql(@"
                CREATE VIEW vw_HighEndSystems AS
                SELECT * FROM UserSystems WHERE RamAmount >= 32;
            ");

            // View 5: İşlemci Önbellek Raporu
            migrationBuilder.Sql(@"
                CREATE VIEW vw_CpuCacheReport AS
                SELECT ModelName, CoreCount, L3Cache 
                FROM CPUs;
            ");

            // SP 1: Belirli bir RAM miktarının üzerindeki sistemleri getir
            migrationBuilder.Sql(@"
                CREATE PROCEDURE sp_GetSystemsByMinRam
                    @MinRam INT
                AS
                BEGIN
                    SELECT * FROM UserSystems WHERE RamAmount >= @MinRam
                END;
            ");

            // SP 2: Bir kullanıcının toplam sistem sayısını getir
            migrationBuilder.Sql(@"
                CREATE PROCEDURE sp_CountUserSystems
                    @UserId INT
                AS
                BEGIN
                    SELECT COUNT(*) FROM UserSystems WHERE AppUserId = @UserId
                END;
            ");

            // Function 1: Basit FPS Skoru Hesapla (Matematiksel)
            migrationBuilder.Sql(@"
                CREATE FUNCTION fn_CalculateSimpleScore (@Vram INT, @Cores INT)
                RETURNS INT
                AS
                BEGIN
                    RETURN (@Vram * 10) + (@Cores * 5)
                END;
            ");

            // Function 2: GPU Tam Adını Getir (Formatlı String)
            migrationBuilder.Sql(@"
                CREATE FUNCTION fn_GetGpuDescription (@ModelName NVARCHAR(100), @Vram INT)
                RETURNS NVARCHAR(150)
                AS
                BEGIN
                    RETURN @ModelName + ' (' + CAST(@Vram AS NVARCHAR(10)) + ' GB VRAM)'
                END;
            ");
            
            // RAM miktarı eksi (-) girilemesin diye veritabanı seviyesinde kural
            migrationBuilder.Sql(@"
                ALTER TABLE UserSystems
                ADD CONSTRAINT CK_RamAmount_Positive CHECK (RamAmount > 0);
            ");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Geri alma işlemi (Hepsini siler)
            migrationBuilder.Sql("DROP VIEW IF EXISTS vw_SystemDetails");
            migrationBuilder.Sql("DROP VIEW IF EXISTS vw_GpuPerformance");
            migrationBuilder.Sql("DROP VIEW IF EXISTS vw_UserStats");
            migrationBuilder.Sql("DROP VIEW IF EXISTS vw_HighEndSystems");
            migrationBuilder.Sql("DROP VIEW IF EXISTS vw_CpuCacheReport");
            
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS sp_GetSystemsByMinRam");
            migrationBuilder.Sql("DROP PROCEDURE IF EXISTS sp_CountUserSystems");
            
            migrationBuilder.Sql("DROP FUNCTION IF EXISTS fn_CalculateSimpleScore");
            migrationBuilder.Sql("DROP FUNCTION IF EXISTS fn_GetGpuDescription");
            
            migrationBuilder.Sql("ALTER TABLE UserSystems DROP CONSTRAINT CK_RamAmount_Positive");
        }
    }
}