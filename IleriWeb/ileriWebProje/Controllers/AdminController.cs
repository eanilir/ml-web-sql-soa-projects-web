using Microsoft.AspNetCore.Mvc;
using ileriWebProje.Data;
using ileriWebProje.Models;

namespace ileriWebProje.Controllers
{
    public class AdminController : Controller
    {
        ApplicationDbContext _db;

        public AdminController(ApplicationDbContext db)
        {
            _db = db;
        }

        public IActionResult Dashboard()
        {
            var role = HttpContext.Session.GetString("Role");
            if (role != "Admin")
                return RedirectToAction("Login", "Account");

            ViewBag.Role = role;
            var all = _db.Properties.ToList();
            var enPahali = all.OrderByDescending(p => p.Price).FirstOrDefault();
            
            ViewBag.Toplam = all.Count;
            ViewBag.EnPahaliBolge = enPahali?.Region ?? "-";
            ViewBag.OrtalamaFiyat = all.Count > 0 ? all.Average(p => p.Price) : 0;
            ViewBag.AllProperties = all;
            
            return View();
        }
    }
}
