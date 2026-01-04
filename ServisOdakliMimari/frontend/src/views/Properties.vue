<template>
  <div class="properties">
    <h1>Emlak İlanları</h1>
    
    <div class="search-bar">
      <input 
        v-model="searchQuery" 
        @input="handleSearch"
        placeholder="İlan ara..." 
        type="text"
      />
    </div>

    <div v-if="loading" class="loading">Yükleniyor...</div>
    
    <div v-else-if="error" class="error">{{ error }}</div>
    
    <div v-else class="property-grid">
      <div v-for="property in properties" :key="property.property_id" class="property-card">
        <h3>{{ property.title }}</h3>
        <p class="price">{{ formatPrice(property.price) }} TL</p>
        <p>{{ property.room_count }}+1 • {{ property.area_sqm }} m²</p>
        <p class="status">{{ property.status }}</p>
        <button @click="viewDetails(property.property_id)">Detayları Gör</button>
      </div>
    </div>

    <div v-if="!loading && properties.length === 0" class="no-results">
      İlan bulunamadı.
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import axios from 'axios'

export default {
  name: 'Properties',
  setup() {
    const properties = ref([])
    const loading = ref(true)
    const error = ref(null)
    const searchQuery = ref('')

    const loadProperties = async () => {
      try {
        loading.value = true
        const response = await axios.get('/api/properties', {
          params: { status: 'Active', limit: 20 }
        })
        properties.value = response.data.data || []
      } catch (err) {
        error.value = 'İlanlar yüklenirken bir hata oluştu'
        console.error(err)
      } finally {
        loading.value = false
      }
    }

    const handleSearch = async () => {
      if (searchQuery.value.trim()) {
        try {
          const response = await axios.get('/api/properties/search', {
            params: { q: searchQuery.value }
          })
          properties.value = response.data || []
        } catch (err) {
          console.error('Search error:', err)
        }
      } else {
        loadProperties()
      }
    }

    const formatPrice = (price) => {
      return new Intl.NumberFormat('tr-TR').format(price)
    }

    const viewDetails = (id) => {
      alert(`İlan detayları: ${id}`)
    }

    onMounted(() => {
      loadProperties()
    })

    return {
      properties,
      loading,
      error,
      searchQuery,
      handleSearch,
      formatPrice,
      viewDetails
    }
  }
}
</script>

<style scoped>
.properties {
  max-width: 1200px;
  margin: 0 auto;
}

.search-bar {
  margin: 2rem 0;
}

.search-bar input {
  width: 100%;
  padding: 1rem;
  font-size: 1rem;
  border: 2px solid #ddd;
  border-radius: 8px;
}

.property-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 2rem;
}

.property-card {
  background: white;
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 1.5rem;
  box-shadow: 0 2px 8px rgba(0,0,0,0.1);
  transition: transform 0.2s;
}

.property-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 4px 12px rgba(0,0,0,0.15);
}

.property-card h3 {
  margin: 0 0 1rem 0;
  color: #2c3e50;
}

.price {
  font-size: 1.5rem;
  font-weight: bold;
  color: #3498db;
  margin: 0.5rem 0;
}

.status {
  display: inline-block;
  padding: 0.25rem 0.75rem;
  background: #2ecc71;
  color: white;
  border-radius: 4px;
  font-size: 0.875rem;
  margin: 0.5rem 0;
}

button {
  width: 100%;
  padding: 0.75rem;
  background: #3498db;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 1rem;
  margin-top: 1rem;
}

button:hover {
  background: #2980b9;
}

.loading,
.error,
.no-results {
  text-align: center;
  padding: 2rem;
  font-size: 1.1rem;
}

.error {
  color: #e74c3c;
}
</style>
