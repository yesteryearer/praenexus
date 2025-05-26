<script setup lang="ts">
import { RouterLink, RouterView } from 'vue-router'
import HelloWorld from './components/FrontPage.vue'
import '@/assets/styles/shared.css'
import { computed } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()
const isAuthenticated = computed(() => localStorage.getItem('isAuthenticated') === 'true')
const showHeader = computed(() => isAuthenticated.value && route.path !== '/login')
</script>

<template>
  <div class="app-container">
    <header v-if="showHeader">
      <img
        alt="Praelexis logo"
        class="logo"
        src="@/assets/praelexis-logo.png"
        width="248"
        height="251"
      />

      <div class="wrapper">
        <HelloWorld msg="Prae"><span class="orange">nexus</span></HelloWorld>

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

    <main :class="['main-content', { 'full-width': !showHeader }]">
      <RouterView />
    </main>
  </div>
</template>

<style scoped>
.app-container {
  display: flex;
  position: relative;
  min-height: 100vh;
}

header {
  line-height: 1.5;
  width: 280px;
  padding: 1.5rem;
  border-right: 1px solid var(--color-border);
  position: fixed;
  left: 0;
  top: 0;
  height: 100vh;
  display: flex;
  flex-direction: column;
  background: var(--color-background);
  z-index: 10;
}

.main-content {
  width: calc(100vw - 280px);
  padding: 2rem 4rem;
  margin-left: 280px;
  display: flex;
  flex-direction: column;
  align-items: center;
  min-height: 100vh;
  max-width: none;
}

.main-content > * {
  width: 100%;
  max-width: min(1400px, calc(100vw - 360px));
}

.logo {
  display: block;
  margin: 0 0 1.5rem 0;
  max-width: 100%;
  height: auto;
  max-height: 12vh;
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
    margin: 0 0 1.5rem 0;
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
    padding: 2rem 3rem;
  }

  .main-content > * {
    max-width: min(1200px, calc(100vw - 340px));
  }
}

@media (max-width: 1200px) {
  .main-content {
    padding: 1.5rem 2rem;
  }

  .main-content > * {
    max-width: min(1000px, calc(100vw - 320px));
  }
}

@media (max-width: 768px) {
  .app-container {
    flex-direction: column;
  }

  header {
    position: relative;
    width: 100%;
    height: auto;
    border-right: none;
    border-bottom: 1px solid var(--color-border);
    padding: 1rem;
  }

  .main-content {
    width: 100%;
    margin-left: 0;
    padding: 1rem;
  }

  .main-content > * {
    max-width: 100%;
  }

  .logo {
    max-height: 8vh;
    margin: 0 0 1rem 0;
  }

  .wrapper {
    justify-content: flex-start;
  }

  nav {
    margin-top: 1.5rem;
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

.main-content.full-width {
  width: 100vw;
  margin-left: 0;
  padding: 2rem;
}

.main-content.full-width > * {
  max-width: min(800px, calc(100vw - 4rem));
}
</style>
