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
  padding: var(--spacing-2xl);
  background: var(--color-background);
  backdrop-filter: blur(8px);
  transition: all 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94);
  border: 1px solid var(--color-border);
  flex: 1;
  align-items: center;
  justify-content: flex-start;
  gap: var(--spacing-2xl);
  border-radius: var(--radius-lg);
  margin-bottom: var(--spacing-md);
  min-height: 120px;
  opacity: 0.85;
}

.item:last-child {
  margin-bottom: 0;
}

.item:hover {
  background: var(--color-background-soft);
  backdrop-filter: blur(12px);
  transform: translateY(-2px);
  box-shadow:
    0 8px 32px rgba(0, 0, 0, 0.08),
    0 4px 16px rgba(0, 0, 0, 0.04);
  border-color: var(--color-blue);
  opacity: 1;
}

.details {
  flex: 1;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-start;
  text-align: left;
  line-height: 1.8;
  opacity: 0.9;
  transition: opacity 0.3s ease;
  padding-left: var(--spacing-lg);
  padding-right: var(--spacing-xl);
}

.item:hover .details {
  opacity: 1;
}

i {
  display: flex;
  place-items: center;
  place-content: center;
  width: 80px;
  height: 80px;
  flex-shrink: 0;
  color: var(--color-text);
  opacity: 0.4;
  transition: all 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94);
  filter: saturate(0.7);
}

.item:hover i {
  opacity: 0.8;
  color: var(--color-blue);
  transform: scale(1.05) translateY(-1px);
  filter: saturate(1);
}

h3 {
  font-size: clamp(1.125rem, 1.4vw, 1.2rem);
  font-weight: 300;
  margin-bottom: var(--spacing-sm);
  color: var(--color-heading);
  transition: all 0.3s ease;
  letter-spacing: 0.02em;
  line-height: 1.5;
  opacity: 0.95;
  text-align: left;
  width: 100%;
}

.item:hover h3 {
  color: var(--color-blue);
  opacity: 1;
  transform: translateY(-1px);
}

@media (min-width: 768px) {
  .item {
    padding: var(--spacing-3xl);
    gap: var(--spacing-3xl);
    min-height: 140px;
    margin-bottom: var(--spacing-lg);
  }

  i {
    width: 96px;
    height: 96px;
  }

  .details {
    padding-left: var(--spacing-xl);
    padding-right: var(--spacing-2xl);
  }
}

@media (min-width: 1024px) {
  .item {
    padding: var(--spacing-4xl);
    gap: var(--spacing-4xl);
    min-height: 160px;
  }

  i {
    width: 112px;
    height: 112px;
  }

  h3 {
    font-size: clamp(1.2rem, 1.6vw, 1.3rem);
    font-weight: 200;
  }

  .details {
    padding-left: var(--spacing-2xl);
    padding-right: var(--spacing-3xl);
  }
}
</style>
