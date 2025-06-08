<template>
  <div class="page-container page-container-sm">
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
                <th>Health</th>
                <th>Allocation</th>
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
                  <span :class="['badge', `badge-${project.status}`]">
                    {{ project.status }}
                  </span>
                </td>
                <td>
                  <span :class="['badge', `badge-health-${project.health}`]">
                    {{ project.health }}
                  </span>
                </td>
                <td class="allocation-cell">
                  <div class="allocation-info">
                    <div class="allocation-bar">
                      <div
                        class="allocation-fill"
                        :style="{ width: `${calculateAllocationPercentage(project)}%` }"
                      ></div>
                    </div>
                    <span class="allocation-text">
                      {{ project.current_allocation || 0 }} /
                      {{ project.required_total_allocation }}
                    </span>
                  </div>
                </td>
                <td>
                  <span :class="['badge', `badge-${project.priority}`]">
                    {{ project.priority }}
                  </span>
                </td>
                <td class="date-cell">{{ formatDate(project.start_date) }}</td>
                <td class="date-cell">{{ formatDate(project.end_date) || '-' }}</td>
                <td class="actions-cell">
                  <button @click="showProjectCraftspeople(project)" class="btn btn-secondary">
                    Craftspeople
                  </button>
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
              <label for="project_temporality">Project Type</label>
              <select id="project_temporality" v-model="newProject.project_temporality" required>
                <option value="finite">Finite</option>
                <option value="perpetual">Perpetual</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="start_date">Start Date</label>
              <input type="date" id="start_date" v-model="newProject.start_date" required />
            </div>
            <div class="form-group">
              <label for="end_date">End Date</label>
              <input
                type="date"
                id="end_date"
                v-model="newProject.end_date"
                :disabled="newProject.project_temporality === 'perpetual'"
                :required="newProject.project_temporality === 'finite'"
              />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="required_allocation">Required Total Allocation</label>
              <input
                type="number"
                id="required_allocation"
                v-model="newProject.required_total_allocation"
                step="0.01"
                min="0"
                max="10"
                required
              />
            </div>
            <div class="form-group">
              <label for="status">Status</label>
              <select id="status" v-model="newProject.status" required>
                <option value="primed">Primed</option>
                <option value="active">Active</option>
                <option value="paused">Paused</option>
                <option value="completed">Completed</option>
                <option value="abandoned">Abandoned</option>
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
          </div>

          <div class="form-group">
            <label for="description">Description</label>
            <textarea id="description" v-model="newProject.description" rows="3"></textarea>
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

    <div v-if="showCraftspeopleModal" class="modal-overlay" @click="closeCraftspeopleModal">
      <div class="modal" @click.stop>
        <div class="modal-header">
          <h2>{{ selectedProject?.name }} - Craftspeople</h2>
          <button @click="closeCraftspeopleModal" class="close-btn">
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

        <div class="modal-body">
          <div class="allocation-summary">
            <p class="allocation-summary-text">
              Current allocation: {{ calculateTotalAllocation() }} /
              {{ selectedProject?.required_total_allocation || 0 }}
            </p>
          </div>

          <div class="members-list">
            <div
              v-for="allocation in projectAllocations"
              :key="allocation.craftsperson.id"
              class="member-item"
            >
              <div class="member-info">
                <span class="member-name"
                  >{{ allocation.craftsperson.name }} {{ allocation.craftsperson.surname }}</span
                >
                <span class="member-title">{{ allocation.craftsperson.title || 'No title' }}</span>
                <span class="member-allocation"
                  >Allocation: {{ allocation.allocation * 100 }}%</span
                >
              </div>
              <button
                @click="removeCraftspersonFromProject(allocation.craftsperson.id)"
                class="btn btn-danger btn-sm"
              >
                Remove
              </button>
            </div>
          </div>

          <div class="add-member-section">
            <div class="form-group">
              <label for="craftsperson">Add Craftsperson</label>
              <select
                id="craftsperson"
                v-model="selectedCraftsperson"
                @click="loadAvailableCraftspeople"
                @focus="loadAvailableCraftspeople"
              >
                <option value="">Select a craftsperson...</option>
                <option
                  v-for="craftsperson in availableCraftspeople"
                  :key="craftsperson.id"
                  :value="craftsperson.id"
                >
                  {{ craftsperson.name }} {{ craftsperson.surname }} -
                  {{ craftsperson.title || 'No title' }}
                </option>
              </select>
            </div>
            <div class="form-group">
              <label for="allocation">Allocation %</label>
              <input
                type="number"
                id="allocation"
                v-model="newAllocation"
                min="0"
                max="100"
                step="5"
                placeholder="100"
              />
            </div>
            <button
              @click="addCraftspersonToProject"
              class="btn btn-primary"
              :disabled="!selectedCraftsperson || !newAllocation"
            >
              Add Craftsperson
            </button>
          </div>

          <div class="modal-actions">
            <button @click="closeCraftspeopleModal" class="btn btn-secondary">Close</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import type { Project, ProjectStatus, ProjectPriority, ProjectTemporality } from '@/types/project'
import type { Client } from '@/types/client'
import type { Team } from '@/types/team'
import type { Craftsperson } from '@/types/craftsperson'
import { ProjectService } from '@/services/ProjectService'
import { ClientService } from '@/services/ClientService'
import { TeamsService } from '@/services/TeamsService'
import { CraftspersonService } from '@/services/CraftspersonService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const projectService = new ProjectService(api)
const clientService = new ClientService(api)
const teamsService = new TeamsService(api)
const craftspersonService = new CraftspersonService(api)

const projects = ref<
  (Project & {
    client?: string
    team?: string
    current_allocation?: number
    craftspeople_count?: number
  })[]
>([])
const clients = ref<Client[]>([])
const teams = ref<Team[]>([])
const showAddModal = ref(false)
const showCraftspeopleModal = ref(false)
const loading = ref(true)
const selectedProject = ref<Project | null>(null)
const projectAllocations = ref<{ craftsperson: Craftsperson; allocation: number }[]>([])
const availableCraftspeople = ref<Craftsperson[]>([])
const selectedCraftsperson = ref('')
const newAllocation = ref(100)

const newProject = ref<{
  name: string
  client: string
  team: string
  start_date: string
  end_date: string
  description: string
  status: ProjectStatus
  priority: ProjectPriority
  project_temporality: ProjectTemporality
  required_total_allocation: number
}>({
  name: '',
  client: '',
  team: '',
  start_date: new Date().toISOString().split('T')[0],
  end_date: '',
  description: '',
  status: 'primed',
  priority: 'medium',
  project_temporality: 'finite',
  required_total_allocation: 1.0,
})

// Watch for project temporality changes
watch(
  () => newProject.value.project_temporality,
  (newType) => {
    if (newType === 'perpetual') {
      newProject.value.end_date = ''
    }
  },
)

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

const calculateAllocationPercentage = (project: Project & { current_allocation?: number }) => {
  const current = project.current_allocation || 0
  const required = project.required_total_allocation || 1
  const percentage = (current / required) * 100
  return Math.min(100, Math.round(percentage))
}

const addProject = async () => {
  try {
    loading.value = true
    const project = await projectService.addProject({
      ...newProject.value,
      client_id: clients.value.find((c) => c.name === newProject.value.client)?.id || '',
      team_id: teams.value.find((t) => t.name === newProject.value.team)?.id,
    })
    await loadData() // Reload to get updated data with relationships
    closeModal()
  } catch (error) {
    console.error('Failed to add project:', error)
  } finally {
    loading.value = false
  }
}

const updateProjectTeam = async (project: Project & { team?: string }) => {
  try {
    loading.value = true
    await projectService.updateProject(project.id, {
      team: project.team,
    })
    await loadData()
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

const loadProjectAllocations = async (projectId: string) => {
  try {
    const allocations = await projectService.getProjectAllocations(projectId)
    const craftspeopleData = await Promise.all(
      allocations.map(async (allocation) => {
        const craftspeople = await craftspersonService.getAllCraftspeople()
        const craftsperson = craftspeople.find((c) => c.id === allocation.craftsperson_id)
        return {
          craftsperson: craftsperson!,
          allocation: allocation.allocation,
        }
      }),
    )
    projectAllocations.value = craftspeopleData.filter((a) => a.craftsperson)
  } catch (error) {
    console.error('Failed to load project allocations:', error)
  }
}

const loadAvailableCraftspeople = async () => {
  try {
    const craftspeople = await craftspersonService.getAllCraftspeople()
    const allocatedIds = projectAllocations.value.map((a) => a.craftsperson.id)
    availableCraftspeople.value = craftspeople.filter((c) => !allocatedIds.includes(c.id))
  } catch (error) {
    console.error('Failed to load available craftspeople:', error)
  }
}

const showProjectCraftspeople = async (project: Project) => {
  selectedProject.value = project
  showCraftspeopleModal.value = true
  await Promise.all([loadProjectAllocations(project.id), loadAvailableCraftspeople()])
}

const addCraftspersonToProject = async () => {
  if (!selectedProject.value || !selectedCraftsperson.value || !newAllocation.value) return

  try {
    await projectService.addProjectAllocation(
      selectedProject.value.id,
      selectedCraftsperson.value,
      newAllocation.value / 100,
    )
    await loadProjectAllocations(selectedProject.value.id)
    await loadAvailableCraftspeople()
    await loadData() // Refresh projects to update allocation info
    selectedCraftsperson.value = ''
    newAllocation.value = 100
  } catch (error) {
    console.error('Failed to add craftsperson to project:', error)
  }
}

const removeCraftspersonFromProject = async (craftspersonId: string) => {
  if (!selectedProject.value) return

  try {
    await projectService.removeProjectAllocation(selectedProject.value.id, craftspersonId)
    await Promise.all([
      loadProjectAllocations(selectedProject.value.id),
      loadAvailableCraftspeople(),
      loadData(),
    ])
  } catch (error) {
    console.error('Failed to remove craftsperson from project:', error)
  }
}

const calculateTotalAllocation = () => {
  return projectAllocations.value.reduce((sum, a) => sum + a.allocation, 0).toFixed(2)
}

const closeCraftspeopleModal = () => {
  showCraftspeopleModal.value = false
  selectedProject.value = null
  projectAllocations.value = []
  selectedCraftsperson.value = ''
  newAllocation.value = 100
}

const closeModal = () => {
  showAddModal.value = false
  newProject.value = {
    name: '',
    client: '',
    team: '',
    start_date: new Date().toISOString().split('T')[0],
    end_date: '',
    description: '',
    status: 'primed',
    priority: 'medium',
    project_temporality: 'finite',
    required_total_allocation: 1.0,
  }
}
</script>

<style scoped>
.page-container {
  opacity: 0;
  animation: fadeIn var(--transition-base) forwards;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
  min-height: 100vh;
  width: 100%;
  overflow: hidden;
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
  margin-right: var(--spacing-sm);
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

.type-badge {
  font-size: 0.75rem;
  color: var(--color-text-secondary);
  text-transform: capitalize;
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

.badge-primed {
  background: var(--color-info-light);
  color: var(--color-info);
}

.badge-active {
  background: var(--color-primary-light);
  color: var(--color-primary);
}

.badge-paused {
  background: var(--color-warning-light);
  color: var(--color-warning);
}

.badge-completed {
  background: var(--color-success-light);
  color: var(--color-success);
}

.badge-abandoned {
  background: var(--color-danger-light);
  color: var(--color-danger);
}

.badge-health-thriving {
  background: var(--color-success-light);
  color: var(--color-success);
}

.badge-health-healthy {
  background: var(--color-primary-light);
  color: var(--color-primary);
}

.badge-health-struggling {
  background: var(--color-warning-light);
  color: var(--color-warning);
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

.allocation-cell {
  min-width: 150px;
}

.allocation-info {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xs);
}

.allocation-bar {
  width: 100%;
  height: 6px;
  background: var(--color-background-soft);
  border-radius: var(--radius-sm);
  overflow: hidden;
  position: relative;
}

.allocation-fill {
  height: 100%;
  background: var(--color-primary);
  border-radius: var(--radius-sm);
  transition: width var(--transition-base);
}

.allocation-text {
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
  max-width: 700px;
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

.form-group input:disabled,
.form-group select:disabled {
  opacity: 0.5;
  cursor: not-allowed;
  background: var(--color-background-soft);
}

.form-group textarea {
  resize: vertical;
  min-height: 80px;
}

.form-hint {
  display: block;
  margin-top: var(--spacing-xs);
  font-size: 0.75rem;
  color: var(--color-text-secondary);
}

.members-list {
  margin-bottom: var(--spacing-xl);
}

.member-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: var(--spacing-md);
  border-bottom: 1px solid var(--color-border);
}

.member-info {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xs);
}

.member-name {
  font-weight: 500;
  color: var(--color-text);
}

.member-title {
  font-size: 0.875rem;
  color: var(--color-text-secondary);
}

.member-allocation {
  font-size: 0.875rem;
  color: var(--color-primary);
}

.allocation-summary {
  padding: var(--spacing-lg);
  background: var(--color-background-soft);
  border-radius: 8px;
  margin-bottom: var(--spacing-xl);
}

.allocation-summary-text {
  margin: 0;
  font-weight: 500;
  color: var(--color-text);
}

.add-member-section {
  display: grid;
  grid-template-columns: 2fr 1fr auto;
  gap: var(--spacing-md);
  align-items: flex-end;
  margin-bottom: var(--spacing-xl);
}

.add-member-section .form-group {
  margin-bottom: 0;
}

.btn-sm {
  padding: var(--spacing-sm) var(--spacing-md);
  font-size: 0.75rem;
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

  .table {
    font-size: 0.875rem;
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

  .add-member-section {
    grid-template-columns: 1fr;
    align-items: stretch;
  }

  .add-member-section .btn {
    width: 100%;
  }
}
</style>
