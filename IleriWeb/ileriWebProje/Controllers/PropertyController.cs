using Microsoft.AspNetCore.Mvc;
using ileriWebProje.Data;
using ileriWebProje.Models;

namespace ileriWebProje.Controllers
{
    public class PropertyController : Controller
    {
        ApplicationDbContext _db;

        public PropertyController(ApplicationDbContext db)
        {
            _db = db;
        }

        public IActionResult Index()
        {
            var username = HttpContext.Session.GetString("Username");
            if (string.IsNullOrEmpty(username))
            {
                return RedirectToAction("Login", "Account");
            }
            
            var list = _db.Properties.ToList();
            return View(list);
        }

        public IActionResult Details(int id)
        {
            var username = HttpContext.Session.GetString("Username");
            if (string.IsNullOrEmpty(username))
            {
                return RedirectToAction("Login", "Account");
            }
            
            var prop = _db.Properties.FirstOrDefault(p => p.Id == id);
            if (prop == null) return NotFound();
            HttpContext.Session.SetString("LastViewedProperty", prop.Title);
            HttpContext.Session.SetString("LastViewedTime", DateTime.Now.ToString("g"));
            return View(prop);
        }

        public IActionResult Search(string q)
        {
            var username = HttpContext.Session.GetString("Username");
            if (string.IsNullOrEmpty(username))
            {
                return RedirectToAction("Login", "Account");
            }
            
            ViewData["LastViewed"] = HttpContext.Session.GetString("LastViewedProperty");
            ViewData["LastViewedTime"] = HttpContext.Session.GetString("LastViewedTime");
            ViewData["Query"] = q;
            
            if (string.IsNullOrEmpty(q))
            {
                return View(_db.Properties.ToList());
            }
            
            if (int.TryParse(q, out var id))
            {
                var prop = _db.Properties.FirstOrDefault(p => p.Id == id);
                if (prop != null)
                    return View(new List<Property> { prop });
                return View(new List<Property>());
            }
            
            var results = _db.Properties.Where(p => p.Region != null && p.Region.Contains(q)).ToList();
            return View(results);
        }
    }
}
