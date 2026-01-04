using ileriWebProje.Data;
using ileriWebProje.Models;
using ileriWebProje.Services.ML;
using Microsoft.EntityFrameworkCore;
using System.Globalization;
using Pomelo.EntityFrameworkCore.MySql.Infrastructure;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllersWithViews();

var mysqlConnection = builder.Configuration.GetConnectionString("MySqlConnection") ?? "Server=localhost;Port=3306;Database=RealEstateDB;Uid=root;Pwd=;";

builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseMySql(mysqlConnection, new MySqlServerVersion(new Version(8, 0, 21))));

builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession();

builder.Services.AddSingleton<PricePredictor>(sp =>
{
    var logger = sp.GetRequiredService<ILogger<PricePredictor>>();
    var csvPath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "..", "ML", "MidtownWest", "MidtownWest", "dosya_encoded_final_winsorized.csv");
    if (!File.Exists(csvPath))
    {
        csvPath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "ML", "MidtownWest", "MidtownWest", "dosya_encoded_final_winsorized.csv");
    }
    var predictor = new PricePredictor(logger);
    predictor.BuildAndTrain(csvPath);
    return predictor;
});


var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseSession();

app.UseAuthorization();

app.MapStaticAssets();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}")
    .WithStaticAssets();

using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    db.Database.EnsureCreated();

    if (!db.Users.Any())
    {
        db.Users.Add(new User 
        { 
            Username = "admin", 
            PasswordHash = "123", 
            Role = "Admin", 
            Email = "admin@test.com", 
            FullName = "Admin User" 
        });
        db.Users.Add(new User 
        { 
            Username = "user", 
            PasswordHash = "123", 
            Role = "User", 
            Email = "user@test.com", 
            FullName = "Normal User" 
        });
    }

    var csvPath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "..", "ML", "MidtownWest", "MidtownWest", "dosya_encoded_final_winsorized.csv");
    if (!File.Exists(csvPath))
    {
        csvPath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "ML", "MidtownWest", "MidtownWest", "dosya_encoded_final_winsorized.csv");
    }
    if (File.Exists(csvPath) && db.Properties.Count() < 100)
    {
        db.Properties.RemoveRange(db.Properties);
        db.SaveChanges();
        
        var ownerId = db.Users.FirstOrDefault(u => u.Username == "admin")?.Id ?? 1;
        var lines = File.ReadAllLines(csvPath);
        var random = new Random();
        var propertiesList = new List<Property>();
        
        for (int i = 1; i < lines.Length; i++)
        {
            var parts = lines[i].Split(',');
            if (parts.Length < 20) continue;
            
            var residentialUnits = float.TryParse(parts[0], NumberStyles.Float, CultureInfo.InvariantCulture, out var ru) ? ru : 0f;
            var totalUnits = float.TryParse(parts[1], NumberStyles.Float, CultureInfo.InvariantCulture, out var tu) ? tu : 0f;
            var age = float.TryParse(parts[5], NumberStyles.Float, CultureInfo.InvariantCulture, out var ag) ? ag : 0f;
            var priceW = decimal.TryParse(parts[^1], NumberStyles.Float, CultureInfo.InvariantCulture, out var pw) ? pw : 0m;
            
            string buildingClass = "";
            if (parts[6] == "1") buildingClass = "D4";
            else if (parts[7] == "1") buildingClass = "H3";
            else if (parts[9] == "1") buildingClass = "R4";
            else if (parts[10] == "1") buildingClass = "RH";
            else buildingClass = "Other";
            
            string taxClass = "";
            if (parts[16] == "1") taxClass = "0";
            else if (parts[17] == "1") taxClass = "4";
            else taxClass = "Other";
            
            propertiesList.Add(new Property
            {
                Title = "Temp",
                Region = "MidtownWest",
                Description = "Property in MidtownWest area",
                Price = priceW,
                AreaSqm = 50 + random.Next(200),
                RoomCount = (int)residentialUnits > 0 ? (int)residentialUnits : random.Next(1, 5),
                BathroomCount = random.Next(1, 3),
                FloorNumber = random.Next(1, 10),
                BuildingAge = (int)age,
                HasParking = random.Next(2) == 1,
                HasElevator = random.Next(2) == 1,
                ResidentialUnits = residentialUnits,
                TotalUnits = totalUnits,
                BinaKategorisi = buildingClass,
                VergiSinifi = taxClass,
                Status = "Active",
                CategoryId = 1,
                CityId = 1,
                DistrictId = 1,
                OwnerId = ownerId,
                Address = "MidtownWest, New York",
                CreatedAt = DateTime.Now,
                UpdatedAt = DateTime.Now
            });
        }
        
        db.Properties.AddRange(propertiesList);
        db.SaveChanges();
        
        foreach (var prop in db.Properties.Where(p => p.Title == "Temp"))
        {
            prop.Title = $"#{prop.Id}";
        }
        
        db.SaveChanges();
        Console.WriteLine($"{propertiesList.Count} ilan veritabanına eklendi!");
    }

    var allProperties = db.Properties.ToList();
    foreach (var prop in allProperties)
    {
        if (string.IsNullOrWhiteSpace(prop.Title) || prop.Title == "MidtownWest Property" || prop.Title == "Temp" || !prop.Title.StartsWith("#"))
        {
            prop.Title = $"#{prop.Id}";
        }
    }
    db.SaveChanges();

    db.SaveChanges();
}

app.Run();
