# Local Real Estate Analysis

Bu depo, yerel emlak analizi için birkaç bileşenden oluşur:

- **IleriWeb/ileriWebProje**: ASP.NET MVC uygulaması (Property ilanları, kullanıcı yönetimi, ML fiyat tahmini servisi entegrasyonu).
- **ServisOdakliMimari**: Node.js tabanlı mikroservisler, API Gateway ve Vite frontend (Docker compose ile orkestrasyon).
- **ML/MidtownWest**: Fiyat tahmini için veri seti ve ML kodu (büyük CSV dosyaları .gitignore ile hariç tutulur).
- **Veritabani**: SQL şema ve örnek veri dosyaları.

## Kurulum (özet)

### 1) ASP.NET MVC (IleriWeb/ileriWebProje)
- .NET 8+ kurulu olmalı.
- Dizine geçin: `cd IleriWeb/ileriWebProje`
- Gerekirse `appsettings.json` içindeki bağlantı bilgilerini güncelleyin (gizli bilgileri commit etmeyin).
- Çalıştırın: `dotnet restore` ve `dotnet run`

### 2) Mikroservisler ve Frontend (ServisOdakliMimari)
- Docker ve Node 18+ kurulu olmalı.
- Kök dizinden: `cd ServisOdakliMimari`
- Gerekli env dosyalarını `.env` veya ilgili `config/` dosyalarına ekleyin (commit etmeyin).
- Hepsini Docker ile başlatmak için: `docker-compose up --build`
- Tek tek geliştirme için: ilgili servis dizinine geçip `npm install` ve `npm run dev` / `npm start`.

### 3) ML bileşeni (ML/MidtownWest)
- Büyük CSV dosyaları repo dışı tutulur; gerekli ise `README.md` içindeki talimatlara göre temin edin veya örnek veri ile çalışın.
- Model eğitimi/denemeleri için Python ortamını `requirements.txt` veya `environment` talimatlarına göre kurun.

### 4) Veritabanı (Veritabani)
- `schema.sql` ile şemayı oluşturun, `sample_data.sql` ile örnek veriyi yükleyin.
- Bağlantı dizgilerini uygulamalara uygun şekilde verin (gizli bilgileri paylaşmayın).

## Yayınlama / GitHub
1. (Opsiyonel) Kök klasörü `Local-Real-Estate-Analysis` olarak yeniden adlandırın.
2. Git başlatın ve ilk commit: `git init && git add . && git commit -m "Initial commit"`
3. GitHub’da **public** bir depo açın: `Local-Real-Estate-Analysis`.
4. Uzak ekleyip itin:
   - `git remote add origin https://github.com/<kullanici-adiniz>/Local-Real-Estate-Analysis.git`
   - `git branch -M main`
   - `git push -u origin main`

## Güvenlik ve veri notları
- `appsettings.*.json`, `.env` ve diğer gizli dosyaları commit etmeyin (/.gitignore eklendi).
- Büyük veri dosyalarını (özellikle ML CSV’leri) commit etmeyin; gerekirse Git LFS veya harici indirme bağlantısı kullanın.

## Dizin Özeti
- `IleriWeb/` : ASP.NET MVC uygulaması
- `ServisOdakliMimari/` : Mikroservisler + API Gateway + Vite frontend
- `ML/` : Veri ve ML kodu
- `Veritabani/` : SQL şema ve veri dosyaları
