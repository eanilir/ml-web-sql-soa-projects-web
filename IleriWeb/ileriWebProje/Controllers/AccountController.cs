using Microsoft.AspNetCore.Mvc;
using ileriWebProje.Data;
using ileriWebProje.Models;

namespace ileriWebProje.Controllers
{
    public class AccountController : Controller
    {
        ApplicationDbContext _db;

        public AccountController(ApplicationDbContext db)
        {
            _db = db;
        }

        public IActionResult Login()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Login(string username, string password)
        {
            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                ViewBag.Error = "Kullanıcı adı ve şifre gerekli";
                return View();
            }

            var user = _db.Users.FirstOrDefault(u => u.Username == username);
            if (user == null || user.PasswordHash != password)
            {
                ViewBag.Error = "Geçersiz kullanıcı adı veya şifre";
                return View();
            }

            HttpContext.Session.SetString("Username", user.Username);
            HttpContext.Session.SetString("Role", user.Role);
            HttpContext.Session.SetInt32("UserId", user.Id);

            return RedirectToAction("Index", "Home");
        }

        public IActionResult Logout()
        {
            HttpContext.Session.Clear();
            return RedirectToAction("Login");
        }
    }
}
