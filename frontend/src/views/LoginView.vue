<template>
  <div class="auth-container">
    <Toast v-if="showToast" :message="error" type="error" :duration="4000" />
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
          <button
            class="btn"
            :class="{ active: !isRegister }"
            @click.prevent="isRegister = false"
            type="button"
          >
            Sign in
          </button>
          <button
            class="btn"
            :class="{ active: isRegister }"
            @click.prevent="isRegister = true"
            type="button"
          >
            Register
          </button>
        </div>

        <h2 class="heading-2">
          {{ isRegister ? 'Join the Assembly' : 'Enter the Agora' }}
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
      <div class="google-signin-container">
        <GoogleSignInButton
          class="google-btn"
          :disabled="isLoading"
          @success="handleGoogleSignIn"
          @error="handleGoogleError"
        >
          <img
            src="https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg"
            alt="Google logo"
            class="google-logo"
          />
          <span>Sign in with Google</span>
        </GoogleSignInButton>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { authService } from '@/services/AuthenticationService'
import Toast from '@/components/Toast.vue'
import { GoogleSignInButton } from 'vue3-google-signin'

const router = useRouter()
const email = ref('')
const password = ref('')
const confirmPassword = ref('')
const isRegister = ref(false)
const isLoading = ref(false)
const error = ref('')
const showToast = ref(false)

const handleSubmit = async () => {
  try {
    error.value = ''
    isLoading.value = true
    showToast.value = false

    if (isRegister.value) {
      if (password.value !== confirmPassword.value) {
        error.value = 'Passwords do not match'
        showToast.value = true
        isLoading.value = false
        return
      }
      try {
        await authService.register(email.value, password.value, email.value.split('@')[0])
        isRegister.value = false
        email.value = ''
        password.value = ''
        confirmPassword.value = ''
        error.value = ''
      } catch (err) {
        error.value = err instanceof Error ? err.message : 'Registration failed'
        showToast.value = true
        isLoading.value = false
        return
      }
    }

    await authService.login(email.value, password.value)
    router.push('/home')
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Authentication failed'
    showToast.value = true
  } finally {
    isLoading.value = false
  }
}

const handleGoogleSignIn = async (googleUser: any) => {
  try {
    error.value = ''
    isLoading.value = true
    showToast.value = false
    if (!googleUser || !googleUser.credential) {
      throw new Error('Google sign-in failed')
    }
    await authService.loginWithGoogle(googleUser.credential)
    router.push('/home')
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Google authentication failed'
    showToast.value = true
  } finally {
    isLoading.value = false
  }
}

const handleGoogleError = () => {
  error.value = 'Google sign-in failed'
  showToast.value = true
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
  width: clamp(90px, 17vh, 150px);
  height: auto;
}

.heading-1 {
  font-size: clamp(2.3rem, 5.5vw, 3.8rem);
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
  justify-content: space-between;
  width: 100%;
}

.form-toggle .btn {
  flex: 1;
  max-width: 200px;
  justify-content: center;
  text-align: center;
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
  margin-top: var(--spacing-lg);
  display: flex;
  justify-content: center;
  width: 100%;
}

.submit-container .btn {
  min-width: 200px;
  justify-content: center;
}

.heading-2 {
  text-align: center;
  font-size: var(--font-size-2xl);
  margin-bottom: var(--spacing-lg);
}

.form-toggle .btn.active {
  background-color: var(--color-blue);
  color: white;
}

.form-toggle .btn:not(.active) {
  background-color: transparent;
  color: var(--color-text);
  border: 1px solid var(--color-border);
}

.google-signin-container {
  display: flex;
  justify-content: center;
  margin-top: var(--spacing-lg);
}
.google-btn {
  display: flex;
  align-items: center;
  gap: 12px;
  background: white;
  color: #444;
  border: 1px solid #ddd;
  border-radius: 4px;
  padding: 10px 24px;
  font-size: 1rem;
  font-weight: 500;
  cursor: pointer;
  transition:
    box-shadow 0.2s,
    border-color 0.2s;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.04);
}
.google-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}
.google-btn:hover:not(:disabled) {
  border-color: #4285f4;
  box-shadow: 0 4px 12px rgba(66, 133, 244, 0.08);
}
.google-logo {
  width: 22px;
  height: 22px;
}
</style>
