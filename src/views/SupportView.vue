<template>
  <div class="support">
    <TitleBar title="Support" subtitle="opheleia" />
    <div class="content">
      <p class="centered-text">
        Help us evolve this metatool into something extraordinary. Share your insights at
        <a href="mailto:rocco@praelexis.com">rocco@praelexis.com</a>, or fuel our mission with a
        <a href="https://buymeacoffee.com/roccozie" target="_blank">coffee contribution</a>.
      </p>
      <br />
      <div class="divider-line"></div>
      <img src="@/assets/snufkin-chillin.jpg" alt="Snufkin chilling" class="snufkin-image" />
    </div>
  </div>
</template>

<script setup lang="ts">
import TitleBar from '@/components/TitleBar.vue'
</script>

<style scoped>
.support {
  max-width: 800px;
  margin: 0 auto;
  padding: 2rem;
}

.content {
  margin-top: 2rem;
  line-height: 1.6;
}

.centered-text {
  text-align: center;
}

a {
  color: #3498db;
  text-decoration: none;
}

a:hover {
  text-decoration: underline;
}

.snufkin-image {
  width: 70%;
  max-width: 350px;
  margin-top: 2rem;
  border-radius: 8px;
  display: block;
  margin-left: auto;
  margin-right: auto;
}
</style>
