<template>
  <div class="about">
    <h1>Hakkında</h1>
    
    <section class="architecture">
      <h2>6 Katmanlı SOA Mimarisi</h2>
      <div class="layers">
        <div class="layer">
          <h3>1️⃣ Sunum Katmanı</h3>
          <p>Vue.js ile modern, responsive web arayüzü</p>
        </div>
        <div class="layer">
          <h3>2️⃣ API Gateway</h3>
          <p>Tek giriş noktası, yönlendirme, caching</p>
        </div>
        <div class="layer">
          <h3>3️⃣ İş Mantığı Katmanı</h3>
          <p>Property, User, Appointment servisleri</p>
        </div>
        <div class="layer">
          <h3>4️⃣ Veri Servisi Katmanı</h3>
          <p>PostgreSQL veritabanı erişimi</p>
        </div>
        <div class="layer">
          <h3>5️⃣ Entegrasyon Katmanı</h3>
          <p>SOAP ve gRPC protokolleri</p>
        </div>
        <div class="layer">
          <h3>6️⃣ Altyapı Katmanı</h3>
          <p>Logging, monitoring, configuration</p>
        </div>
      </div>
    </section>

    <section class="technologies">
      <h2>Kullanılan Teknolojiler</h2>
      <ul>
        <li><strong>Frontend:</strong> Vue.js 3, Vite, Axios</li>
        <li><strong>Backend:</strong> Node.js, Express.js</li>
        <li><strong>Database:</strong> PostgreSQL 15</li>
        <li><strong>Protocols:</strong> REST API, SOAP, gRPC</li>
        <li><strong>Caching:</strong> Redis</li>
        <li><strong>External API:</strong> OpenWeatherMap API</li>
        <li><strong>Containerization:</strong> Docker, Docker Compose</li>
      </ul>
    </section>

    <section class="features">
      <h2>Özellikler</h2>
      <ul>
        <li>✅ 8 Varlık (Entity) ile normalize edilmiş veritabanı</li>
        <li>✅ 15+ Constraint (CHECK, FOREIGN KEY, UNIQUE, vb.)</li>
        <li>✅ 8 View, 4 Stored Procedure, 8 Fonksiyon</li>
        <li>✅ Index stratejileri ile performans optimizasyonu</li>
        <li>✅ Row Level Security (RLS)</li>
        <li>✅ Veri maskeleme</li>
        <li>✅ RESTful API</li>
        <li>✅ SOAP Web Service</li>
        <li>✅ gRPC Mikroservis</li>
        <li>✅ External API entegrasyonu</li>
      </ul>
    </section>
  </div>
</template>

<script>
export default {
  name: 'About'
}
</script>

<style scoped>
.about {
  max-width: 1000px;
  margin: 0 auto;
}

section {
  margin: 3rem 0;
  padding: 2rem;
  background: #f8f9fa;
  border-radius: 8px;
}

.layers {
  display: grid;
  gap: 1rem;
  margin-top: 1.5rem;
}

.layer {
  background: white;
  padding: 1.5rem;
  border-left: 4px solid #3498db;
  border-radius: 4px;
}

.layer h3 {
  margin: 0 0 0.5rem 0;
  color: #2c3e50;
}

.layer p {
  margin: 0;
  color: #7f8c8d;
}

.technologies ul,
.features ul {
  list-style: none;
  padding: 0;
}

.technologies li,
.features li {
  padding: 0.75rem 0;
  border-bottom: 1px solid #ecf0f1;
}

.technologies li:last-child,
.features li:last-child {
  border-bottom: none;
}
</style>
