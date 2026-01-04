<template>
  <div id="app">
    <header>
      <nav>
        <h1>🏠 Emlak Yönetim Sistemi</h1>
        <ul>
          <li><router-link to="/">Ana Sayfa</router-link></li>
          <li><router-link to="/properties">İlanlar</router-link></li>
          <li><router-link to="/about">Hakkında</router-link></li>
        </ul>
      </nav>
    </header>

    <main>
      <router-view />
    </main>

    <footer>
      <p>&copy; 2024 Emlak Yönetim Sistemi - SOA Projesi</p>
      <p>
        <small>
          REST API | SOAP | gRPC | PostgreSQL | Node.js | Vue.js
        </small>
      </p>
    </footer>
  </div>
</template>

<script>
export default {
  name: 'App'
}
</script>

<style scoped>
#app {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

header {
  background-color: #2c3e50;
  color: white;
  padding: 1rem 2rem;
}

nav {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

nav h1 {
  margin: 0;
  font-size: 1.5rem;
}

nav ul {
  list-style: none;
  display: flex;
  gap: 2rem;
  margin: 0;
  padding: 0;
}

nav a {
  color: white;
  text-decoration: none;
  font-weight: 500;
}

nav a:hover {
  text-decoration: underline;
}

main {
  flex: 1;
  padding: 2rem;
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

footer {
  background-color: #2c3e50;
  color: white;
  text-align: center;
  padding: 1rem;
  margin-top: auto;
}

footer p {
  margin: 0.5rem 0;
}
</style>
