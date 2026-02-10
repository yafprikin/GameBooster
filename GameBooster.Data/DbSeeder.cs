
using GameBooster.Core.Entities;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.DependencyInjection;

namespace GameBooster.Data
{
    public class DbSeeder
    {
        public static void Seed(GameBoosterDbContext context)
        {

            if (!context.GPUs.Any())
            {
                var gpus = new List<GPU>
                {
                    new GPU {ModelName = "Nvidia RTX 3060", Vram=12,BusWidth=192,MaxFrequency=1777},
                    new GPU {ModelName = "Nvidia RTX 4090", Vram=24,BusWidth=384,MaxFrequency=2520},
                    new GPU {ModelName = "AMD Radeon RX 6600", Vram=8,BusWidth=128,MaxFrequency=2491}
                };
                context.GPUs.AddRange(gpus);
            }
            if (!context.CPUs.Any())
            {
                var cpus = new List<CPU>
                {
                    new CPU { ModelName = "Intel Core i5-12400F", CoreCount = 6, Frequency = 4.4, L3Cache = 18 },
                    new CPU { ModelName = "AMD Ryzen 5 5600", CoreCount = 6, Frequency = 4.4, L3Cache = 32 }
                };
                context.CPUs.AddRange(cpus);
            }
            if (!context.Games.Any())
            {
                var games = new List<Game>
                {
                    new Game { Name = "Cyberpunk 2077" },
                    new Game { Name = "Red Dead Redemption 2" },
                    new Game { Name = "Call of Duty: Warzone" }
                };
                context.Games.AddRange(games);
            }

            context.SaveChanges();
        }


        public static async Task SeedRolesAndAdminAsync(IServiceProvider serviceProvider)
        {
            var roleManager = serviceProvider.GetRequiredService<RoleManager<IdentityRole<int>>>();
            var userManager = serviceProvider.GetRequiredService<UserManager<AppUser>>();

            // 1. ROLLERİ OLUŞTUR
            string[] roleNames = { "Admin", "Member" };
            foreach (var roleName in roleNames)
            {
                var roleExist = await roleManager.RoleExistsAsync(roleName);
                if (!roleExist)
                {
                    await roleManager.CreateAsync(new IdentityRole<int>(roleName));
                }
            }

            // 2. ADMIN KULLANCISINI OLUŞTUR
            var adminEmail = "admin@gmail.com"; // Admin giriş bilgileri
            var adminUser = await userManager.FindByEmailAsync(adminEmail);

            if (adminUser == null)
            {
                var newAdmin = new AppUser
                {
                    UserName = adminEmail,
                    Email = adminEmail,
                    FirstName = "Admin",
                    LastName = "Admin",
                    EmailConfirmed = true,
                    CreatedDate = DateTime.Now
                };

                var createPowerUser = await userManager.CreateAsync(newAdmin, "Admin123"); // Şifre: Admin123
                if (createPowerUser.Succeeded)
                {
                    await userManager.AddToRoleAsync(newAdmin, "Admin");
                }
            }
        }
    }
}