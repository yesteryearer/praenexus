<script setup lang="ts">
defineProps<{
  msg: string
}>()
</script>

<template>
  <div class="greetings">
    <h1>
      <span class="combined-word"
        ><span class="blue">{{ msg }}</span
        ><slot></slot
      ></span>
    </h1>
    <h3 style="text-align: center">An internal metatool for all things Praelexian.</h3>
    <div class="bottom-bar"></div>
  </div>
</template>

<style scoped>
h1 {
  font-weight: 500;
  font-size: 2.6rem;
  position: relative;
  top: -10px;
}

h3 {
  font-size: 1rem;
}

.greetings h1,
.greetings h3 {
  text-align: center;
}

.bottom-bar {
  width: 100%;
  height: 2px;
  background: linear-gradient(
    90deg,
    transparent 0%,
    var(--color-text) 20%,
    var(--color-text) 80%,
    transparent 100%
  );
  opacity: 0.3;
  margin-top: 3rem;
}

@media (min-width: 1024px) {
  .greetings h1,
  .greetings h3 {
    text-align: center;
  }
}
</style>
