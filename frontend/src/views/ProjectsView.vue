<template>
  <div class="page-container">
    <TitleBar title="Projects" subtitle="pragma" />

    <div class="card">
      <div class="actions">
        <button @click="showAddModal = true" class="btn btn-primary">
          <svg
            xmlns="http://www.w3.org/2000/svg"
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <line x1="12" y1="5" x2="12" y2="19"></line>
            <line x1="5" y1="12" x2="19" y2="12"></line>
          </svg>
          <span>Add Project</span>
        </button>
      </div>

      <div class="list-container" v-if="!loading">
        <div class="table-wrapper">
          <table class="table">
            <thead>
              <tr>
                <th>Name</th>
                <th>Client</th>
                <th>Team</th>
                <th>Status</th>
                <th>Progress</th>
                <th>Priority</th>
                <th>Start Date</th>
                <th>End Date</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="project in projects" :key="project.id">
                <td class="name-cell">{{ project.name }}</td>
                <td class="client-cell">{{ project.client }}</td>
                <td class="team-cell">
                  <select
                    v-model="project.team"
                    @change="editProject(project)"
                    class="form-select"
                    :disabled="loading"
                  >
                    <option value="">No team assigned</option>
                    <option v-for="team in teams" :key="team.id" :value="team.name">
                      {{ team.name }}
                    </option>
                  </select>
                </td>
                <td>
                  <span :class="['badge', `badge-${project.status.toLowerCase()}`]">
                    {{ project.status }}
                  </span>
                </td>
                <td class="progress-cell">
                  <div class="progress-bar">
                    <div
                      class="progress-fill"
                      :style="{ width: `${project.progress_percentage}%` }"
                    ></div>
                    <span class="progress-text">{{ project.progress_percentage }}%</span>
                  </div>
                </td>
                <td>
                  <span :class="['badge', `badge-${project.priority.toLowerCase()}`]">
                    {{ project.priority }}
                  </span>
                </td>
                <td class="date-cell">{{ formatDate(project.start_date) }}</td>
                <td class="date-cell">{{ formatDate(project.end_date) }}</td>
                <td class="actions-cell">
                  <button @click="editProject(project)" class="btn">Edit</button>
                  <button @click="removeProject(project.id)" class="btn">Remove</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <div v-else class="loading-container">
        <div class="loading-spinner"></div>
      </div>
    </div>

    <div v-if="showAddModal" class="modal-overlay" @click="closeModal">
      <div class="modal card" @click.stop>
        <div class="modal-header">
          <h2 class="heading-2">Create New Project</h2>
          <div class="divider"></div>
        </div>

        <form @submit.prevent="addProject" class="modal-form">
          <div class="form-row">
            <div class="form-group">
              <label for="name" class="form-label">Project Name</label>
              <input type="text" id="name" v-model="newProject.name" required class="form-input" />
            </div>
            <div class="form-group">
              <label for="client" class="form-label">Client</label>
              <select id="client" v-model="newProject.client" required class="form-select">
                <option value="">Select a client</option>
                <option v-for="client in clients" :key="client.id" :value="client.name">
                  {{ client.name }}
                </option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="team" class="form-label">Team</label>
              <select id="team" v-model="newProject.team" class="form-select">
                <option value="">No team assigned</option>
                <option v-for="team in teams" :key="team.id" :value="team.name">
                  {{ team.name }}
                </option>
              </select>
            </div>
            <div class="form-group">
              <label for="start_date" class="form-label">Start Date</label>
              <input
                type="date"
                id="start_date"
                v-model="newProject.start_date"
                required
                class="form-input"
              />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="end_date" class="form-label">End Date</label>
              <input type="date" id="end_date" v-model="newProject.end_date" class="form-input" />
            </div>
            <div class="form-group">
              <label for="status" class="form-label">Status</label>
              <select id="status" v-model="newProject.status" required class="form-select">
                <option value="planning">Planning</option>
                <option value="in_progress">In Progress</option>
                <option value="completed">Completed</option>
                <option value="on_hold">On Hold</option>
                <option value="cancelled">Cancelled</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="priority" class="form-label">Priority</label>
              <select id="priority" v-model="newProject.priority" required class="form-select">
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
                <option value="critical">Critical</option>
              </select>
            </div>
            <div class="form-group">
              <label for="budget" class="form-label">Budget</label>
              <input
                type="number"
                id="budget"
                v-model="newProject.budget"
                step="0.01"
                class="form-input"
              />
            </div>
          </div>

          <div class="form-group">
            <label for="description" class="form-label">Description</label>
            <textarea
              id="description"
              v-model="newProject.description"
              rows="3"
              class="form-textarea"
            ></textarea>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="actual_cost" class="form-label">Actual Cost</label>
              <input
                type="number"
                id="actual_cost"
                v-model="newProject.actual_cost"
                step="0.01"
                class="form-input"
              />
            </div>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn">Cancel</button>
            <button type="submit" class="btn btn-primary" :disabled="loading">
              Create Project
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import type { Project } from '@/types/project'
import type { Client } from '@/types/client'
import type { Team } from '@/types/team'
import { ProjectService } from '@/services/ProjectService'
import { ClientService } from '@/services/ClientService'
import { TeamsService } from '@/services/TeamsService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const projectService = new ProjectService(api)
const clientService = new ClientService(api)
const teamsService = new TeamsService(api)

const projects = ref<Project[]>([])
const clients = ref<Client[]>([])
const teams = ref<Team[]>([])
const showAddModal = ref(false)
const loading = ref(true)

const newProject = ref<{
  name: string
  client: string
  team: string
  start_date: string
  end_date: string
  active: boolean
  description: string
  budget?: number
  actual_cost?: number
  status: 'planning' | 'in_progress' | 'completed' | 'on_hold' | 'cancelled'
  priority: 'low' | 'medium' | 'high' | 'critical'
}>({
  name: '',
  client: '',
  team: '',
  start_date: '',
  end_date: '',
  active: true,
  description: '',
  budget: undefined,
  actual_cost: undefined,
  status: 'planning',
  priority: 'medium',
})

const loadData = async () => {
  try {
    loading.value = true
    const [projectsData, clientsData, teamsData] = await Promise.all([
      projectService.getAllProjects(),
      clientService.getAllClients(),
      teamsService.getAllTeams(),
    ])
    projects.value = projectsData
    clients.value = clientsData
    teams.value = teamsData
  } catch (error) {
    console.error('Failed to load data:', error)
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadData()
})

const formatDate = (dateString?: string) => {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  })
}

const addProject = async () => {
  try {
    loading.value = true
    const project = await projectService.addProject({
      ...newProject.value,
      client_id: clients.value.find((c) => c.name === newProject.value.client)?.id || '',
      team_id: teams.value.find((t) => t.name === newProject.value.team)?.id,
    })
    projects.value.push(project)
    closeModal()
  } catch (error) {
    console.error('Failed to add project:', error)
  } finally {
    loading.value = false
  }
}

const editProject = async (project: Project) => {
  try {
    loading.value = true
    const updatedProject = await projectService.updateProject(project.id, {
      team: project.team,
      status: project.status,
      priority: project.priority,
      progress_percentage: project.progress_percentage,
      actual_cost: project.actual_cost,
      budget: project.budget,
      description: project.description,
      end_date: project.end_date,
    })
    const index = projects.value.findIndex((p) => p.id === project.id)
    if (index !== -1) {
      projects.value[index] = updatedProject
    }
  } catch (error) {
    console.error('Failed to update project:', error)
  } finally {
    loading.value = false
  }
}

const removeProject = async (id: string) => {
  try {
    loading.value = true
    await projectService.deleteProject(id)
    projects.value = projects.value.filter((p) => p.id !== id)
  } catch (error) {
    console.error('Failed to remove project:', error)
  } finally {
    loading.value = false
  }
}

const closeModal = () => {
  showAddModal.value = false
  newProject.value = {
    name: '',
    client: '',
    team: '',
    start_date: '',
    end_date: '',
    active: true,
    description: '',
    budget: undefined,
    actual_cost: undefined,
    status: 'planning',
    priority: 'medium',
  }
}
</script>

<style scoped>
.page-container {
  opacity: 0;
  animation: fadeIn var(--transition-base) forwards;
}

.actions {
  margin-bottom: var(--spacing-xl);
}

.table-wrapper {
  width: 100%;
  overflow-x: auto;
}

.name-cell {
  font-weight: 400;
  color: var(--color-heading);
}

.client-cell,
.team-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.progress-bar {
  width: 100%;
  height: 6px;
  background: var(--color-background-soft);
  border-radius: var(--radius-sm);
  overflow: hidden;
  position: relative;
}

.progress-fill {
  height: 100%;
  background: var(--color-heading);
  border-radius: var(--radius-sm);
  transition: width var(--transition-base);
}

.progress-text {
  position: absolute;
  right: 0;
  top: -1.25rem;
  font-size: var(--font-size-sm);
  color: var(--color-text);
  opacity: 0.8;
}

.date-cell {
  color: var(--color-text);
  opacity: 0.8;
  font-size: var(--font-size-sm);
}

.loading-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 200px;
}

.modal-header {
  margin-bottom: var(--spacing-xl);
}

.modal-form {
  margin-bottom: var(--spacing-xl);
}

.form-row {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: var(--spacing-lg);
  margin-bottom: var(--spacing-lg);
}

.form-group {
  margin-bottom: var(--spacing-lg);
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: var(--spacing-md);
}

@media (max-width: 768px) {
  .modal {
    width: 95%;
  }

  .form-row {
    grid-template-columns: 1fr;
    gap: var(--spacing-md);
  }

  .modal-actions {
    flex-direction: column;
  }

  .modal-actions .btn {
    width: 100%;
  }
}
</style>
