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
                    @change="updateProjectTeam(project)"
                    class="form-select-inline"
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
                      :style="{ width: `${calculateCompletionPercentage(project)}%` }"
                    ></div>
                    <span class="progress-text">{{ calculateCompletionPercentage(project) }}%</span>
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
                  <button @click="editProject(project)" class="btn btn-secondary">Edit</button>
                  <button @click="removeProject(project.id)" class="btn btn-danger">Remove</button>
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
      <div class="modal" @click.stop>
        <div class="modal-header">
          <h2>Create New Project</h2>
          <button @click="closeModal" class="close-btn">
            <svg
              xmlns="http://www.w3.org/2000/svg"
              width="20"
              height="20"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
              stroke-linejoin="round"
            >
              <line x1="18" y1="6" x2="6" y2="18"></line>
              <line x1="6" y1="6" x2="18" y2="18"></line>
            </svg>
          </button>
        </div>

        <form @submit.prevent="addProject" class="modal-body">
          <div class="form-row">
            <div class="form-group">
              <label for="name">Project Name</label>
              <input type="text" id="name" v-model="newProject.name" required />
            </div>
            <div class="form-group">
              <label for="client">Client</label>
              <select id="client" v-model="newProject.client" required>
                <option value="">Select a client</option>
                <option v-for="client in clients" :key="client.id" :value="client.name">
                  {{ client.name }}
                </option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="team">Team</label>
              <select id="team" v-model="newProject.team">
                <option value="">No team assigned</option>
                <option v-for="team in teams" :key="team.id" :value="team.name">
                  {{ team.name }}
                </option>
              </select>
            </div>
            <div class="form-group">
              <label for="start_date">Start Date</label>
              <input type="date" id="start_date" v-model="newProject.start_date" required />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="end_date">End Date</label>
              <input type="date" id="end_date" v-model="newProject.end_date" />
            </div>
            <div class="form-group">
              <label for="status">Status</label>
              <select id="status" v-model="newProject.status" required>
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
              <label for="priority">Priority</label>
              <select id="priority" v-model="newProject.priority" required>
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
                <option value="critical">Critical</option>
              </select>
            </div>
            <div class="form-group">
              <label for="budget">Budget</label>
              <input type="number" id="budget" v-model="newProject.budget" step="0.01" />
            </div>
          </div>

          <div class="form-group">
            <label for="description">Description</label>
            <textarea id="description" v-model="newProject.description" rows="3"></textarea>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="actual_cost">Actual Cost</label>
              <input type="number" id="actual_cost" v-model="newProject.actual_cost" step="0.01" />
            </div>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn btn-secondary">Cancel</button>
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

const calculateCompletionPercentage = (project: Project) => {
  if (!project.start_date || !project.end_date) {
    return 0
  }

  const startDate = new Date(project.start_date)
  const endDate = new Date(project.end_date)
  const currentDate = new Date()

  // If project hasn't started yet
  if (currentDate < startDate) {
    return 0
  }

  // If project is completed or past end date
  if (currentDate >= endDate || project.status === 'completed') {
    return 100
  }

  // Calculate percentage based on time elapsed
  const totalDays = Math.ceil((endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60 * 24))
  const elapsedDays = Math.ceil((currentDate.getTime() - startDate.getTime()) / (1000 * 60 * 60 * 24))

  const percentage = Math.round((elapsedDays / totalDays) * 100)

  // Ensure percentage is between 0 and 100
  return Math.max(0, Math.min(100, percentage))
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

const updateProjectTeam = async (project: Project) => {
  try {
    loading.value = true
    const updatedProject = await projectService.updateProject(project.id, {
      team: project.team,
    })
    const index = projects.value.findIndex((p) => p.id === project.id)
    if (index !== -1) {
      projects.value[index] = updatedProject
    }
  } catch (error) {
    console.error('Failed to update project team:', error)
  } finally {
    loading.value = false
  }
}

const editProject = async (project: Project) => {
  // TODO: Implement full edit functionality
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
  padding: var(--spacing-lg);
  min-height: 100vh;
  width: 100%;
  overflow: hidden;
  background: transparent;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
}

.card {
  background: var(--color-background);
  border-radius: 12px;
  border: 1px solid var(--color-border);
  overflow: hidden;
  padding: var(--spacing-xl);
}

.actions {
  margin-bottom: var(--spacing-xl);
}

.btn {
  display: inline-flex;
  align-items: center;
  gap: var(--spacing-sm);
  padding: var(--spacing-md) var(--spacing-lg);
  border: none;
  border-radius: 8px;
  font-size: 0.875rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  text-decoration: none;
}

.btn-primary {
  background: var(--color-primary);
  color: white;
}

.btn-primary:hover {
  background: var(--color-primary-dark);
}

.btn-secondary {
  background: var(--color-background-soft);
  color: var(--color-text);
  border: 1px solid var(--color-border);
}

.btn-secondary:hover {
  background: var(--color-background-mute);
}

.btn-danger {
  background: var(--color-danger);
  color: white;
}

.btn-danger:hover {
  background: var(--color-danger-dark);
}

.btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.list-container {
  overflow: hidden;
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
  border: 2px solid var(--color-border);
  border-top-color: var(--color-primary);
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

.table-wrapper {
  width: 100%;
  overflow-x: auto;
}

.table {
  width: 100%;
  border-collapse: collapse;
}

.table th {
  background: var(--color-background-mute);
  padding: var(--spacing-lg);
  text-align: left;
  font-weight: 600;
  color: var(--color-text-secondary);
  font-size: 0.875rem;
  border-bottom: 1px solid var(--color-border);
  white-space: nowrap;
}

.table td {
  padding: var(--spacing-lg);
  vertical-align: middle;
  border-bottom: 1px solid var(--color-border);
}

.table tr:hover {
  background: var(--color-background-soft);
}

.name-cell {
  font-weight: 500;
  color: var(--color-text);
}

.client-cell,
.team-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.form-select-inline {
  padding: var(--spacing-sm) var(--spacing-md);
  border: 1px solid var(--color-border);
  border-radius: 6px;
  background: var(--color-background);
  color: var(--color-text);
  font-size: 0.875rem;
  cursor: pointer;
  transition: border-color 0.2s ease;
}

.form-select-inline:focus {
  border-color: var(--color-primary);
  outline: none;
  box-shadow: 0 0 0 3px var(--color-primary-light);
}

.form-select-inline:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.badge {
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  font-weight: 500;
}

.badge-planning {
  background: var(--color-info-light);
  color: var(--color-info);
}

.badge-in_progress {
  background: var(--color-primary-light);
  color: var(--color-primary);
}

.badge-completed {
  background: var(--color-success-light);
  color: var(--color-success);
}

.badge-on_hold {
  background: var(--color-warning-light);
  color: var(--color-warning);
}

.badge-cancelled {
  background: var(--color-danger-light);
  color: var(--color-danger);
}

.badge-low {
  background: var(--color-success-light);
  color: var(--color-success);
}

.badge-medium {
  background: var(--color-info-light);
  color: var(--color-info);
}

.badge-high {
  background: var(--color-warning-light);
  color: var(--color-warning);
}

.badge-critical {
  background: var(--color-danger-light);
  color: var(--color-danger);
}

.progress-cell {
  position: relative;
  padding-top: 1.5rem !important;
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
  background: var(--color-primary);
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
  font-size: 0.875rem;
}

.actions-cell {
  display: flex;
  gap: var(--spacing-sm);
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
}

.modal {
  background: var(--color-background);
  border-radius: 12px;
  width: 100%;
  max-width: 600px;
  max-height: 90vh;
  overflow-y: auto;
  border: 1px solid var(--color-border);
  box-shadow:
    0 20px 25px -5px rgba(0, 0, 0, 0.1),
    0 10px 10px -5px rgba(0, 0, 0, 0.04);
}

.modal-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: var(--spacing-xl);
  border-bottom: 1px solid var(--color-border);
}

.modal-header h2 {
  margin: 0;
  font-size: 1.25rem;
  font-weight: 600;
  color: var(--color-text);
}

.close-btn {
  background: none;
  border: none;
  cursor: pointer;
  padding: var(--spacing-sm);
  color: var(--color-text-secondary);
  border-radius: 6px;
  transition: all 0.2s ease;
}

.close-btn:hover {
  background: var(--color-background-soft);
  color: var(--color-text);
}

.modal-body {
  padding: var(--spacing-xl);
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: var(--spacing-lg);
}

.form-group {
  margin-bottom: var(--spacing-lg);
}

.form-group label {
  display: block;
  margin-bottom: var(--spacing-sm);
  color: var(--color-text);
  font-weight: 500;
  font-size: 0.875rem;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: var(--spacing-md);
  border: 1px solid var(--color-border);
  border-radius: 8px;
  background: var(--color-background);
  color: var(--color-text);
  transition: border-color 0.2s ease;
  font-size: 0.875rem;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  border-color: var(--color-primary);
  outline: none;
  box-shadow: 0 0 0 3px var(--color-primary-light);
}

.form-group textarea {
  resize: vertical;
  min-height: 80px;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: var(--spacing-md);
  margin-top: var(--spacing-xl);
  padding-top: var(--spacing-lg);
  border-top: 1px solid var(--color-border);
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

@media (max-width: 768px) {
  .page-container {
    padding: var(--spacing-md);
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .modal {
    margin: var(--spacing-md);
    max-width: none;
  }

  .table td {
    padding: var(--spacing-md);
  }

  .actions-cell {
    flex-direction: column;
  }

  .modal-actions {
    flex-direction: column;
  }

  .modal-actions .btn {
    width: 100%;
  }
}
</style>
