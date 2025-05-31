<template>
  <div class="page-container page-container-sm">
    <TitleBar title="Support" subtitle="opheleia" />
    <div class="card">
      <p class="text-center text-lg">
        Help us evolve this metatool into something extraordinary. Share your insights at
        <a href="mailto:rocco@praelexis.com" class="link">rocco@praelexis.com</a>, put in a pull
        request, or fuel our mission with a
        <a href="https://buymeacoffee.com/roccozie" target="_blank" class="link"
          >☕ coffee contribution</a
        >.
        <br />
        <br />
        <em>Please</em> try to break the application in everyway possible, thank you!
      </p>
      <div class="divider"></div>
      <img src="@/assets/snufkin-chillin.jpg" alt="Snufkin chilling" class="snufkin-image" />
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
  min-height: 100vh;
  width: 100%;
  overflow: hidden;
}

.snufkin-image {
  width: 70%;
  max-width: 350px;
  margin: var(--spacing-xl) auto 0;
  border-radius: var(--radius-lg);
  display: block;
}

@media (max-width: 768px) {
  .snufkin-image {
    width: 90%;
  }
}
</style>
