<script setup lang="ts">
import { RouterLink, RouterView } from 'vue-router'
import HelloWorld from './components/FrontPage.vue'
import '@/assets/styles/shared.css'
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import { authService } from '@/services/AuthenticationService'

const route = useRoute()
const isAuthenticated = computed(() => authService.isUserAuthenticated())
const requiresAuth = computed(() => route.meta.requiresAuth !== false)
const showHeader = computed(() => isAuthenticated.value && requiresAuth.value)
</script>

<template>
  <div v-if="isAuthenticated" class="app-container">
    <header v-if="showHeader" class="sidebar">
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
            <RouterLink to="/" class="link">Home</RouterLink>
            <RouterLink to="/about" class="link">About</RouterLink>
            <RouterLink to="/craftspeople" class="link">Craftspeople</RouterLink>
            <RouterLink to="/teams" class="link">Teams</RouterLink>
            <RouterLink to="/clients" class="link">Clients</RouterLink>
            <RouterLink to="/projects" class="link">Projects</RouterLink>
            <RouterLink to="/metadata" class="link">Metadata</RouterLink>
            <RouterLink to="/support" class="link">Support</RouterLink>
          </div>
        </nav>
      </div>
    </header>

    <main :class="['main-content', { 'full-width': !showHeader }]">
      <RouterView />
    </main>
  </div>
  <div v-else>
    <RouterView />
  </div>
</template>

<style scoped>
.app-container {
  display: flex;
  position: relative;
  min-height: 100vh;
}

.sidebar {
  line-height: 1.5;
  width: 280px;
  padding: var(--spacing-xl);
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
  padding: var(--spacing-xl) var(--spacing-2xl);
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
  margin: 0 0 var(--spacing-xl) 0;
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
  gap: var(--spacing-sm);
}

nav a {
  display: block;
  padding: var(--spacing-md) var(--spacing-lg);
  text-decoration: none;
  color: var(--color-text);
  border-radius: var(--radius-md);
  transition: all var(--transition-base);
  font-size: var(--font-size-base);
  border: none;
}

nav a:hover {
  background-color: var(--color-background-soft);
  transform: translateX(var(--spacing-xs));
}

nav a.router-link-exact-active {
  background-color: var(--color-background-soft);
  color: var(--color-heading);
  font-weight: 500;
}

@media (min-width: 1024px) {
  .sidebar {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
  }

  .logo {
    margin: 0 0 var(--spacing-xl) 0;
  }

  .wrapper {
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
    padding: var(--spacing-xl) var(--spacing-xl);
  }

  .main-content > * {
    max-width: min(1200px, calc(100vw - 340px));
  }
}

@media (max-width: 1200px) {
  .main-content {
    padding: var(--spacing-lg) var(--spacing-xl);
  }

  .main-content > * {
    max-width: min(1000px, calc(100vw - 320px));
  }
}

@media (max-width: 768px) {
  .app-container {
    flex-direction: column;
  }

  .sidebar {
    position: relative;
    width: 100%;
    height: auto;
    border-right: none;
    border-bottom: 1px solid var(--color-border);
    padding: var(--spacing-lg);
  }

  .main-content {
    width: 100%;
    margin-left: 0;
    padding: var(--spacing-lg);
  }

  .main-content > * {
    max-width: 100%;
  }

  .logo {
    max-height: 8vh;
    margin: 0 0 var(--spacing-lg) 0;
  }

  .wrapper {
    justify-content: flex-start;
  }

  nav {
    margin-top: var(--spacing-xl);
  }

  .nav-links {
    flex-direction: row;
    flex-wrap: wrap;
    justify-content: center;
  }

  nav a {
    padding: var(--spacing-sm) var(--spacing-md);
    font-size: var(--font-size-sm);
  }
}

.main-content.full-width {
  width: 100vw;
  margin-left: 0;
  padding: var(--spacing-xl);
}

.main-content.full-width > * {
  max-width: min(800px, calc(100vw - var(--spacing-2xl)));
}
</style>
