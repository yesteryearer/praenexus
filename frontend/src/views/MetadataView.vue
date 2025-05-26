<template>
  <div class="metadata">
    <TitleBar title="Metadata" subtitle="metagnosis" />
    <div class="content">
      <p>A place for all things metadata. Coming soon.</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import TitleBar from '@/components/TitleBar.vue'
</script>

<style scoped>
.metadata {
  max-width: 800px;
  margin: 0 auto;
  padding: 2rem;
}

.content {
  margin-top: 2rem;
  line-height: 1.6;
}
</style>
