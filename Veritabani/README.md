# Veritabanı Tasarımı - MySQL

## Proje Hakkında
Bu proje, emlak yönetim sistemi için MySQL veritabanı tasarımını içermektedir.
CSV'deki MidtownWest bölgesi verilerine uygun olarak tasarlanmıştır.

## Özellikler
- 6+ Varlık (Entity) kullanımı
- Normalizasyon ve ilişkisel model
- Veri bütünlüğü için constraint'ler
- Index stratejileri ile performans optimizasyonu
- 5+ View
- 2+ Stored Procedure
- 2+ User-Defined Function
- Yetkilendirme ve maskeleme operasyonları

## Varlıklar (Entities)
1. **Users** - Kullanıcı bilgileri
2. **Properties** - Emlak ilanları (CSV'deki MidtownWest verileri)
3. **Categories** - Emlak kategorileri (Residential, Commercial, Mixed Use)
4. **Cities** - Şehir bilgileri (New York)
5. **Districts** - İlçe bilgileri (MidtownWest)
6. **Appointments** - Randevu talepleri

## Kurulum
1. MySQL 8.0+ kurulumu yapın
2. `schema.sql` dosyasını çalıştırın
3. `stored_procedures.sql` dosyasını çalıştırın
4. `views.sql` dosyasını çalıştırın
5. `functions.sql` dosyasını çalıştırın
6. `security.sql` dosyasını çalıştırın
7. `sample_data.sql` dosyasını çalıştırın (isteğe bağlı)

## Bağlantı Bilgileri
```
Host: localhost
Port: 3306
Database: RealEstateDB
Username: root
Password: your_password
```

## CSV Verileri
Gerçek veriler `ML/MidtownWest/MidtownWest/dosya_encoded_final_winsorized.csv` dosyasından yüklenir.
Bu CSV'de MidtownWest bölgesi için emlak verileri bulunmaktadır.
