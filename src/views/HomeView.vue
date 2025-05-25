<script setup lang="ts">
import TheWelcome from '../components/TheWelcome.vue'
import TitleBar from '@/components/TitleBar.vue'
</script>

<template>
  <main class="home-view">
    <TitleBar title="Home" subtitle="dekhomai" />
    <TheWelcome />
  </main>
</template>

<style scoped>
.home-view {
  width: 100%;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  background: var(--color-background);
}
</style>
