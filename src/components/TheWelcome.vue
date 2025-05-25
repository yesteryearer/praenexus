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
      <SubjectItem>
        <template #icon>
          <CraftspeopleIcon />
        </template>
        <template #heading>
          <router-link to="/craftspeople" class="white-link">Craftspeople</router-link>
        </template>

        Praelexis is home to a collective of virtuosos—software engineers, data scientists, and
        machine learning architects who transform complex challenges into elegant solutions. Our
        culture thrives on intellectual curiosity, cross-disciplinary collaboration, and an
        unwavering commitment to technical mastery.
      </SubjectItem>

      <SubjectItem>
        <template #icon>
          <TeamIcon />
        </template>
        <template #heading>
          <router-link to="/teams" class="white-link">Teams</router-link>
        </template>

        Our talent constellation forms purpose-built teams, each a center of excellence dedicated to
        pushing the boundaries of their domain.
      </SubjectItem>

      <SubjectItem>
        <template #icon>
          <ClientIcon />
        </template>
        <template #heading>
          <router-link to="/clients" class="white-link">Clients</router-link>
        </template>

        We partner with visionary organizations, guiding them through transformative journeys via
        strategic consultancy and bespoke engagements.
      </SubjectItem>

      <SubjectItem>
        <template #icon>
          <ProjectIcon />
        </template>
        <template #heading>
          <router-link to="/projects" class="white-link">Projects</router-link>
        </template>

        Our portfolio chronicles a legacy of innovation—ventures that have shaped industries and
        those currently redefining what's possible.
      </SubjectItem>

      <SubjectItem>
        <template #icon>
          <SupportIcon />
        </template>
        <template #heading>
          <router-link to="/support" class="white-link"
            >Support
            <span class="combined-word"
              ><span class="blue">Prae</span><span class="orange">Nexus</span></span
            ></router-link
          >
        </template>

        Help us evolve this metatool into something extraordinary. Share your insights at
        rocco@praelexis.com, or fuel our mission with a coffee contribution.
      </SubjectItem>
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
