<script setup lang="ts">
import TheWelcome from '../components/TheWelcome.vue'
</script>

<template>
  <main class="home-view">
    <TheWelcome />
  </main>
</template>

<style scoped>
.home-view {
  height: 100vh;
  display: flex;
  flex-direction: column;
  padding: 0;
  background: var(--color-background);
  overflow: hidden;
}
</style>
