<template>
  <div class="teams">
    <TitleBar title="Teams" subtitle="synergoi" />

    <div class="actions">
      <button @click="showAddModal = true" class="add-button">
        <span class="button-text">Add Team</span>
      </button>
    </div>

    <div class="list-container" v-if="!loading">
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Active Members</th>
              <th>Total Projects</th>
              <th>Created</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="team in teams" :key="team.id" class="table-row">
              <td class="name-cell">{{ team.name }}</td>
              <td class="members-cell">{{ team.active_member_count }}</td>
              <td class="projects-cell">{{ team.total_projects_count }}</td>
              <td class="date-cell">{{ formatDate(team.created_at) }}</td>
              <td class="actions-cell">
                <button @click="editTeam(team)" class="action-button edit">Edit</button>
                <button @click="removeTeam(team.id)" class="action-button delete">Remove</button>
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
          <h2>Create New Team</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addTeam" class="modal-form">
          <div class="form-group">
            <label for="name">Team Name</label>
            <input type="text" id="name" v-model="newTeam.name" required />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="cancel-button">Cancel</button>
            <button type="submit" class="submit-button" :disabled="loading">Create Team</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import type { Team } from '@/types/team'
import { TeamsService } from '@/services/TeamsService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const teamsService = new TeamsService(api)
const teams = ref<Team[]>([])
const showAddModal = ref(false)
const loading = ref(true)

const newTeam = ref<
  Omit<Team, 'id' | 'created_at' | 'updated_at' | 'active_member_count' | 'total_projects_count'>
>({
  name: '',
})

const loadTeams = async () => {
  try {
    loading.value = true
    teams.value = await teamsService.getAllTeams()
  } catch (error) {
    console.error('Failed to load teams:', error)
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadTeams()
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

const addTeam = async () => {
  try {
    loading.value = true
    const team = await teamsService.addTeam(newTeam.value)
    teams.value.push(team)
    closeModal()
  } catch (error) {
    console.error('Failed to add team:', error)
  } finally {
    loading.value = false
  }
}

const editTeam = async (_team: Team) => {
  // TODO: Implement edit functionality
}

const removeTeam = async (id: string) => {
  try {
    loading.value = true
    await teamsService.deleteTeam(id)
    teams.value = teams.value.filter((t) => t.id !== id)
  } catch (error) {
    console.error('Failed to remove team:', error)
  } finally {
    loading.value = false
  }
}

const closeModal = () => {
  showAddModal.value = false
  newTeam.value = {
    name: '',
  }
}
</script>

<style scoped>
.teams {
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

.members-cell,
.projects-cell {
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

.form-group input {
  width: 100%;
  padding: 0.5rem;
  border: 1px solid var(--color-border);
  border-radius: 4px;
  background: var(--color-background);
  color: var(--color-text);
  transition: border-color 0.2s ease;
  font-size: 0.875rem;
}

.form-group input:focus {
  border-color: var(--color-text);
  outline: none;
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
  .teams {
    padding: 1rem;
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
