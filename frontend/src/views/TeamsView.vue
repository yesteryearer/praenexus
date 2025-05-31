<template>
  <div class="page-container">
    <TitleBar title="Teams" subtitle="synergoi" />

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
          <span>Add Team</span>
        </button>
      </div>

      <div class="list-container" v-if="!loading">
        <div class="table-wrapper">
          <table class="table">
            <thead>
              <tr>
                <th>Name</th>
                <th>Status</th>
                <th>Active Members</th>
                <th>Formed</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <template v-for="team in teams" :key="team.id">
                <tr :class="{ expanded: expandedTeam === team.id }">
                  <td class="name-cell" @click="toggleTeamExpand(team.id)">
                    <div class="team-name">
                      {{ team.name }}
                      <svg
                        class="expand-icon"
                        :class="{ expanded: expandedTeam === team.id }"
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
                        <polyline points="6 9 12 15 18 9"></polyline>
                      </svg>
                    </div>
                  </td>
                  <td>
                    <span :class="['badge', `badge-${team.status}`]">
                      {{ team.status }}
                    </span>
                  </td>
                  <td class="members-cell">{{ team.active_member_count || 0 }}</td>
                  <td class="date-cell">{{ formatDate(team.formed_date) }}</td>
                  <td class="actions-cell">
                    <button @click="showTeamMembers(team)" class="btn btn-secondary">Members</button>
                    <button @click="editTeam(team)" class="btn btn-secondary">Edit</button>
                    <button @click="removeTeam(team.id)" class="btn btn-danger">Remove</button>
                  </td>
                </tr>
                <tr v-if="expandedTeam === team.id" class="expanded-content">
                  <td colspan="5">
                    <div class="team-details">
                      <div v-if="team.mandate" class="team-mandate">
                        <strong>Mandate:</strong> {{ team.mandate }}
                      </div>
                      <div class="team-members-preview">
                        <div v-if="teamMembersMap[team.id]?.length" class="members-grid">
                          <div
                            v-for="member in teamMembersMap[team.id]"
                            :key="member.id"
                            class="member-preview card"
                          >
                            <span class="member-name">{{ member.name }} {{ member.surname }}</span>
                            <span class="member-title">{{ member.title || 'No title' }}</span>
                          </div>
                        </div>
                        <div v-else class="no-members">No team members yet</div>
                      </div>
                    </div>
                  </td>
                </tr>
              </template>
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
          <h2>Create New Team</h2>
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

        <form @submit.prevent="addTeam" class="modal-body">
          <div class="form-group">
            <label for="name">Team Name</label>
            <input
              type="text"
              id="name"
              v-model="newTeam.name"
              required
            />
          </div>

          <div class="form-group">
            <label for="mandate">Mandate</label>
            <textarea
              id="mandate"
              v-model="newTeam.mandate"
              rows="3"
              placeholder="Team's purpose and goals..."
            ></textarea>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn btn-secondary">Cancel</button>
            <button
              type="submit"
              class="btn btn-primary"
              :disabled="!newTeam.name || loading"
            >
              Create Team
            </button>
          </div>
        </form>
      </div>
    </div>

    <div v-if="showMembersModal" class="modal-overlay" @click="closeMembersModal">
      <div class="modal" @click.stop>
        <div class="modal-header">
          <h2>{{ selectedTeam?.name }}</h2>
          <button @click="closeMembersModal" class="close-btn">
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
          <div class="members-list">
            <div v-for="member in teamMembers" :key="member.id" class="member-item">
              <div class="member-info">
                <span class="member-name">{{ member.name }} {{ member.surname }}</span>
                <span class="member-title">{{ member.title || 'No title' }}</span>
              </div>
              <button @click="removeTeamMember(member.id)" class="btn btn-danger btn-sm">
                Remove
              </button>
            </div>
          </div>

          <div class="add-member-section">
            <div class="form-group">
              <label for="craftsperson">Add Team Member</label>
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
                  {{ craftsperson.name }} {{ craftsperson.surname }} - {{ craftsperson.title || 'No title' }}
                </option>
              </select>
            </div>
            <button
              @click="addTeamMember"
              class="btn btn-primary"
              :disabled="!selectedCraftsperson"
            >
              Add Member
            </button>
          </div>

          <div class="modal-actions">
            <button @click="closeMembersModal" class="btn btn-secondary">Close</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import type { Team } from '@/types/team'
import type { Craftsperson } from '@/types/craftsperson'
import { TeamsService } from '@/services/TeamsService'
import { CraftspersonService } from '@/services/CraftspersonService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const teamsService = new TeamsService(api)
const craftspersonService = new CraftspersonService(api)

const teams = ref<(Team & { active_member_count?: number; active_project_count?: number })[]>([])
const showAddModal = ref(false)
const showMembersModal = ref(false)
const loading = ref(true)
const selectedTeam = ref<Team | null>(null)
const teamMembers = ref<Craftsperson[]>([])
const availableCraftspeople = ref<Craftsperson[]>([])
const selectedCraftsperson = ref('')
const expandedTeam = ref<string | null>(null)
const teamMembersMap = ref<Record<string, Craftsperson[]>>({})

const newTeam = ref<Omit<Team, 'id' | 'created_at' | 'updated_at' | 'formed_date' | 'status'>>({
  name: '',
  mandate: '',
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

const loadTeamMembers = async (teamId: string) => {
  try {
    const members = await teamsService.getTeamMembers(teamId)
    teamMembers.value = members
  } catch (error) {
    console.error('Failed to load team members:', error)
  }
}

const loadAvailableCraftspeople = async () => {
  try {
    await new Promise((resolve) => setTimeout(resolve, 100))
    const craftspeople = await craftspersonService.getAllCraftspeople()
    const query = `
      SELECT DISTINCT craftsperson_id
      FROM team_memberships
      WHERE left_date IS NULL
    `
    const result = await api.query<{ craftsperson_id: string }>(query)
    const activeTeamMemberIds = new Set(
      result.rows.map((row: { craftsperson_id: string }) => row.craftsperson_id),
    )

    availableCraftspeople.value = craftspeople.filter((c) => !activeTeamMemberIds.has(c.id))
  } catch (error) {
    console.error('Failed to load available craftspeople:', error)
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
    await loadTeams()
    closeModal()
  } catch (error) {
    console.error('Failed to add team:', error)
  } finally {
    loading.value = false
  }
}

const showTeamMembers = async (team: Team) => {
  selectedTeam.value = team
  showMembersModal.value = true
  await Promise.all([loadTeamMembers(team.id), loadAvailableCraftspeople()])
}

const addTeamMember = async () => {
  if (!selectedTeam.value || !selectedCraftsperson.value) return

  try {
    await teamsService.addTeamMember(selectedTeam.value.id, selectedCraftsperson.value)
    await loadTeamMembers(selectedTeam.value.id)
    await loadAvailableCraftspeople()
    await loadTeams()
    selectedCraftsperson.value = ''
  } catch (error) {
    console.error('Failed to add team member:', error)
  }
}

const removeTeamMember = async (craftspersonId: string) => {
  if (!selectedTeam.value) return

  try {
    await teamsService.removeTeamMember(selectedTeam.value.id, craftspersonId)
    await Promise.all([
      loadTeamMembers(selectedTeam.value.id),
      loadAvailableCraftspeople(),
      loadTeams(),
    ])
  } catch (error) {
    console.error('Failed to remove team member:', error)
  }
}

const editTeam = async (_team: Team) => {
  // TODO: Implement edit functionality
}

const removeTeam = async (id: string) => {
  try {
    loading.value = true
    await teamsService.deleteTeam(id)
    await loadTeams()
    await loadAvailableCraftspeople()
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
    mandate: '',
  }
}

const closeMembersModal = () => {
  showMembersModal.value = false
  selectedTeam.value = null
  teamMembers.value = []
  selectedCraftsperson.value = ''
}

const toggleTeamExpand = async (teamId: string) => {
  if (expandedTeam.value === teamId) {
    expandedTeam.value = null
  } else {
    expandedTeam.value = teamId
    if (!teamMembersMap.value[teamId]) {
      try {
        teamMembersMap.value[teamId] = await teamsService.getTeamMembers(teamId)
        await loadTeams()
      } catch (error) {
        console.error('Failed to load team members:', error)
      }
    }
  }
}
</script>

<style scoped>
.page-container {
  padding: var(--spacing-lg);
  min-height: 100vh;
  width: 100%;
  overflow: hidden;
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

.btn-sm {
  padding: var(--spacing-sm) var(--spacing-md);
  font-size: 0.75rem;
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

.actions-cell {
  display: flex;
  gap: var(--spacing-sm);
}

.name-cell {
  cursor: pointer;
}

.team-name {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  font-weight: 500;
}

.expand-icon {
  transition: transform var(--transition-base);
}

.expand-icon.expanded {
  transform: rotate(180deg);
}

.expanded-content {
  background: var(--color-background-soft);
}

.team-details {
  padding: var(--spacing-lg);
}

.team-mandate {
  margin-bottom: var(--spacing-lg);
  color: var(--color-text-secondary);
  font-size: 0.875rem;
}

.team-members-preview {
  margin-top: var(--spacing-lg);
}

.members-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: var(--spacing-md);
}

.member-preview {
  padding: var(--spacing-md);
  background: var(--color-background);
  border-radius: 8px;
  border: 1px solid var(--color-border);
}

.member-name {
  display: block;
  font-weight: 500;
  margin-bottom: var(--spacing-xs);
  color: var(--color-text);
}

.member-title {
  display: block;
  font-size: 0.875rem;
  color: var(--color-text-secondary);
}

.no-members {
  color: var(--color-text-secondary);
  text-align: center;
  padding: var(--spacing-xl);
}

.badge {
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  font-weight: 500;
}

.badge-forming {
  background: var(--color-info-light);
  color: var(--color-info);
}

.badge-active {
  background: var(--color-success-light);
  color: var(--color-success);
}

.badge-paused {
  background: var(--color-warning-light);
  color: var(--color-warning);
}

.badge-dissolved {
  background: var(--color-text-light);
  color: var(--color-text-secondary);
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
  font-family: inherit;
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
  min-height: 60px;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: var(--spacing-md);
  margin-top: var(--spacing-xl);
  padding-top: var(--spacing-lg);
  border-top: 1px solid var(--color-border);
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

.add-member-section {
  display: flex;
  gap: var(--spacing-md);
  align-items: flex-end;
  margin-bottom: var(--spacing-xl);
}

.add-member-section .form-group {
  flex: 1;
  margin-bottom: 0;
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

  .add-member-section {
    flex-direction: column;
    align-items: stretch;
  }

  .add-member-section .btn {
    width: 100%;
  }
}
</style>