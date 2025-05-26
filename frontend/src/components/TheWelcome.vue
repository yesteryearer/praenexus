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
    <div class="welcome-sequence">
      <router-link to="/craftspeople" class="subject-link card">
        <SubjectItem>
          <template #icon>
            <CraftspeopleIcon />
          </template>
          <template #heading>
            <span class="heading-text">Craftspeople</span>
          </template>

          Praelexis is home to a collective of virtuosos—software engineers, data scientists, and
          machine learning architects who transform complex challenges into elegant solutions. Our
          culture thrives on intellectual curiosity, cross-disciplinary collaboration, and an
          unwavering commitment to technical mastery.
        </SubjectItem>
      </router-link>

      <div class="divider divider-orange"></div>

      <router-link to="/teams" class="subject-link card">
        <SubjectItem>
          <template #icon>
            <TeamIcon />
          </template>
          <template #heading>
            <span class="heading-text">Teams</span>
          </template>

          Our talent constellation forms purpose-built teams, each a center of excellence dedicated
          to pushing the boundaries of their domain.
        </SubjectItem>
      </router-link>

      <div class="divider divider-orange"></div>

      <router-link to="/clients" class="subject-link card">
        <SubjectItem>
          <template #icon>
            <ClientIcon />
          </template>
          <template #heading>
            <span class="heading-text">Clients</span>
          </template>

          We partner with visionary organizations, guiding them through transformative journeys via
          strategic consultancy and bespoke engagements.
        </SubjectItem>
      </router-link>

      <div class="divider divider-orange"></div>

      <router-link to="/projects" class="subject-link card">
        <SubjectItem>
          <template #icon>
            <ProjectIcon />
          </template>
          <template #heading>
            <span class="heading-text">Projects</span>
          </template>

          Our portfolio chronicles a legacy of innovation—ventures that have shaped industries and
          those currently redefining what's possible.
        </SubjectItem>
      </router-link>

      <div class="divider divider-orange"></div>

      <router-link to="/support" class="subject-link card">
        <SubjectItem>
          <template #icon>
            <SupportIcon />
          </template>
          <template #heading>
            <span class="heading-text">Support Praenexus</span>
          </template>

          Help us evolve this metatool into something extraordinary. Share your insights at
          rocco@praelexis.com, or fuel our mission with a coffee contribution.
        </SubjectItem>
      </router-link>
    </div>
  </div>
</template>

<style scoped>
.welcome-container {
  width: 100%;
  max-width: 800px;
  margin: 0 auto;
  padding: var(--spacing-md) var(--spacing-md) var(--spacing-3xl);
  display: flex;
  align-items: flex-start;
  justify-content: center;
}

.welcome-sequence {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xl);
  width: 100%;
  max-width: 700px;
  padding-top: 0;
}

.subject-link {
  text-decoration: none;
  color: inherit;
  display: block;
  outline: none !important;
  border: none !important;
  transition: all var(--transition-base);
}

.subject-link:focus,
.subject-link:focus-visible,
.subject-link:focus-within {
  outline: none !important;
  border: none !important;
  box-shadow:
    0 0 0 2px rgba(59, 130, 246, 0.2),
    0 0 20px rgba(59, 130, 246, 0.1) !important;
}

.subject-link:hover {
  transform: translateY(-2px);
}

.subject-link:hover :deep(svg) {
  color: var(--color-orange);
  filter: drop-shadow(0 0 8px rgba(204, 88, 40, 0.3));
  transition: all var(--transition-base);
}

.heading-text {
  color: var(--color-blue);
}

@media (min-width: 768px) {
  .welcome-container {
    padding: var(--spacing-lg) var(--spacing-xl) var(--spacing-3xl);
  }
}

@media (min-width: 1024px) {
  .welcome-container {
    padding: var(--spacing-xl) var(--spacing-xl) var(--spacing-3xl);
  }

  .welcome-sequence {
    gap: var(--spacing-2xl);
  }
}
</style>
