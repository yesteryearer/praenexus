<template>
  <div class="title-bar">
    <div class="title-content">
      <h1>{{ title }}</h1>
      <div class="title-accent"></div>
      <p v-if="subtitle" class="subtitle">{{ subtitle }}</p>
    </div>
  </div>
</template>

<script setup lang="ts">
interface Props {
  title: string
  subtitle?: string
}

defineProps<Props>()
</script>

<style>
.title-bar {
  margin-bottom: 1.5vh;
  width: 100%;
  display: flex;
  justify-content: center;
  position: relative;
  flex-shrink: 0;
  padding: 0 var(--spacing-xl);
}

.title-content {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1vh;
}

.title-bar h1 {
  font-size: clamp(1.75rem, 4.5vw, 2.75rem);
  font-weight: 300;
  color: var(--color-heading);
  text-align: center;
  letter-spacing: 0.02em;
  margin: 0;
  position: relative;
  z-index: 2;
}

.title-accent {
  width: clamp(50px, 10vw, 70px);
  height: 1px;
  background: linear-gradient(90deg, rgba(20, 73, 131, 0.8) 0%, rgba(204, 88, 40, 0.8) 100%);
  position: relative;
  opacity: 0.6;
}

.title-accent::before {
  content: '';
  position: absolute;
  top: -2px;
  left: 50%;
  transform: translateX(-50%);
  width: 4px;
  height: 4px;
  border-radius: 50%;
  background: rgba(20, 73, 131, 0.4);
}

.title-accent::after {
  content: '';
  position: absolute;
  top: -1px;
  right: -8px;
  width: 2px;
  height: 2px;
  border-radius: 50%;
  background: rgba(204, 88, 40, 0.3);
}

.subtitle {
  font-size: clamp(0.875rem, 2vw, 1rem);
  color: var(--color-text);
  opacity: 0.6;
  text-align: center;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  margin: 0;
  font-weight: 400;
}

@media (max-width: 768px) {
  .title-bar {
    margin-bottom: 1vh;
  }
}

@media (max-width: 480px) {
  .title-bar {
    margin-bottom: 0.75vh;
  }
}
</style>
