using Microsoft.AspNetCore.Mvc;
using ileriWebProje.Data;
using ileriWebProje.Models;

namespace ileriWebProje.Controllers
{
    public class HomeController : Controller
    {
        ApplicationDbContext _db;

        public HomeController(ApplicationDbContext db)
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
            
            var list = _db.Properties.OrderByDescending(p => p.UpdatedAt).ToList();
            ViewData["LastUpdate"] = list.Count > 0 ? list[0].UpdatedAt.ToString("g") : "Henüz güncelleme yok";
            return View(list);
        }
    }
}
