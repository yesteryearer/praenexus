<template>
  <div class="auth-container">
    <div class="auth-space">
      <h1 class="auth-title">Welcome</h1>

      <div v-if="error" class="auth-error">
        {{ error }}
      </div>

      <div class="auth-action">
        <GoogleSignInButton
          @success="handleLoginSuccess"
          @error="handleLoginError"
          :shape="'rectangular'"
          :theme="'outline'"
          :size="'large'"
          :text="'signin_with'"
          :width="300"
        />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { GoogleSignInButton, type CredentialResponse } from 'vue3-google-signin'
import { useRouter } from 'vue-router'
import { authService } from '@/services/AuthenticationService'

const router = useRouter()
const error = ref<string | null>(null)

const handleLoginSuccess = async (response: CredentialResponse) => {
  try {
    error.value = null
    if (!response.credential) {
      throw new Error('No credentials received')
    }
    await authService.loginWithGoogle(response.credential)
    router.push('/')
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Authentication failed'
  }
}

const handleLoginError = () => {
  error.value = 'Google sign-in failed'
}
</script>

<style scoped>
.auth-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fafafa;
}

.auth-space {
  text-align: center;
  padding: 3rem;
}

.auth-title {
  font-size: 2rem;
  font-weight: 300;
  margin-bottom: 3rem;
  color: #333;
  letter-spacing: 0.05em;
}

.auth-error {
  color: #d32f2f;
  margin-bottom: 1.5rem;
  font-size: 0.875rem;
}

.auth-action {
  display: flex;
  justify-content: center;
}

/* Embracing negative space - Ma (間) */
.auth-space > * + * {
  margin-top: 2rem;
}
</style>