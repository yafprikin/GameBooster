using System;
namespace GameBooster.Core.Entities
{
	public class Game : BaseEntity
	{
        public string Name { get; set; } = null!; 
        public string? ImageUrl { get; set; }     
    }
}

