<script setup lang="ts">
import { RouterLink, RouterView } from 'vue-router'
import HelloWorld from './components/FrontPage.vue'
import '@/assets/styles/shared.css'
</script>

<template>
  <div class="app-container">
    <header>
      <img
        alt="Praelexis logo"
        class="logo"
        src="@/assets/praelexis-logo.png"
        width="248"
        height="251"
      />

      <div class="wrapper">
        <HelloWorld msg="Prae"><span class="orange">Nexus</span></HelloWorld>

        <nav>
          <div class="nav-links">
            <RouterLink to="/">Home</RouterLink>
            <RouterLink to="/about">About</RouterLink>
            <RouterLink to="/craftspeople">Craftspeople</RouterLink>
            <RouterLink to="/teams">Teams</RouterLink>
            <RouterLink to="/clients">Clients</RouterLink>
            <RouterLink to="/projects">Projects</RouterLink>
            <RouterLink to="/metadata">Metadata</RouterLink>
            <RouterLink to="/support">Support</RouterLink>
          </div>
        </nav>
      </div>
    </header>

    <main class="main-content view-container">
      <RouterView />
    </main>
  </div>
</template>

<style scoped>
.app-container {
  display: flex;
  position: relative;
}

header {
  line-height: 1.5;
  width: 280px;
  padding: 2rem;
  border-right: 1px solid var(--color-border);
  position: fixed;
  left: 0;
  top: 0;
  display: flex;
  flex-direction: column;
  background: var(--color-background);
  z-index: 10;
}

.main-content {
  width: 100%;
  padding: 2rem;
  margin-left: calc(clamp(180px, 20vw, 280px) + 2rem);
  display: flex;
  flex-direction: column;
  align-items: flex-start;
}

.main-content > * {
  width: 100%;
  max-width: none;
}

.logo {
  display: block;
  margin: 0 0 2rem 0;
  max-width: 100%;
  height: auto;
  max-height: 15vh;
  object-fit: contain;
}

.wrapper {
  display: flex;
  flex-direction: column;
  flex: 1;
  justify-content: space-between;
}

nav {
  width: 100%;
  margin-top: auto;
}

.nav-links {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

nav a {
  display: block;
  padding: 0.75rem 1rem;
  text-decoration: none;
  color: var(--color-text);
  border-radius: 6px;
  transition: all 0.3s ease;
  font-size: 0.95rem;
  border: none;
}

nav a:hover {
  background-color: var(--color-background-soft);
  transform: translateX(4px);
}

nav a.router-link-exact-active {
  background-color: var(--color-background-soft);
  color: var(--color-heading);
  font-weight: 500;
}

@media (min-width: 1024px) {
  header {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
  }

  .logo {
    margin: 0 0 2rem 0;
  }

  header .wrapper {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    width: 100%;
  }

  nav {
    width: 100%;
  }
}

@media (max-width: 1600px) {
  .main-content {
    padding: 2rem;
  }
}

@media (max-width: 1200px) {
  .main-content {
    padding: 2rem;
  }
}

@media (max-width: 768px) {
  .app-container {
    flex-direction: column;
  }

  header {
    position: relative;
    width: 100%;
    border-right: none;
    border-bottom: 1px solid var(--color-border);
  }

  .main-content {
    width: 100%;
    margin-left: 0;
    padding: 1.5rem;
  }

  .logo {
    max-height: 10vh;
  }

  .wrapper {
    justify-content: flex-start;
  }

  nav {
    margin-top: 2rem;
  }

  .nav-links {
    flex-direction: row;
    flex-wrap: wrap;
    justify-content: center;
  }

  nav a {
    padding: 0.5rem 0.75rem;
    font-size: 0.9rem;
  }
}
</style>
