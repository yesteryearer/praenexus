<template>
  <div class="view-section">
    <TitleBar title="Projects" subtitle="pragma" />

    <div class="view-card">
      <div class="actions">
        <button @click="showAddModal = true" class="add-button">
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
          <table>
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
              <tr v-for="project in projects" :key="project.id" class="table-row">
                <td class="name-cell">{{ project.name }}</td>
                <td class="client-cell">{{ project.client }}</td>
                <td class="team-cell">
                  <select
                    v-model="project.team"
                    @change="editProject(project)"
                    class="team-select"
                    :disabled="loading"
                  >
                    <option value="">No team assigned</option>
                    <option v-for="team in teams" :key="team.id" :value="team.name">
                      {{ team.name }}
                    </option>
                  </select>
                </td>
                <td>
                  <span :class="['status-badge', project.status.toLowerCase()]">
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
                  <span :class="['priority-badge', project.priority.toLowerCase()]">
                    {{ project.priority }}
                  </span>
                </td>
                <td class="date-cell">{{ formatDate(project.start_date) }}</td>
                <td class="date-cell">{{ formatDate(project.end_date) }}</td>
                <td class="actions-cell">
                  <button @click="editProject(project)" class="action-button edit">Edit</button>
                  <button @click="removeProject(project.id)" class="action-button delete">
                    Remove
                  </button>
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
      <div class="modal view-card" @click.stop>
        <div class="modal-header">
          <h2 class="view-heading">Create New Project</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addProject" class="modal-form">
          <div class="form-row">
            <div class="form-group">
              <label for="name" class="view-text">Project Name</label>
              <input
                type="text"
                id="name"
                v-model="newProject.name"
                required
                class="view-subtext"
              />
            </div>
            <div class="form-group">
              <label for="client" class="view-text">Client</label>
              <select id="client" v-model="newProject.client" required class="view-subtext">
                <option value="">Select a client</option>
                <option v-for="client in clients" :key="client.id" :value="client.name">
                  {{ client.name }}
                </option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="team" class="view-text">Team</label>
              <select id="team" v-model="newProject.team" class="view-subtext">
                <option value="">No team assigned</option>
                <option v-for="team in teams" :key="team.id" :value="team.name">
                  {{ team.name }}
                </option>
              </select>
            </div>
            <div class="form-group">
              <label for="start_date" class="view-text">Start Date</label>
              <input
                type="date"
                id="start_date"
                v-model="newProject.start_date"
                required
                class="view-subtext"
              />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="end_date" class="view-text">End Date</label>
              <input type="date" id="end_date" v-model="newProject.end_date" class="view-subtext" />
            </div>
            <div class="form-group">
              <label for="status" class="view-text">Status</label>
              <select id="status" v-model="newProject.status" required class="view-subtext">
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
              <label for="priority" class="view-text">Priority</label>
              <select id="priority" v-model="newProject.priority" required class="view-subtext">
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
                <option value="critical">Critical</option>
              </select>
            </div>
            <div class="form-group">
              <label for="budget" class="view-text">Budget</label>
              <input
                type="number"
                id="budget"
                v-model="newProject.budget"
                step="0.01"
                class="view-subtext"
              />
            </div>
          </div>

          <div class="form-group">
            <label for="description" class="view-text">Description</label>
            <textarea
              id="description"
              v-model="newProject.description"
              rows="3"
              class="form-textarea view-subtext"
            ></textarea>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="actual_cost" class="view-text">Actual Cost</label>
              <input
                type="number"
                id="actual_cost"
                v-model="newProject.actual_cost"
                step="0.01"
                class="view-subtext"
              />
            </div>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="close-button">Cancel</button>
            <button type="submit" class="add-button" :disabled="loading">Create Project</button>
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
.actions {
  margin-bottom: 2rem;
}

.add-button {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.25rem;
  background: var(--color-background-soft);
  border: 1px solid var(--color-border);
  border-radius: 8px;
  color: var(--color-heading);
  font-size: 0.95rem;
  cursor: pointer;
  transition: all 0.3s ease;
}

.add-button:hover {
  background: var(--color-background);
  transform: translateY(-2px);
}

.table-wrapper {
  width: 100%;
  overflow-x: auto;
}

table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 1rem;
}

th {
  text-align: left;
  padding: 1rem;
  font-weight: 400;
  color: var(--color-heading);
  border-bottom: 1px solid var(--color-border);
}

td {
  padding: 1rem;
  border-bottom: 1px solid var(--color-border);
}

.table-row {
  transition: background-color 0.3s ease;
}

.table-row:hover {
  background-color: var(--color-background-soft);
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

.team-select {
  width: 100%;
  padding: 0.5rem;
  border: 1px solid var(--color-border);
  border-radius: 6px;
  background: var(--color-background);
  color: var(--color-heading);
  font-size: 0.85rem;
}

.status-badge,
.priority-badge {
  display: inline-block;
  padding: 0.25rem 0.75rem;
  border-radius: 12px;
  font-size: 0.85rem;
  font-weight: 400;
}

.status-badge.planning {
  background: var(--color-background-soft);
  color: var(--color-text);
}

.status-badge.in_progress {
  background: rgba(59, 130, 246, 0.1);
  color: rgb(59, 130, 246);
}

.status-badge.completed {
  background: rgba(34, 197, 94, 0.1);
  color: rgb(34, 197, 94);
}

.status-badge.on_hold {
  background: rgba(234, 179, 8, 0.1);
  color: rgb(234, 179, 8);
}

.status-badge.cancelled {
  background: rgba(239, 68, 68, 0.1);
  color: rgb(239, 68, 68);
}

.priority-badge.low {
  background: var(--color-background-soft);
  color: var(--color-text);
}

.priority-badge.medium {
  background: rgba(234, 179, 8, 0.1);
  color: rgb(234, 179, 8);
}

.priority-badge.high {
  background: rgba(239, 68, 68, 0.1);
  color: rgb(239, 68, 68);
}

.priority-badge.critical {
  background: rgba(220, 38, 38, 0.1);
  color: rgb(220, 38, 38);
}

.progress-bar {
  width: 100%;
  height: 6px;
  background: var(--color-background-soft);
  border-radius: 3px;
  overflow: hidden;
  position: relative;
}

.progress-fill {
  height: 100%;
  background: var(--color-heading);
  border-radius: 3px;
  transition: width 0.3s ease;
}

.progress-text {
  position: absolute;
  right: 0;
  top: -1.25rem;
  font-size: 0.85rem;
  color: var(--color-text);
  opacity: 0.8;
}

.date-cell {
  color: var(--color-text);
  opacity: 0.8;
  font-size: 0.85rem;
}

.action-button {
  padding: 0.75rem 1.25rem;
  border-radius: 8px;
  font-size: 0.95rem;
  margin-right: 0.5rem;
  background: var(--color-background-soft);
  border: 1px solid var(--color-border);
  transition: all 0.3s ease;
}

.action-button.edit {
  color: var(--color-heading);
}

.action-button.delete {
  color: var(--color-text);
}

.action-button:hover {
  background: var(--color-background);
  transform: translateY(-2px);
}

.loading-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 200px;
}

.loading-spinner {
  width: 40px;
  height: 40px;
  border: 3px solid var(--color-border);
  border-top-color: var(--color-heading);
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
}

.modal {
  width: 90%;
  max-width: 800px;
  max-height: 90vh;
  overflow-y: auto;
}

.modal-header {
  margin-bottom: 2rem;
}

.modal-accent {
  width: 40px;
  height: 3px;
  background: var(--color-heading);
  margin-top: 0.5rem;
}

.modal-form {
  margin-bottom: 2rem;
}

.form-row {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 1.5rem;
  margin-bottom: 1.5rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
}

.form-group input,
.form-group select,
.form-textarea {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid var(--color-border);
  border-radius: 8px;
  background: var(--color-background);
  color: var(--color-heading);
  font-size: 0.95rem;
}

.form-textarea {
  resize: vertical;
  min-height: 100px;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
}

.close-button,
.add-button {
  padding: 0.75rem 1.5rem;
  border-radius: 8px;
  font-size: 0.95rem;
  transition: all 0.3s ease;
}

.close-button {
  background: var(--color-background-soft);
  color: var(--color-heading);
}

.add-button {
  background: var(--color-heading);
  color: var(--color-background);
}

.close-button:hover,
.add-button:hover {
  transform: translateY(-2px);
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

@media (max-width: 768px) {
  .modal {
    width: 95%;
  }

  .form-row {
    grid-template-columns: 1fr;
    gap: 1rem;
  }

  .modal-actions {
    flex-direction: column;
  }

  .close-button,
  .add-button {
    width: 100%;
  }
}
</style>
