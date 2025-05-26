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
      <router-link to="/craftspeople" class="subject-link">
        <SubjectItem>
          <template #icon>
            <CraftspeopleIcon />
          </template>
          <template #heading>
            <span class="fade-to-orange">Craftspeople</span>
          </template>

          Praelexis is home to a collective of virtuosos—software engineers, data scientists, and
          machine learning architects who transform complex challenges into elegant solutions. Our
          culture thrives on intellectual curiosity, cross-disciplinary collaboration, and an
          unwavering commitment to technical mastery.
        </SubjectItem>
      </router-link>

      <router-link to="/teams" class="subject-link">
        <SubjectItem>
          <template #icon>
            <TeamIcon />
          </template>
          <template #heading>
            <span class="fade-to-orange">Teams</span>
          </template>

          Our talent constellation forms purpose-built teams, each a center of excellence dedicated
          to pushing the boundaries of their domain.
        </SubjectItem>
      </router-link>

      <router-link to="/clients" class="subject-link">
        <SubjectItem>
          <template #icon>
            <ClientIcon />
          </template>
          <template #heading>
            <span class="fade-to-orange">Clients</span>
          </template>

          We partner with visionary organizations, guiding them through transformative journeys via
          strategic consultancy and bespoke engagements.
        </SubjectItem>
      </router-link>

      <router-link to="/projects" class="subject-link">
        <SubjectItem>
          <template #icon>
            <ProjectIcon />
          </template>
          <template #heading>
            <span class="fade-to-orange">Projects</span>
          </template>

          Our portfolio chronicles a legacy of innovation—ventures that have shaped industries and
          those currently redefining what's possible.
        </SubjectItem>
      </router-link>

      <router-link to="/support" class="subject-link">
        <SubjectItem>
          <template #icon>
            <SupportIcon />
          </template>
          <template #heading>
            <span class="fade-to-orange">Support</span>
            <span class="combined-word"
              ><span class="blue">Prae</span><span class="orange">Nexus</span></span
            >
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
  padding: 1rem 1rem 4rem;
  display: flex;
  align-items: flex-start;
  justify-content: center;
}

.welcome-sequence {
  display: flex;
  flex-direction: column;
  gap: clamp(1rem, 3vh, 2rem);
  width: 100%;
  max-width: 700px;
  padding-top: 0;
}

.subject-link {
  text-decoration: none;
  color: inherit;
  display: block;
  outline: none !important;
  border-radius: 12px;
  overflow: hidden;
  transition: all 0.6s cubic-bezier(0.25, 0.46, 0.45, 0.94);
}

.subject-link:focus,
.subject-link:focus-visible,
.subject-link:focus-within {
  outline: none !important;
  box-shadow: none !important;
}

.subject-link:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.08);
}

.fade-to-orange {
  color: var(--color-text);
  transition: all 0.6s cubic-bezier(0.25, 0.46, 0.45, 0.94);
}

.subject-link:hover .fade-to-orange {
  color: rgb(204, 88, 40);
}

@media (min-width: 768px) {
  .welcome-container {
    padding: 1.5rem 2rem 4rem;
  }
}

@media (min-width: 1024px) {
  .welcome-container {
    padding: 2rem 2rem 6rem;
  }

  .welcome-sequence {
    gap: clamp(1.5rem, 4vh, 3rem);
  }
}
</style>
