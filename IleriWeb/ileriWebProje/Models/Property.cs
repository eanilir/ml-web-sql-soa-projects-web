using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace ileriWebProje.Models
{
    [Table("properties")]
    public class Property
    {
        [Key]
        [Column("property_id")]
        public int Id { get; set; }

        [Required]
        [MaxLength(200)]
        [Column("title")]
        public string Title { get; set; } = string.Empty;

        [Column("description")]
        public string? Description { get; set; }

        [Required]
        [Column("category_id")]
        public int CategoryId { get; set; }

        [Required]
        [Column("city_id")]
        public int CityId { get; set; }

        [Required]
        [Column("district_id")]
        public int DistrictId { get; set; }

        [Column("address")]
        public string? Address { get; set; }

        [Required]
        [Column("price")]
        public decimal Price { get; set; }

        [Column("area_sqm")]
        public decimal? AreaSqm { get; set; }

        [Column("room_count")]
        public int? RoomCount { get; set; }

        [Column("bathroom_count")]
        public int? BathroomCount { get; set; }

        [Column("floor_number")]
        public int? FloorNumber { get; set; }

        [Column("building_age")]
        public int? BuildingAge { get; set; }

        [Column("has_parking")]
        public bool HasParking { get; set; } = false;

        [Column("has_elevator")]
        public bool HasElevator { get; set; } = false;

        [Required]
        [MaxLength(20)]
        [Column("status")]
        public string Status { get; set; } = "Active";

        [Required]
        [Column("owner_id")]
        public int OwnerId { get; set; }

        [Column("created_at")]
        public DateTime CreatedAt { get; set; } = DateTime.Now;

        [Column("updated_at")]
        public DateTime UpdatedAt { get; set; } = DateTime.Now;

        [Column("view_count")]
        public int ViewCount { get; set; } = 0;

        [MaxLength(100)]
        [Column("region")]
        public string? Region { get; set; }

        [Column("residential_units")]
        public float? ResidentialUnits { get; set; }

        [Column("total_units")]
        public float? TotalUnits { get; set; }

        [Column("age")]
        public float? Age { get; set; }

        [MaxLength(50)]
        [Column("bina_kategorisi")]
        public string? BinaKategorisi { get; set; }

        [MaxLength(50)]
        [Column("vergi_sinifi")]
        public string? VergiSinifi { get; set; }
    }
}
