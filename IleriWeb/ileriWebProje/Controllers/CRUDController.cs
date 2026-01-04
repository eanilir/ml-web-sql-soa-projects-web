using Microsoft.AspNetCore.Mvc;
using ileriWebProje.Data;
using ileriWebProje.Models;
using ileriWebProje.Services.ML;
using Microsoft.EntityFrameworkCore;

namespace ileriWebProje.Controllers
{
    public class CRUDController : Controller
    {
        ApplicationDbContext _db;
        PricePredictor _pricePredictor;

        public CRUDController(ApplicationDbContext db, PricePredictor pricePredictor)
        {
            _db = db;
            _pricePredictor = pricePredictor;
        }

        decimal NormalizePrice(string? raw, decimal current)
        {
            if (string.IsNullOrWhiteSpace(raw)) return current;
            raw = raw.Trim();
            var lastComma = raw.LastIndexOf(',');
            var lastDot = raw.LastIndexOf('.');
            if (lastComma > lastDot)
            {
                raw = raw.Replace(".", "").Replace(",", ".");
            }
            else if (lastDot > lastComma)
            {
                raw = raw.Replace(",", "");
            }
            else
            {
                raw = raw.Replace(",", "").Replace(".", "");
            }
            if (decimal.TryParse(raw, System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out var result))
                return result;
            return current;
        }

        public IActionResult Dashboard()
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");

            var all = _db.Properties.ToList();
            var random = new Random();
            var items = all.OrderBy(x => random.Next()).Take(10).ToList();
            return View(items);
        }

        [HttpGet]
        public IActionResult Create()
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");
            return View();
        }

        [HttpPost]
        public IActionResult Create(Property property)
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");

            try
            {
                property.Price = NormalizePrice(Request.Form["Price"], property.Price);

                property.Description = string.IsNullOrWhiteSpace(property.Description) ? string.Empty : property.Description;
                property.Region = string.IsNullOrWhiteSpace(property.Region) ? "MidtownWest" : property.Region;
                
                if (string.IsNullOrWhiteSpace(property.Title))
                {
                    property.Title = "Temp";
                }

                if (property.Price <= 0)
                {
                    var predicted = _pricePredictor.Predict(
                        residentialUnits: property.ResidentialUnits ?? 0f,
                        totalUnits: property.TotalUnits ?? 0f,
                        age: (float?)(property.BuildingAge ?? 0) ?? 0f,
                        buildingClass: property.BinaKategorisi ?? "",
                        taxClass: property.VergiSinifi ?? "",
                        areaSqm: (float?)(property.AreaSqm ?? null),
                        roomCount: property.RoomCount,
                        bathroomCount: property.BathroomCount,
                        floorNumber: property.FloorNumber,
                        buildingAge: property.BuildingAge,
                        hasParking: property.HasParking,
                        hasElevator: property.HasElevator
                    );
                    property.Price = (decimal)predicted;
                }

                if (property.CategoryId == 0) property.CategoryId = 1;
                if (property.CityId == 0) property.CityId = 1;
                if (property.DistrictId == 0) property.DistrictId = 1;
                if (property.OwnerId == 0)
                {
                    var admin = _db.Users.FirstOrDefault(u => u.Username == "admin");
                    property.OwnerId = admin?.Id ?? 1;
                }
                if (string.IsNullOrWhiteSpace(property.Status)) property.Status = "Active";
                if (property.CreatedAt == default) property.CreatedAt = DateTime.Now;
                if (property.UpdatedAt == default) property.UpdatedAt = DateTime.Now;
                    
                _db.Properties.Add(property);
                _db.SaveChanges();
                
                if (property.Title == "Temp")
                {
                    property.Title = $"#{property.Id}";
                    _db.SaveChanges();
                }
                
                TempData["Success"] = "İlan başarıyla oluşturuldu!";
            }
            catch (Exception ex)
            {
                var errorMsg = ex.Message;
                if (ex.InnerException != null)
                    errorMsg += " " + ex.InnerException.Message;
                TempData["Error"] = $"Hata: {errorMsg}";
            }
            
            return RedirectToAction("Dashboard");
        }

        [HttpGet]
        public IActionResult Search(string q)
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");

            int? id = null; string? region = null;
            if (!string.IsNullOrWhiteSpace(q))
            {
                if (int.TryParse(q, out var parsed)) id = parsed; else region = q;
            }
            var query = _db.Properties.AsQueryable();
            if (id.HasValue)
                query = query.Where(p => p.Id == id.Value);
            if (!string.IsNullOrWhiteSpace(region))
                query = query.Where(p => p.Region != null && p.Region.Contains(region));
            
            var results = query.Take(200).ToList();
            ViewData["Count"] = results.Count;
            ViewData["Query"] = q;
            return View(results);
        }

        [HttpPost]
        public IActionResult Update(Property property)
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");

            try
            {
                var existing = _db.Properties.FirstOrDefault(p => p.Id == property.Id);
                if (existing == null)
                {
                    TempData["Error"] = "İlan bulunamadı!";
                    return RedirectToAction("Dashboard");
                }

                property.Price = NormalizePrice(Request.Form["Price"], property.Price);

                if (string.IsNullOrWhiteSpace(property.Title))
                {
                    existing.Title = $"#{existing.Id}";
                }
                else
                {
                    existing.Title = property.Title;
                }
                existing.Description = string.IsNullOrWhiteSpace(property.Description) ? string.Empty : property.Description;
                existing.Region = string.IsNullOrWhiteSpace(property.Region) ? "MidtownWest" : property.Region;
                existing.Price = property.Price;
                existing.ResidentialUnits = property.ResidentialUnits;
                existing.TotalUnits = property.TotalUnits;
                existing.BinaKategorisi = property.BinaKategorisi;
                existing.VergiSinifi = property.VergiSinifi;
                existing.AreaSqm = property.AreaSqm;
                existing.RoomCount = property.RoomCount;
                existing.BathroomCount = property.BathroomCount;
                existing.FloorNumber = property.FloorNumber;
                existing.BuildingAge = property.BuildingAge;
                existing.HasParking = property.HasParking;
                existing.HasElevator = property.HasElevator;
                existing.Address = property.Address;
                existing.UpdatedAt = DateTime.Now;

                _db.SaveChanges();
                TempData["Success"] = "İlan başarıyla güncellendi!";
            }
            catch (Exception ex)
            {
                var errorMsg = ex.Message;
                if (ex.InnerException != null)
                    errorMsg += " " + ex.InnerException.Message;
                TempData["Error"] = $"Hata: {errorMsg}";
            }
            
            return RedirectToAction("Dashboard");
        }

        [HttpPost]
        public IActionResult Delete(int id)
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");

            try
            {
                var property = _db.Properties.FirstOrDefault(p => p.Id == id);
                if (property != null)
                {
                    _db.Properties.Remove(property);
                    _db.SaveChanges();
                    TempData["Success"] = "İlan başarıyla silindi!";
                }
                else
                {
                    TempData["Error"] = "İlan bulunamadı!";
                }
            }
            catch (Exception ex)
            {
                TempData["Error"] = $"Hata: {ex.Message}";
            }
            
            return RedirectToAction("Dashboard");
        }

        [HttpGet]
        public IActionResult PredictPrice(float residentialUnits, float totalUnits, float age, string buildingClass = "", string taxClass = "", float? areaSqm = null, int? roomCount = null, int? bathroomCount = null, int? floorNumber = null, int? buildingAge = null, bool? hasParking = null, bool? hasElevator = null)
        {
            if (!_pricePredictor.IsModelLoaded)
            {
                return Json(new { error = "Model yüklenemedi" });
            }
            var price = _pricePredictor.Predict(residentialUnits, totalUnits, age, buildingClass, taxClass, areaSqm, roomCount, bathroomCount, floorNumber, buildingAge, hasParking, hasElevator);
            return Json(new { price });
        }
    }
}
