<template>
  <Transition name="toast-fade">
    <div v-if="isVisible" :class="['toast', `toast-${type}`]">
      <span class="toast-icon">{{ icon }}</span>
      <span class="toast-message">{{ message }}</span>
    </div>
  </Transition>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'

interface Props {
  message: string
  type?: 'error' | 'success' | 'info'
  duration?: number
}

const props = withDefaults(defineProps<Props>(), {
  type: 'info',
  duration: 3000,
})

const emit = defineEmits<{
  close: []
}>()

const isVisible = ref(true)

const icon = computed(() => {
  const icons = {
    error: '⚠️',
    success: '✓',
    info: 'ℹ',
  }
  return icons[props.type] || icons.info
})

onMounted(() => {
  setTimeout(() => {
    isVisible.value = false
    setTimeout(() => {
      emit('close')
    }, 100) // Wait for transition to complete
  }, props.duration)
})
</script>

<style scoped>
.toast {
  position: fixed;
  top: 30%;
  left: 50%;
  transform: translate(-50%, -50%);
  z-index: 9999;
  min-width: 320px;
  max-width: 90vw;
  padding: 20px 28px;
  border-radius: 12px;
  color: white;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 15px;
  font-weight: 500;
  letter-spacing: 0.02em;
  backdrop-filter: blur(8px);
  background: rgba(255, 255, 255, 0.08);
  border: 1px solid var(--color-border);
}

.toast-error {
  background: linear-gradient(135deg, rgba(239, 68, 68, 0.65) 0%, rgba(220, 38, 38, 0.65) 100%);
}

.toast-success {
  background: linear-gradient(135deg, rgba(81, 207, 102, 0.65) 0%, rgba(60, 181, 92, 0.65) 100%);
}

.toast-info {
  background: linear-gradient(135deg, rgba(74, 159, 245, 0.65) 0%, rgba(49, 130, 206, 0.65) 100%);
}

.toast-icon {
  font-size: 20px;
}

.toast-message {
  flex: 1;
}

/* Fade transition */
.toast-fade-enter-active,
.toast-fade-leave-active {
  transition: opacity 200ms ease-out;
}

.toast-fade-enter-from,
.toast-fade-leave-to {
  opacity: 0;
}
</style>
