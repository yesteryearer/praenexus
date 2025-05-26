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
                <th>Active Members</th>
                <th>Total Projects</th>
                <th>Created</th>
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
                  <td class="members-cell">{{ team.active_member_count }}</td>
                  <td class="projects-cell">{{ team.total_projects_count }}</td>
                  <td class="date-cell">{{ formatDate(team.created_at) }}</td>
                  <td class="actions-cell">
                    <button @click="showTeamMembers(team)" class="btn">Members</button>
                    <button @click="editTeam(team)" class="btn">Edit</button>
                    <button @click="removeTeam(team.id)" class="btn">Remove</button>
                  </td>
                </tr>
                <tr v-if="expandedTeam === team.id" class="expanded-content">
                  <td colspan="5">
                    <div class="team-members-preview">
                      <div v-if="teamMembersMap[team.id]?.length" class="members-grid">
                        <div
                          v-for="member in teamMembersMap[team.id]"
                          :key="member.id"
                          class="member-preview card"
                        >
                          <span class="member-name">{{ member.name }} {{ member.surname }}</span>
                          <span class="member-title">{{ member.title }}</span>
                        </div>
                      </div>
                      <div v-else class="no-members">No team members yet</div>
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
      <div class="modal card" @click.stop>
        <div class="modal-header">
          <h2 class="heading-2">Create New Team</h2>
          <div class="divider"></div>
        </div>

        <div class="modal-content">
          <div class="form-group">
            <input
              type="text"
              id="name"
              v-model="newTeam.name"
              placeholder="Enter team name..."
              class="form-input"
              required
            />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn">Cancel</button>
            <button
              type="button"
              @click="addTeam"
              class="btn btn-primary"
              :disabled="!newTeam.name"
            >
              Create Team
            </button>
          </div>
        </div>
      </div>
    </div>

    <div v-if="showMembersModal" class="modal-overlay" @click="closeMembersModal">
      <div class="modal card" @click.stop>
        <div class="modal-header">
          <h2 class="heading-2">{{ selectedTeam?.name }}</h2>
          <div class="divider"></div>
        </div>

        <div class="modal-content">
          <div class="members-list">
            <div v-for="member in teamMembers" :key="member.id" class="member-item">
              <div class="member-info">
                <span class="member-name">{{ member.name }} {{ member.surname }}</span>
                <span class="member-title">{{ member.title }}</span>
              </div>
              <button @click="removeTeamMember(member.id)" class="btn">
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
                  <line x1="18" y1="6" x2="6" y2="18"></line>
                  <line x1="6" y1="6" x2="18" y2="18"></line>
                </svg>
              </button>
            </div>
          </div>

          <div class="add-member-section">
            <div class="form-group">
              <select
                id="craftsperson"
                v-model="selectedCraftsperson"
                class="form-select"
                @click="loadAvailableCraftspeople"
                @focus="loadAvailableCraftspeople"
              >
                <option value="">Add team member...</option>
                <option
                  v-for="craftsperson in availableCraftspeople"
                  :key="craftsperson.id"
                  :value="craftsperson.id"
                >
                  {{ craftsperson.name }} {{ craftsperson.surname }} - {{ craftsperson.title }}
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
        </div>

        <div class="modal-actions">
          <button @click="closeMembersModal" class="btn">Close</button>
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

const teams = ref<Team[]>([])
const showAddModal = ref(false)
const showMembersModal = ref(false)
const loading = ref(true)
const selectedTeam = ref<Team | null>(null)
const teamMembers = ref<Craftsperson[]>([])
const availableCraftspeople = ref<Craftsperson[]>([])
const selectedCraftsperson = ref('')
const expandedTeam = ref<string | null>(null)
const teamMembersMap = ref<Record<string, Craftsperson[]>>({})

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
      SELECT DISTINCT employee_id
      FROM team_members
      WHERE is_active = true
    `
    const result = await api.query<{ employee_id: string }>(query)
    const activeTeamMemberIds = new Set(
      result.rows.map((row: { employee_id: string }) => row.employee_id),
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

const removeTeamMember = async (memberId: string) => {
  if (!selectedTeam.value) return

  try {
    await teamsService.removeTeamMember(selectedTeam.value.id, memberId)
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
  cursor: pointer;
}

.team-name {
  display: flex;
  align-items: center;
  gap: var(--spacing-sm);
  font-weight: 400;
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

.team-members-preview {
  padding: var(--spacing-md);
}

.members-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: var(--spacing-md);
}

.member-preview {
  padding: var(--spacing-md);
}

.member-name {
  display: block;
  font-weight: 400;
  margin-bottom: var(--spacing-xs);
}

.member-title {
  display: block;
  font-size: var(--font-size-sm);
  color: var(--color-text);
  opacity: 0.8;
}

.no-members {
  color: var(--color-text);
  opacity: 0.6;
  text-align: center;
  padding: var(--spacing-xl);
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

.modal-content {
  margin-bottom: var(--spacing-xl);
}

.form-group {
  margin-bottom: var(--spacing-lg);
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
}

.add-member-section {
  display: flex;
  gap: var(--spacing-md);
  align-items: flex-start;
}

.add-member-section .form-group {
  flex: 1;
  margin-bottom: 0;
}

@media (max-width: 768px) {
  .add-member-section {
    flex-direction: column;
  }

  .add-member-section .btn {
    width: 100%;
  }

  .modal {
    width: 95%;
  }
}
</style>
