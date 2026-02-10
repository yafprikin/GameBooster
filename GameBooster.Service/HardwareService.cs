
using System.Threading.Tasks;
using GameBooster.Core.Entities;
using GameBooster.Core.Interfaces;
using GameBooster.Data;
using Microsoft.EntityFrameworkCore;

namespace GameBooster.Service 
{
    public class HardwareService : IHardwareService
    {
        private readonly GameBoosterDbContext _context;

        public HardwareService(GameBoosterDbContext context)
        {
            _context = context;
        }

    public async Task<double> CalculateFpsAsync(int gpuId, int cpuId, int gameId, int ram)
        {
            // 1. Veritabanından parçaları çek
            var gpu = await _context.GPUs.FindAsync(gpuId);
            var cpu = await _context.CPUs.FindAsync(cpuId);

            // Güvenlik: Eğer ID bulunamazsa 0 dön
            if (gpu == null || cpu == null) return 0;

            // 2. MOCK (SAHTE) ALGORİTMA
            // ML servisi gelene kadar basit matematiksel model
            double baseFps = 30;
            double score = baseFps + (gpu.Vram * 5) + (cpu.CoreCount * 2) + (ram * 1.5);

            // Simülasyon hissi için ufak rastgelelik
            var random = new Random();
            score += random.Next(-5, 5);

            // Sonucu yuvarla (Örn: 75.4)
            return Math.Round(score, 1);
        }

        public async Task DeleteSystemByAdminAsync(int systemId)
        {
            var system = await _context.UserSystems.FindAsync(systemId);
            if(system != null) 
            {
                _context.UserSystems.Remove(system);
                await _context.SaveChangesAsync();
            }
        }

        public async Task<bool> DeleteUserSystemAsync(int systemId, int userId)
        {
            var system = await _context.UserSystems.FindAsync(systemId);

            if(system != null && system.AppUserId == userId) 
            {
                _context.UserSystems.Remove(system);
                await _context.SaveChangesAsync();
                return true;
            }
            return false;
        }

        public async Task<CPU?> GetCpuByIdAsync(int id)
        {
            return await _context.CPUs.FindAsync(id);
        }

        public async Task<List<CPU>> GetCPUsAsync()
        {
            return await _context.CPUs.OrderBy(c => c.ModelName).ToListAsync(); 
        }

        public async Task<List<Game>> GetGamesAsync()
        {
            return await _context.Games.OrderBy(g => g.Name).ToListAsync();
        }

        public async Task<GPU?> GetGpuByIdAsync(int id)
        {
            return await _context.GPUs.FindAsync(id);
        }

        public async Task<List<GPU>> GetGPUsAsync()
        {
            return await _context.GPUs.OrderBy(c => c.ModelName).ToListAsync();
        }

        public async Task<int> GetTotalHardwareCountAsync()
        {
            var gpuCount = await _context.GPUs.CountAsync();
            var cpuCount = await _context.CPUs.CountAsync();

            return gpuCount + cpuCount;
        }

        public async Task<List<UserSystem>> GetUserSystemsAsync(int userId)
        {
            return await _context.UserSystems
            .Include(u => u.GPU)
            .Include(u => u.CPU)
            .Where(u => u.AppUserId == userId)
            .OrderByDescending(u => u.CreatedDate)
            .ToListAsync();
        }

        public async Task SaveUserSystemAsync(int userId, int gpuId, int cpuId, int ram, string systemName)
        {
            var newSystem = new UserSystem 
            {
                AppUserId = userId,
                GPUId = gpuId,
                CPUId = cpuId,
                RamAmount = ram,
                SystemName = systemName,
                CreatedDate = DateTime.Now
            };

            _context.UserSystems.Add(newSystem);
            await _context.SaveChangesAsync();
        }
    }
}