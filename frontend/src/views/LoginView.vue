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
        <h1 class="heading-1"><span class="blue">Prae</span><span class="orange">nexus</span></h1>
      </div>

      <div class="auth-card card">
        <div class="form-toggle">
          <button class="btn" @click="isRegister = false">Sign in</button>
          <button class="btn" @click="isRegister = true">Register</button>
        </div>

        <h2 class="heading-2">
          {{ isRegister ? 'Join the Assembly' : 'Enter the Agora' }}
        </h2>

        <form @submit.prevent="handleSubmit" class="login-form">
          <div v-if="error" class="error-message">
            {{ error }}
          </div>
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
              :disabled="isLoading"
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
              :disabled="isLoading"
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
              :disabled="isLoading"
            />
          </div>
          <div class="submit-container">
            <button type="submit" class="btn" :disabled="isLoading">
              {{ isLoading ? 'Processing...' : isRegister ? 'Create Account' : 'Sign in' }}
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { authService } from '@/services/AuthenticationService'

const router = useRouter()
const email = ref('')
const password = ref('')
const confirmPassword = ref('')
const isRegister = ref(false)
const isLoading = ref(false)
const error = ref('')

const handleSubmit = async () => {
  try {
    error.value = ''
    isLoading.value = true

    if (isRegister.value) {
      if (password.value !== confirmPassword.value) {
        error.value = 'Passwords do not match'
        return
      }
      await authService.register(email.value, password.value, email.value.split('@')[0])
      isRegister.value = false
      email.value = ''
      password.value = ''
      confirmPassword.value = ''
      error.value = ''
    } else {
      await authService.login(email.value, password.value)
      router.push('/home')
    }
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Authentication failed'
  } finally {
    isLoading.value = false
  }
}
</script>

<style scoped>
.auth-container {
  min-height: 100vh;
  width: 100vw;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
  padding: var(--spacing-md);
  overflow: auto;
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
}

.auth-content {
  width: 100%;
  max-width: 420px;
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xl);
  padding: var(--spacing-md);
  margin: auto;
  position: relative;
  z-index: 1;
}

.logo-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--spacing-sm);
}

.logo {
  width: clamp(100px, 18vh, 160px);
  height: auto;
}

.heading-1 {
  font-size: clamp(2.5rem, 6vw, 4rem);
  margin: 0;
}

.orange {
  color: var(--color-orange);
}

.auth-card {
  padding: var(--spacing-xl);
  width: 100%;
  background: var(--color-background);
  border-radius: var(--border-radius);
  box-shadow: var(--shadow-md);
  transition: all var(--transition-base);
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
  width: 100%;
}

.form-group {
  margin-bottom: var(--spacing-md);
  width: 100%;
}

@media (max-height: 700px) {
  .auth-content {
    gap: var(--spacing-md);
  }

  .logo {
    width: clamp(80px, 15vh, 120px);
  }

  .heading-1 {
    font-size: clamp(2rem, 5vw, 3rem);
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

.error-message {
  background-color: var(--color-error-bg);
  color: var(--color-error);
  padding: var(--spacing-sm);
  border-radius: var(--border-radius);
  margin-bottom: var(--spacing-md);
  font-size: 0.9em;
  width: 100%;
}

.btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.form-input:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.submit-container {
  margin-top: var(--spacing-xl);
  display: flex;
  justify-content: center;
  width: 100%;
}

.submit-container .btn {
  min-width: 200px;
  justify-content: center;
}
</style>
