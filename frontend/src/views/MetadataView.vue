<template>
  <div class="page-container page-container-sm">
    <TitleBar title="Metadata" subtitle="metagnosis" />
    <div class="content">
      <p class="text-lg">
        A place for all things metadata. Coming soon. The temporal intelligence layer. Metadata: The
        Eternal Mirror In the spirit of Zen's Indra's Net - where each jewel reflects all others -
        let us craft the cosmic snapshot system:
      </p>
    </div>
  </div>
</template>

<script setup lang="ts">
import TitleBar from '@/components/TitleBar.vue'
</script>

<style scoped>
.page-container {
  opacity: 0;
  animation: fadeIn var(--transition-base) forwards;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
}

.content {
  margin-top: var(--spacing-xl);
  line-height: 1.6;
  padding: 0 var(--spacing-xl);
}
</style>
