# Servis Odaklı Mimari (SOA) - 6 Katmanlı Tasarım

## Proje Yapısı

Bu proje 6 katmanlı SOA mimarisi ile tasarlanmıştır:

### 1. **Presentation Layer (Sunum Katmanı)**
   - Vue.js ile geliştirilmiş modern web arayüzü
   - Responsive tasarım
   - Konum: `frontend/`

### 2. **API Gateway Layer**
   - Tüm servislere tek giriş noktası
   - Authentication ve Authorization
   - Rate limiting ve caching
   - Konum: `api-gateway/`

### 3. **Business Service Layer (İş Mantığı Servisleri)**
   - Property Service (Emlak İşlemleri)
   - User Service (Kullanıcı İşlemleri)
   - Appointment Service (Randevu İşlemleri)
   - Konum: `services/`

### 4. **Data Service Layer (Veri Servisleri)**
   - PostgreSQL veritabanı erişimi
   - ORM (Sequelize) kullanımı
   - Konum: `services/data-service/`

### 5. **Integration Layer (Entegrasyon Katmanı)**
   - SOAP servisi
   - gRPC servisi
   - Harici API entegrasyonları
   - Konum: `integration/`

### 6. **Infrastructure Layer (Altyapı Katmanı)**
   - Logging
   - Monitoring
   - Configuration
   - Konum: `infrastructure/`

## Teknolojiler

- **Node.js** v18+
- **Express.js** - REST API
- **Vue.js 3** - Frontend
- **gRPC** - Mikroservis iletişimi
- **SOAP** - Legacy sistem entegrasyonu
- **PostgreSQL** - Veritabanı
- **Redis** - Caching
- **Docker** - Containerization

## Kurulum

### 1. Tüm bağımlılıkları yükle
```bash
cd api-gateway && npm install
cd ../services/property-service && npm install
cd ../user-service && npm install
cd ../appointment-service && npm install
cd ../../integration/soap-service && npm install
cd ../grpc-service && npm install
cd ../../frontend && npm install
```

### 2. Environment dosyalarını ayarla
Her servis için `.env` dosyası oluşturun (`.env.example` dosyalarını kullanın)

### 3. Servisleri başlat
```bash
# API Gateway
cd api-gateway && npm start

# Business Services
cd services/property-service && npm start
cd services/user-service && npm start
cd services/appointment-service && npm start

# Integration Services
cd integration/soap-service && npm start
cd integration/grpc-service && npm start

# Frontend
cd frontend && npm run dev
```

### Docker ile Çalıştırma
```bash
docker-compose up -d
```

## API Endpoints

### REST API (Port: 3000)
- `GET /api/properties` - Tüm emlakları listele
- `GET /api/properties/:id` - Emlak detayı
- `POST /api/properties` - Yeni emlak ekle
- `PUT /api/properties/:id` - Emlak güncelle
- `DELETE /api/properties/:id` - Emlak sil

### SOAP Service (Port: 8001)
- WSDL: `http://localhost:8001/soap/property?wsdl`
- Operations: getProperty, createProperty, updateProperty

### gRPC Service (Port: 50051)
- PropertyService
- UserService
- AppointmentService

## Harici API Kullanımı
- **OpenWeatherMap API** - Konum bazlı hava durumu
- **Google Maps API** - Harita ve konum servisleri (opsiyonel)

## Lisans
MIT
