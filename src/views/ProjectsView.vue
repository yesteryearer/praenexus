<template>
  <div class="projects">
    <TitleBar title="Projects" subtitle="pragma" />

    <div class="actions">
      <button @click="showAddModal = true" class="add-button">
        <span class="button-text">Add Project</span>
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
              <td class="team-cell">{{ project.team || '-' }}</td>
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
                <button @click="editProject" class="action-button edit">Edit</button>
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

    <div v-if="showAddModal" class="modal-overlay" @click="closeModal">
      <div class="modal" @click.stop>
        <div class="modal-header">
          <h2>Create New Project</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addProject" class="modal-form">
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
            <textarea
              id="description"
              v-model="newProject.description"
              rows="3"
              class="form-textarea"
            ></textarea>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="actual_cost">Actual Cost</label>
              <input type="number" id="actual_cost" v-model="newProject.actual_cost" step="0.01" />
            </div>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="cancel-button">Cancel</button>
            <button type="submit" class="submit-button" :disabled="loading">Create Project</button>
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

const editProject = () => {
  // TODO: Implement edit functionality with modal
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
.projects {
  padding: 2rem;
  color: var(--color-text);
  min-height: 100vh;
  background: var(--color-background);
}

.actions {
  margin-bottom: 2rem;
  display: flex;
  justify-content: flex-end;
}

.add-button {
  background: var(--color-background-soft);
  color: var(--color-text);
  border: 1px solid var(--color-border);
  padding: 0.75rem 1.5rem;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.3s ease;
  font-weight: 400;
}

.add-button:hover {
  background: var(--color-background-mute);
  transform: translateY(-1px);
}

.list-container {
  background: var(--color-background-soft);
  border-radius: 8px;
  overflow: hidden;
  border: 1px solid var(--color-border);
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
  border-top-color: var(--color-text);
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

.table-wrapper {
  overflow-x: auto;
}

table {
  width: 100%;
  border-collapse: collapse;
}

th {
  background: var(--color-background-mute);
  padding: 1rem;
  text-align: left;
  font-weight: 500;
  color: var(--color-heading);
  font-size: 0.875rem;
  border-bottom: 1px solid var(--color-border);
}

.table-row {
  border-bottom: 1px solid var(--color-border);
}

.table-row:hover {
  background: var(--color-background);
}

td {
  padding: 1rem;
  vertical-align: middle;
}

.name-cell {
  font-weight: 400;
  color: var(--color-heading);
}

.client-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.team-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.status-badge {
  padding: 0.25rem 0.5rem;
  border-radius: 2px;
  font-size: 0.75rem;
  font-weight: 400;
}

.status-badge.planning {
  background: rgba(156, 163, 175, 0.1);
  color: rgb(156, 163, 175);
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
  background: rgba(245, 158, 11, 0.1);
  color: rgb(245, 158, 11);
}

.status-badge.cancelled {
  background: rgba(239, 68, 68, 0.1);
  color: rgb(239, 68, 68);
}

.priority-badge {
  padding: 0.25rem 0.5rem;
  border-radius: 2px;
  font-size: 0.75rem;
  font-weight: 400;
}

.priority-badge.low {
  background: rgba(156, 163, 175, 0.1);
  color: rgb(156, 163, 175);
}

.priority-badge.medium {
  background: rgba(59, 130, 246, 0.1);
  color: rgb(59, 130, 246);
}

.priority-badge.high {
  background: rgba(245, 158, 11, 0.1);
  color: rgb(245, 158, 11);
}

.priority-badge.critical {
  background: rgba(239, 68, 68, 0.1);
  color: rgb(239, 68, 68);
}

.progress-cell {
  min-width: 120px;
}

.progress-bar {
  background: var(--color-background);
  border-radius: 4px;
  height: 8px;
  position: relative;
  overflow: hidden;
}

.progress-fill {
  background: rgb(59, 130, 246);
  height: 100%;
  transition: width 0.3s ease;
}

.progress-text {
  position: absolute;
  right: 0;
  top: -1.25rem;
  font-size: 0.75rem;
  color: var(--color-text);
  opacity: 0.8;
}

.date-cell {
  color: var(--color-text);
  opacity: 0.6;
  font-size: 0.875rem;
}

.actions-cell {
  display: flex;
  gap: 0.5rem;
}

.action-button {
  padding: 0.25rem 0.5rem;
  border: 1px solid var(--color-border);
  border-radius: 2px;
  cursor: pointer;
  font-size: 0.75rem;
  font-weight: 400;
  transition: all 0.2s ease;
  background: var(--color-background);
}

.action-button.edit {
  color: rgb(59, 130, 246);
}

.action-button.edit:hover {
  background: rgba(59, 130, 246, 0.1);
}

.action-button.delete {
  color: rgb(239, 68, 68);
}

.action-button.delete:hover {
  background: rgba(239, 68, 68, 0.1);
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.4);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
  backdrop-filter: blur(2px);
}

.modal {
  background: var(--color-background);
  border-radius: 8px;
  width: 100%;
  max-width: 600px;
  max-height: 90vh;
  overflow-y: auto;
  border: 1px solid var(--color-border);
}

.modal-header {
  padding: 1.5rem 1.5rem 1rem;
  border-bottom: 1px solid var(--color-border);
}

.modal-header h2 {
  margin: 0;
  font-size: 1.25rem;
  font-weight: 400;
  color: var(--color-heading);
}

.modal-accent {
  width: 40px;
  height: 2px;
  background: linear-gradient(90deg, var(--color-text), transparent);
  margin-top: 0.5rem;
  opacity: 0.4;
}

.modal-form {
  padding: 1.5rem;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
  color: var(--color-heading);
  font-weight: 400;
  font-size: 0.875rem;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 0.5rem;
  border: 1px solid var(--color-border);
  border-radius: 4px;
  background: var(--color-background);
  color: var(--color-text);
  transition: border-color 0.2s ease;
  font-size: 0.875rem;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  border-color: var(--color-text);
  outline: none;
}

.form-textarea {
  resize: vertical;
  min-height: 80px;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
  margin-top: 2rem;
  padding-top: 1rem;
  border-top: 1px solid var(--color-border);
}

.submit-button,
.cancel-button {
  padding: 0.5rem 1rem;
  border: 1px solid var(--color-border);
  border-radius: 4px;
  cursor: pointer;
  font-weight: 400;
  transition: all 0.2s ease;
  background: var(--color-background);
}

.submit-button {
  color: var(--color-text);
}

.submit-button:hover {
  background: var(--color-background-mute);
}

.submit-button:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.cancel-button {
  color: var(--color-text);
}

.cancel-button:hover {
  background: var(--color-background-mute);
}

@media (max-width: 768px) {
  .projects {
    padding: 1rem;
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .modal {
    margin: 1rem;
    max-width: none;
  }

  .actions-cell {
    flex-direction: column;
  }
}
</style>
