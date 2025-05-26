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
        <h1 class="brand-title">Prae<span class="orange">nexus</span></h1>
      </div>

      <div class="auth-card">
        <div class="form-toggle">
          <button :class="['toggle-btn', { active: !isRegister }]" @click="isRegister = false">
            Sign in
          </button>
          <button :class="['toggle-btn', { active: isRegister }]" @click="isRegister = true">
            Register
          </button>
        </div>

        <h2 class="view-heading">
          {{ isRegister ? 'Create an account' : 'Sign in to your account' }}
        </h2>

        <form @submit.prevent="handleSubmit" class="login-form">
          <div class="form-group">
            <label for="email" class="view-subtext">Email address</label>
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
            <label for="password" class="view-subtext">Password</label>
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
            <label for="confirmPassword" class="view-subtext">Confirm Password</label>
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
          <button type="submit" class="submit-button">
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
  padding: 1rem;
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
  gap: clamp(1rem, 3vh, 2rem);
  transform: scale(calc(100vh / 900));
  transform-origin: center;
}

.logo-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.5rem;
}

.logo {
  width: clamp(60px, 12vh, 100px);
  height: auto;
}

.brand-title {
  font-size: clamp(1.5rem, 3.5vw, 1.8rem);
  font-weight: 500;
  color: var(--color-heading);
  letter-spacing: -0.02em;
}

.orange {
  color: var(--color-orange);
}

.auth-card {
  background: var(--color-background);
  border-radius: 16px;
  padding: clamp(1.25rem, 3vh, 1.75rem);
  box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
  border: 1px solid var(--color-border);
}

.form-toggle {
  display: flex;
  gap: 0.75rem;
  margin-bottom: 1.25rem;
}

.toggle-btn {
  flex: 1;
  padding: 0.75rem;
  border: 1px solid var(--color-border);
  background: var(--color-background);
  color: var(--color-text);
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
  font-size: 0.95rem;
}

.toggle-btn:hover {
  background: var(--color-background-soft);
  border-color: var(--color-heading);
}

.toggle-btn.active {
  background: var(--color-heading);
  color: var(--color-background);
  border-color: var(--color-heading);
}

.view-heading {
  font-size: clamp(1.1rem, 2.5vw, 1.3rem);
  font-weight: 400;
  margin-bottom: 1.25rem;
  color: var(--color-heading);
  letter-spacing: -0.02em;
}

.login-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
}

.form-input {
  width: 100%;
  padding: 0.75rem 1rem;
  border: 1px solid var(--color-border);
  border-radius: 8px;
  background: var(--color-background);
  color: var(--color-text);
  font-size: 0.95rem;
  transition: all 0.3s ease;
}

.form-input:focus {
  outline: none;
  border-color: var(--color-heading);
  box-shadow: 0 0 0 2px rgba(var(--color-heading-rgb), 0.1);
}

.submit-button {
  width: 100%;
  padding: 0.75rem 1.5rem;
  background: var(--color-heading);
  color: var(--color-background);
  border: none;
  border-radius: 8px;
  font-size: 0.95rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.3s ease;
  margin-top: 0.25rem;
}

.submit-button:hover {
  background: var(--color-heading-dark, #2c3e50);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.submit-button:active {
  transform: translateY(0);
}

@media (max-height: 700px) {
  .auth-content {
    gap: 1rem;
  }

  .logo {
    width: 50px;
  }

  .brand-title {
    font-size: 1.4rem;
  }

  .auth-card {
    padding: 1rem;
  }

  .form-toggle {
    margin-bottom: 1rem;
  }

  .view-heading {
    margin-bottom: 0.75rem;
  }

  .login-form {
    gap: 0.75rem;
  }
}
</style>
