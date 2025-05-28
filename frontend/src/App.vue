<!-- App.vue -->
<script setup lang="ts">
import { RouterLink, RouterView } from 'vue-router'
import HelloWorld from './components/FrontPage.vue'
import '@/assets/styles/shared.css'
import { computed, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { authService } from '@/services/AuthenticationService'

const route = useRoute()
const router = useRouter()
const isAuthenticated = computed(() => authService.isUserAuthenticated())
const requiresAuth = computed(() => route.meta.requiresAuth !== false)
const showHeader = computed(() => isAuthenticated.value && requiresAuth.value)
const currentUser = computed(() => authService.getCurrentUser())

// Add a computed property to check if we're on an auth page
const isAuthPage = computed(() => route.path === '/login' || route.path === '/register')

// Watch for authentication changes when on auth pages
watch(isAuthenticated, (newValue) => {
  if (newValue && isAuthPage.value) {
    router.push('/home')
  }
})

const handleLogout = () => {
  authService.logout()
  router.push('/login')
}

const handleSettings = () => {
  router.push('/settings')
}

const handleStats = () => {
  router.push('/stats')
}
</script>

<template>
  <!-- Only show the authenticated layout if user is authenticated AND not on auth pages -->
  <div v-if="isAuthenticated && !isAuthPage" class="app-container">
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
            <RouterLink to="/home" class="link">Home</RouterLink>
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
      <div v-if="showHeader" class="user-info-bar">
        <span class="user-name">{{ currentUser?.email }}</span>
        <button class="icon-button settings-button" @click="handleSettings">
          <svg
            xmlns="http://www.w3.org/2000/svg"
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <path
              d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"
            />
            <circle cx="12" cy="12" r="3" />
          </svg>
        </button>
        <button class="icon-button stats-button" @click="handleStats">
          <svg
            xmlns="http://www.w3.org/2000/svg"
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <path d="M3 3v18h18" />
            <path d="M18.7 8l-5.1 5.2-2.8-2.7L7 14.3" />
          </svg>
        </button>
        <button class="logout-button" @click="handleLogout">Logout</button>
      </div>
      <RouterView />
    </main>
  </div>
  <!-- For non-authenticated users OR when on auth pages -->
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
  position: relative;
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

  .user-info-bar {
    position: fixed;
    top: var(--spacing-md);
    right: var(--spacing-md);
    justify-content: flex-end;
    width: auto;
    margin-bottom: 0;
    background: var(--color-background-soft);
    padding: var(--spacing-xs) var(--spacing-md);
    max-width: calc(100vw - var(--spacing-lg));
    min-width: 0;
    z-index: 30;
  }

  .user-name {
    font-size: var(--font-size-sm);
    max-width: 120px;
  }

  .logout-button {
    padding: var(--spacing-xs) var(--spacing-sm);
  }
}

@media (max-width: 480px) {
  .user-info-bar {
    padding: var(--spacing-xs) var(--spacing-sm);
    gap: var(--spacing-sm);
  }

  .user-name {
    max-width: 80px;
  }

  .icon-button {
    padding: var(--spacing-xs);
  }

  .logout-button {
    padding: var(--spacing-xs) var(--spacing-sm);
    font-size: var(--font-size-xs);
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

.user-info-bar {
  position: fixed;
  top: var(--spacing-md);
  right: var(--spacing-xl);
  display: flex;
  align-items: center;
  gap: var(--spacing-md);
  z-index: 30;
  background: linear-gradient(
    90deg,
    transparent 0%,
    var(--color-background-soft) 15%,
    var(--color-background-soft) 85%,
    transparent 100%
  );
  padding: var(--spacing-xs) var(--spacing-lg);
  border-radius: var(--radius-xl);
  backdrop-filter: blur(8px);
  border: 1px solid var(--color-border);
  box-shadow: var(--shadow-sm);
  min-width: 280px;
  max-width: min(500px, calc(100vw - var(--spacing-2xl)));
  transition: all var(--transition-base);
  width: fit-content;
}

.user-name {
  color: var(--color-heading);
  font-size: var(--font-size-base);
  font-weight: 300;
  letter-spacing: 0.02em;
  position: relative;
  padding-right: var(--spacing-md);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  flex: 0 1 auto;
  min-width: 0;
  max-width: none;
}

.user-name::after {
  content: '';
  position: absolute;
  right: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 1px;
  height: 60%;
  background: var(--color-border);
  opacity: 0.6;
}

.icon-button {
  background: transparent;
  border: none;
  padding: var(--spacing-xs);
  cursor: pointer;
  color: var(--color-text);
  transition: all var(--transition-base);
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: var(--radius-md);
  opacity: 0.8;
  flex-shrink: 0;
}

.icon-button:hover {
  color: var(--color-orange);
  transform: rotate(15deg);
  opacity: 1;
}

.settings-button {
  margin-right: 0;
}

.stats-button {
  margin-right: 0;
}

.stats-button:hover {
  color: var(--color-blue);
  transform: translateY(-2px);
}

.logout-button {
  padding: var(--spacing-xs) var(--spacing-md);
  background: transparent;
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  color: var(--color-text);
  cursor: pointer;
  transition: all var(--transition-base);
  font-size: var(--font-size-sm);
  font-weight: 300;
  letter-spacing: 0.02em;
  opacity: 0.8;
  flex-shrink: 0;
  white-space: nowrap;
}

.logout-button:hover {
  background-color: var(--color-background-mute);
  transform: translateY(-1px);
  border-color: var(--color-orange);
  color: var(--color-orange);
  opacity: 1;
}
</style>
