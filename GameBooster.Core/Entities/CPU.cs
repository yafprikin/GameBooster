namespace GameBooster.Core.Entities
{
    public class CPU : BaseEntity
    {
        public string ModelName { get; set; } = null!;
        public int CoreCount { get; set; }     // Çekirdek Sayısı
        public double Frequency { get; set; }  // GHz 
        public int L3Cache { get; set; }       // MB

        
        public ICollection<UserSystem> UserSystems { get; set; } = new List<UserSystem>();
    }
}

