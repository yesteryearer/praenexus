<template>
  <div class="auth-container">
    <div class="auth-content">
      <div class="logo-container">
        <img
          alt="Praelexis logo"
          class="logo"
          src="@/assets/praelexis-logo.png"
          width="248"
          height="251"
        />
        <h1 class="heading-1">Prae<span class="orange">nexus</span></h1>
      </div>

      <div class="auth-card card">
        <div class="form-toggle">
          <button :class="['btn', { 'btn-primary': !isRegister }]" @click="isRegister = false">
            Sign in
          </button>
          <button :class="['btn', { 'btn-primary': isRegister }]" @click="isRegister = true">
            Register
          </button>
        </div>

        <h2 class="heading-2">
          {{ isRegister ? 'Create an account' : 'Sign in to your account' }}
        </h2>

        <form @submit.prevent="handleSubmit" class="login-form">
          <div class="form-group">
            <label for="email" class="form-label">Email address</label>
            <input
              id="email"
              v-model="email"
              name="email"
              type="email"
              required
              class="form-input"
              placeholder="Enter your email"
            />
          </div>
          <div class="form-group">
            <label for="password" class="form-label">Password</label>
            <input
              id="password"
              v-model="password"
              name="password"
              type="password"
              required
              class="form-input"
              placeholder="Enter your password"
            />
          </div>
          <div v-if="isRegister" class="form-group">
            <label for="confirmPassword" class="form-label">Confirm Password</label>
            <input
              id="confirmPassword"
              v-model="confirmPassword"
              name="confirmPassword"
              type="password"
              required
              class="form-input"
              placeholder="Confirm your password"
            />
          </div>
          <button type="submit" class="btn btn-primary">
            {{ isRegister ? 'Create Account' : 'Sign in' }}
          </button>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const email = ref('')
const password = ref('')
const confirmPassword = ref('')
const isRegister = ref(false)

const handleSubmit = async () => {
  try {
    if (isRegister.value) {
      if (password.value !== confirmPassword.value) {
        alert('Passwords do not match')
        return
      }
    }
    localStorage.setItem('isAuthenticated', 'true')
    router.push('/')
  } catch (error) {
    console.error('Authentication failed:', error)
  }
}
</script>

<style scoped>
.auth-container {
  height: 100vh;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
  padding: var(--spacing-md);
  overflow: hidden;
  position: fixed;
  top: 0;
  left: 0;
}

.auth-content {
  width: 100%;
  max-width: 420px;
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xl);
  transform: scale(calc(100vh / 900));
  transform-origin: center;
}

.logo-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--spacing-sm);
}

.logo {
  width: clamp(60px, 12vh, 100px);
  height: auto;
}

.orange {
  color: var(--color-orange);
}

.auth-card {
  padding: var(--spacing-xl);
}

.form-toggle {
  display: flex;
  gap: var(--spacing-md);
  margin-bottom: var(--spacing-xl);
}

.login-form {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-md);
}

.form-group {
  margin-bottom: var(--spacing-md);
}

@media (max-height: 700px) {
  .auth-content {
    gap: var(--spacing-md);
  }

  .logo {
    width: 50px;
  }

  .auth-card {
    padding: var(--spacing-lg);
  }

  .form-toggle {
    margin-bottom: var(--spacing-lg);
  }

  .login-form {
    gap: var(--spacing-sm);
  }
}
</style>
