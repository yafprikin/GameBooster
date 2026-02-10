using System;
namespace GameBooster.Core.Entities
{
	public class GPU : BaseEntity
	{
		public string ModelName { get; set; } = null!;
		public int Vram { get; set; } // GB
		public int BusWidth { get; set; } //Bit
		public int MaxFrequency { get; set; } //MHz

		public ICollection<UserSystem> UserSystems { get; set; } = new List<UserSystem>();
	}
}

