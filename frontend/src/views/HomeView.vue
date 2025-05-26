<script setup lang="ts">
import TheWelcome from '../components/TheWelcome.vue'
import TitleBar from '@/components/TitleBar.vue'
</script>

<template>
  <div class="page-container page-container-sm">
    <TitleBar title="Home" subtitle="dekhomai" />
    <TheWelcome />
  </div>
</template>

<style scoped>
.page-container {
  opacity: 0;
  animation: fadeIn var(--transition-base) forwards;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
  min-height: 100vh;
  width: 100%;
  overflow: hidden;
}
</style>
