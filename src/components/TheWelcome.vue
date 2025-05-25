<script setup lang="ts">
import WelcomeItem from './WelcomeItem.vue'
import ClientIcon from './icons/IconClients.vue'
import CraftspeopleIcon from './icons/CraftspeopleTooling.vue'
import TeamIcon from './icons/IconTeam.vue'
import ProjectIcon from './icons/IconProjects.vue'
import SupportIcon from './icons/IconSupport.vue'

const openReadmeInEditor = () => fetch('/__open-in-editor?file=README.md')
</script>

<template>
  <WelcomeItem>
    <template #icon>
      <CraftspeopleIcon />
    </template>
    <template #heading>
      <router-link to="/craftspeople" class="white-link">Craftspeople</router-link>
    </template>

    Praelexis is home to a collective of virtuosos—software engineers, data scientists, and machine learning architects who transform complex challenges into elegant solutions. Our culture thrives on intellectual curiosity, cross-disciplinary collaboration, and an unwavering commitment to technical mastery.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <TeamIcon />
    </template>
    <template #heading>
      <router-link to="/teams" class="white-link">Teams</router-link>
    </template>

    Our talent constellation forms purpose-built teams, each a center of excellence dedicated to pushing the boundaries of their domain.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <ClientIcon />
    </template>
    <template #heading>
      <router-link to="/clients" class="white-link">Clients</router-link>
    </template>

    We partner with visionary organizations, guiding them through transformative journeys via strategic consultancy and bespoke engagements.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <ProjectIcon />
    </template>
    <template #heading>
      <router-link to="/projects" class="white-link">Projects</router-link>
    </template>
        
    Our portfolio chronicles a legacy of innovation—ventures that have shaped industries and those currently redefining what's possible.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <SupportIcon />
    </template>
    <template #heading>Support Praenexus</template>

    Help us evolve PraeNexus into something extraordinary. Share your insights at rocco@praelexis.com, or fuel our mission with a coffee contribution.
  </WelcomeItem>
</template>
