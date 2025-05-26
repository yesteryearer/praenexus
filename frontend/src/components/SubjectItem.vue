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
  padding: var(--spacing-xl) var(--spacing-2xl);
  background: var(--color-background);
  transition: all var(--transition-smooth);
  border-bottom: 1px solid var(--color-border);
  flex: 1;
  align-items: flex-start;
  gap: var(--spacing-xl);
  border-radius: var(--radius-sm);
  margin-bottom: 2px;
  min-height: 120px;
}

.item:last-child {
  border-bottom: none;
}

.item:hover {
  background: var(--color-background-soft);
  transform: translateY(-1px);
  box-shadow:
    0 2px 8px rgba(0, 0, 0, 0.03),
    0 1px 4px rgba(0, 0, 0, 0.05);
}

.details {
  flex: 1;
  width: 100%;
  display: flex;
  flex-direction: column;
  justify-content: flex-start;
  line-height: 1.7;
  min-height: 0;
}

i {
  display: flex;
  place-items: center;
  place-content: center;
  width: 56px;
  height: 56px;
  flex-shrink: 0;
  color: var(--color-text);
  opacity: 0.7;
  transition: all var(--transition-smooth);
  margin-top: 4px;
}

.item:hover i {
  opacity: 0.9;
  color: var(--color-blue);
  transform: scale(1.02);
}

h3 {
  font-size: clamp(1.125rem, 1.4vw, 1.2rem);
  font-weight: 400;
  margin-bottom: var(--spacing-sm);
  color: var(--color-heading);
  transition: color var(--transition-smooth);
  letter-spacing: -0.015em;
  line-height: 1.4;
}

.item:hover h3 {
  color: var(--color-blue);
}

@media (min-width: 768px) {
  .item {
    padding: var(--spacing-2xl) var(--spacing-3xl);
    gap: var(--spacing-2xl);
    min-height: 140px;
  }

  i {
    width: 64px;
    height: 64px;
  }
}

@media (min-width: 1024px) {
  .item {
    padding: var(--spacing-3xl) var(--spacing-4xl);
    gap: var(--spacing-3xl);
    min-height: 160px;
  }

  i {
    width: 72px;
    height: 72px;
  }

  h3 {
    font-size: clamp(1.2rem, 1.6vw, 1.3rem);
  }
}
</style>
