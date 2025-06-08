<script setup lang="ts">
import SubjectItem from './SubjectItem.vue'
import ClientIcon from './icons/IconClients.vue'
import CraftspeopleIcon from './icons/CraftspeopleTooling.vue'
import TeamIcon from './icons/IconTeam.vue'
import ProjectIcon from './icons/IconProjects.vue'
import SupportIcon from './icons/IconSupport.vue'
</script>

<template>
  <div class="welcome-container">
    <div class="welcome-flow">
      <router-link to="/craftspeople" class="subject-link">
        <SubjectItem>
          <template #icon>
            <CraftspeopleIcon />
          </template>
          <template #heading>
            <span class="heading-text">Craftspeople</span>
          </template>

          <span class="description">
            Praelexis is home to a collective of virtuosos—software engineers, data scientists, and
            machine learning architects who transform complex challenges into elegant solutions.
          </span>
        </SubjectItem>
      </router-link>

      <div class="flow-connector">
        <div class="connector-line"></div>
        <div class="connector-dot"></div>
      </div>

      <router-link to="/teams" class="subject-link">
        <SubjectItem>
          <template #icon>
            <TeamIcon />
          </template>
          <template #heading>
            <span class="heading-text">Teams</span>
          </template>

          <span class="description">
            Our talent constellation forms purpose-built teams, each a center of excellence
            dedicated to pushing the boundaries of their domain.
          </span>
        </SubjectItem>
      </router-link>

      <div class="flow-connector">
        <div class="connector-line"></div>
        <div class="connector-dot"></div>
      </div>

      <router-link to="/clients" class="subject-link">
        <SubjectItem>
          <template #icon>
            <ClientIcon />
          </template>
          <template #heading>
            <span class="heading-text">Clients</span>
          </template>

          <span class="description">
            We partner with visionary organizations, guiding them through transformative journeys
            via strategic consultancy and bespoke engagements.
          </span>
        </SubjectItem>
      </router-link>

      <div class="flow-connector">
        <div class="connector-line"></div>
        <div class="connector-dot"></div>
      </div>

      <router-link to="/projects" class="subject-link">
        <SubjectItem>
          <template #icon>
            <ProjectIcon />
          </template>
          <template #heading>
            <span class="heading-text">Projects</span>
          </template>

          <span class="description">
            Our portfolio chronicles a legacy of innovation—ventures that have shaped industries and
            those currently redefining what's possible.
          </span>
        </SubjectItem>
      </router-link>

      <div class="flow-connector">
        <div class="connector-line"></div>
        <div class="connector-dot"></div>
      </div>

      <router-link to="/support" class="subject-link support-link">
        <SubjectItem>
          <template #icon>
            <SupportIcon />
          </template>
          <template #heading>
            <span class="heading-text">Support Praenexus</span>
          </template>

          <span class="description">
            Help us evolve this metatool into something extraordinary. Share your insights at
            rocco@praelexis.com, or fuel our mission with a coffee contribution.
          </span>
        </SubjectItem>
      </router-link>
    </div>
  </div>
</template>

<style scoped>
.welcome-container {
  width: 100%;
  max-width: 720px;
  margin: 0 auto;
  padding: var(--spacing-md) var(--spacing-xl) var(--spacing-xl);
}

.welcome-flow {
  display: flex;
  flex-direction: column;
  gap: 0;
  position: relative;
}

.subject-link {
  text-decoration: none;
  color: inherit;
  display: block;
  outline: none;
  border: none;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  position: relative;
  padding: var(--spacing-md) var(--spacing-md);
  margin: -var(--spacing-xs) 0;
  border-radius: 12px;
}

.subject-link:hover {
  background: rgba(var(--color-background-soft-rgb), 0.5);
  transform: translateX(4px);
}

.subject-link:hover :deep(.item) {
  background: transparent;
}

.subject-link:hover :deep(svg) {
  color: var(--color-orange);
  transform: scale(1.1);
  filter: drop-shadow(0 0 12px rgba(204, 88, 40, 0.4));
}

.subject-link:hover + .flow-connector .connector-dot {
  background: var(--color-orange);
  transform: scale(1.2);
}

.subject-link:focus-visible {
  outline: 2px solid rgba(59, 130, 246, 0.3);
  outline-offset: 2px;
}

.heading-text {
  color: var(--color-blue);
  font-weight: 600;
  font-size: 1.125rem;
  letter-spacing: -0.01em;
}

.description {
  color: var(--color-text);
  opacity: 0.85;
  line-height: 1.6;
  font-size: 0.9375rem;
}

.flow-connector {
  position: relative;
  height: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin: var(--spacing-2xs) 0;
}

.connector-line {
  position: absolute;
  width: 1px;
  height: 100%;
  background: linear-gradient(
    to bottom,
    rgba(var(--color-border-rgb), 0.2),
    rgba(var(--color-border-rgb), 0.5),
    rgba(var(--color-border-rgb), 0.2)
  );
  left: 50%;
  transform: translateX(-50%);
}

.connector-dot {
  width: 6px;
  height: 6px;
  background: var(--color-border);
  border-radius: 50%;
  position: relative;
  z-index: 1;
  transition: all 0.3s ease;
}

.support-link {
  margin-top: var(--spacing-sm);
  position: relative;
}

.support-link::before {
  content: '';
  position: absolute;
  top: -var(--spacing-sm);
  left: 50%;
  transform: translateX(-50%);
  width: 60px;
  height: 1px;
  background: linear-gradient(
    to right,
    transparent,
    rgba(var(--color-border-rgb), 0.4),
    transparent
  );
}

/* Responsive adjustments */
@media (min-width: 768px) {
  .welcome-container {
    padding: var(--spacing-lg) var(--spacing-xl) var(--spacing-2xl);
  }

  .subject-link {
    padding: var(--spacing-lg) var(--spacing-lg);
    margin: -var(--spacing-sm) 0;
  }

  .flow-connector {
    height: 24px;
  }

  .heading-text {
    font-size: 1.25rem;
  }

  .description {
    font-size: 1rem;
  }
}

@media (min-width: 1024px) {
  .welcome-container {
    max-width: 800px;
  }

  .subject-link:hover {
    transform: translateX(8px);
  }
}

/* Subtle animation on mount */
.welcome-flow > * {
  opacity: 0;
  animation: flowIn 0.6s ease forwards;
}

.welcome-flow > *:nth-child(1) {
  animation-delay: 0.1s;
}
.welcome-flow > *:nth-child(2) {
  animation-delay: 0.15s;
}
.welcome-flow > *:nth-child(3) {
  animation-delay: 0.2s;
}
.welcome-flow > *:nth-child(4) {
  animation-delay: 0.25s;
}
.welcome-flow > *:nth-child(5) {
  animation-delay: 0.3s;
}
.welcome-flow > *:nth-child(6) {
  animation-delay: 0.35s;
}
.welcome-flow > *:nth-child(7) {
  animation-delay: 0.4s;
}
.welcome-flow > *:nth-child(8) {
  animation-delay: 0.45s;
}
.welcome-flow > *:nth-child(9) {
  animation-delay: 0.5s;
}

@keyframes flowIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Reduced motion preference */
@media (prefers-reduced-motion: reduce) {
  .subject-link,
  .connector-dot,
  .welcome-flow > * {
    animation: none;
    transition: none;
  }

  .subject-link:hover {
    transform: none;
  }
}
</style>
