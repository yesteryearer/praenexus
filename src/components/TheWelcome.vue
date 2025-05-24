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

    At Praelexis, our employees are highly skilled software engineers, data scientists, and machine learning experts who craft innovative solutions. We believe in continuous learning, collaboration, and delivering excellence through our diverse team of technology professionals.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <TeamIcon />
    </template>
    <template #heading>
      <router-link to="/teams" class="white-link">Teams</router-link>
    </template>

    Our work force is organised into specialised teams, each with a focus on a specific area of expertise.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <ClientIcon />
    </template>
    <template #heading>
      <router-link to="/clients" class="white-link">Clients</router-link>
    </template>

    The clients we engage with through consultancy or other means.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <ProjectIcon />
    </template>
    <template #heading>
      <router-link to="/projects" class="white-link">Projects</router-link>
    </template>
        
    The present and past projects of the company.
  </WelcomeItem>

  <WelcomeItem>
    <template #icon>
      <SupportIcon />
    </template>
    <template #heading>Support Praenexus</template>

    You can support the ongoing effort to develop PraeNexus by sending recommendations to <a href="mailto:rocco@praelexis.com">rocco@praelexis.com</a>, or simply buying me a coffee!
  </WelcomeItem>
</template>
