<template>
  <div class="home">
    <h1>Hoş Geldiniz</h1>
    <p>Modern ve güçlü servis odaklı mimari ile geliştirilmiş emlak yönetim sistemi.</p>
    
    <div class="features">
      <div class="feature-card">
        <h3>🌐 REST API</h3>
        <p>Modern RESTful API servisleri</p>
      </div>
      <div class="feature-card">
        <h3>🧼 SOAP</h3>
        <p>Enterprise entegrasyon</p>
      </div>
      <div class="feature-card">
        <h3>⚡ gRPC</h3>
        <p>Yüksek performanslı iletişim</p>
      </div>
      <div class="feature-card">
        <h3>🗄️ PostgreSQL</h3>
        <p>Güçlü veritabanı yönetimi</p>
      </div>
    </div>

    <div class="stats">
      <h2>İstatistikler</h2>
      <div class="stat-cards">
        <div class="stat-card">
          <h4>{{ stats.totalProperties }}</h4>
          <p>Toplam İlan</p>
        </div>
        <div class="stat-card">
          <h4>{{ stats.activeProperties }}</h4>
          <p>Aktif İlan</p>
        </div>
        <div class="stat-card">
          <h4>{{ stats.cities }}</h4>
          <p>Şehir</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import axios from 'axios'

export default {
  name: 'Home',
  setup() {
    const stats = ref({
      totalProperties: 0,
      activeProperties: 0,
      cities: 0
    })

    onMounted(async () => {
      try {
        const response = await axios.get('/api/properties/statistics/summary')
        if (response.data.cityStats) {
          stats.value.cities = response.data.cityStats.length
        }
      } catch (error) {
        console.error('Failed to load stats:', error)
      }
    })

    return { stats }
  }
}
</script>

<style scoped>
.home {
  text-align: center;
}

.features {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 2rem;
  margin: 3rem 0;
}

.feature-card {
  background: #f5f5f5;
  padding: 2rem;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

.stats {
  margin-top: 4rem;
}

.stat-cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
  gap: 1.5rem;
  margin-top: 2rem;
}

.stat-card {
  background: #3498db;
  color: white;
  padding: 2rem;
  border-radius: 8px;
}

.stat-card h4 {
  font-size: 2.5rem;
  margin: 0;
}

.stat-card p {
  margin: 0.5rem 0 0 0;
}
</style>
