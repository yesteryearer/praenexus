<template>
  <div class="item">
    <i>
      <slot name="icon"></slot>
    </i>
    <div class="details">
      <h3>
        <slot name="heading"></slot>
      </h3>
      <slot></slot>
    </div>
  </div>
</template>

<style scoped>
.item {
  display: flex;
  position: relative;
  width: 100%;
  padding: 1.5vh 2rem;
  background: var(--color-background);
  transition: all 0.4s ease;
  border-bottom: 1px solid var(--color-border);
  flex: 1;
}

.item:last-child {
  border-bottom: none;
}

.item:hover {
  background: var(--color-background-soft);
}

.details {
  flex: 1;
  margin-left: 2rem;
  width: 100%;
  display: flex;
  flex-direction: column;
  justify-content: center;
}

i {
  display: flex;
  place-items: center;
  place-content: center;
  width: 42px;
  height: 42px;
  flex-shrink: 0;
  color: var(--color-text);
  opacity: 0.8;
  transition: all 0.4s ease;
  align-self: center;
}

.item:hover i {
  opacity: 1;
  color: rgb(20, 73, 131);
}

h3 {
  font-size: clamp(1.2rem, 2vh, 1.4rem);
  font-weight: 400;
  margin-bottom: 0.5vh;
  color: var(--color-heading);
  transition: color 0.4s ease;
  letter-spacing: -0.02em;
}

.item:hover h3 {
  color: rgb(20, 73, 131);
}

@media (min-width: 1024px) {
  .item {
    padding: 2vh 2.5rem;
  }
}
</style>
