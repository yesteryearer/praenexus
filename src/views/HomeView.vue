<script setup lang="ts">
import TheWelcome from '../components/TheWelcome.vue'
import TitleBar from '@/components/TitleBar.vue'
</script>

<template>
  <div class="view-section">
    <TitleBar title="Home" subtitle="dekhomai" />
    <TheWelcome />
  </div>
</template>

<style scoped>
.view-section {
  width: 100%;
}
</style>
