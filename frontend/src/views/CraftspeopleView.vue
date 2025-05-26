<template>
  <div class="view-section">
    <TitleBar title="Craftspeople" subtitle="demopolis" />

    <div class="view-card card">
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
          <span>Add Craftsperson</span>
        </button>
      </div>

      <div class="list-container" v-if="!loading">
        <div class="table-wrapper">
          <table class="table">
            <thead>
              <tr>
                <th>Name</th>
                <th>Title</th>
                <th>Skills</th>
                <th>Status</th>
                <th>Availability</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="craftsperson in craftspeople" :key="craftsperson.id">
                <td>{{ craftsperson.name }} {{ craftsperson.surname }}</td>
                <td>{{ craftsperson.title }}</td>
                <td>
                  <div class="skills-container">
                    <span
                      v-for="skill in craftsperson.skills"
                      :key="skill"
                      class="badge badge-info"
                      >{{ skill }}</span
                    >
                  </div>
                </td>
                <td>
                  <span :class="['badge', `badge-${craftsperson.status.toLowerCase()}`]">
                    {{ craftsperson.status }}
                  </span>
                </td>
                <td>
                  <div class="availability-info">
                    <span
                      v-if="craftsperson.status === 'assigned' && craftsperson.assigned_until"
                      class="text-sm"
                    >
                      Until {{ formatDate(craftsperson.assigned_until) }}
                    </span>
                    <span
                      v-else-if="craftsperson.status === 'available'"
                      class="text-sm text-success"
                    >
                      Available now
                    </span>
                    <span v-else-if="craftsperson.status === 'leave'" class="text-sm text-muted">
                      On leave
                    </span>
                    <span v-else class="text-sm"> Status pending </span>
                  </div>
                </td>
                <td>
                  <button @click="editCraftsperson(craftsperson)" class="btn btn-secondary">
                    Edit
                  </button>
                  <button @click="removeCraftsperson(craftsperson.id)" class="btn btn-danger">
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
      <div class="modal" @click.stop>
        <div class="modal-header">
          <h2 class="heading-2">Welcome a New Citizen</h2>
          <div class="divider"></div>
        </div>

        <form @submit.prevent="addCraftsperson" class="modal-form">
          <div class="form-row">
            <div class="form-group">
              <label for="name" class="form-label">Name</label>
              <input
                type="text"
                id="name"
                v-model="newCraftsperson.name"
                required
                class="form-input"
              />
            </div>
            <div class="form-group">
              <label for="surname" class="form-label">Surname</label>
              <input
                type="text"
                id="surname"
                v-model="newCraftsperson.surname"
                required
                class="form-input"
              />
            </div>
          </div>

          <div class="form-group">
            <label for="email" class="form-label">Email</label>
            <input
              type="email"
              id="email"
              v-model="newCraftsperson.email"
              required
              class="form-input"
            />
          </div>

          <div class="form-group">
            <label for="title" class="form-label">Title</label>
            <input
              type="text"
              id="title"
              v-model="newCraftsperson.title"
              required
              class="form-input"
            />
          </div>

          <div class="form-group">
            <label for="skills" class="form-label">Skills</label>
            <input
              type="text"
              id="skills"
              v-model="skillsInput"
              placeholder="Enter skills separated by commas"
              @input="updateSkills"
              class="form-input"
            />
            <div class="skills-preview">
              <span v-for="skill in newCraftsperson.skills" :key="skill" class="badge badge-info">{{
                skill
              }}</span>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="status" class="form-label">Status</label>
              <select id="status" v-model="newCraftsperson.status" required class="form-select">
                <option value="available">Available</option>
                <option value="assigned">Assigned</option>
                <option value="open">Open</option>
                <option value="leave">Leave</option>
              </select>
            </div>
          </div>

          <div class="form-group" v-if="newCraftsperson.status === 'assigned'">
            <label for="assigned_until" class="form-label">Assignment End Date</label>
            <input
              type="date"
              id="assigned_until"
              v-model="newCraftsperson.assigned_until"
              class="form-input"
            />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn btn-secondary">Cancel</button>
            <button type="submit" class="btn btn-primary" :disabled="loading">
              Add Craftsperson
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import type { Craftsperson } from '@/types/craftsperson'
import { CraftspersonService } from '@/services/CraftspersonService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const craftspersonService = new CraftspersonService(api)
const craftspeople = ref<Craftsperson[]>([])
const showAddModal = ref(false)
const skillsInput = ref('')
const loading = ref(true)

const newCraftsperson = ref<Omit<Craftsperson, 'id' | 'created_at' | 'updated_at'>>({
  name: '',
  surname: '',
  email: '',
  title: '',
  status: 'available',
  skills: [],
  active: true,
  current_project_count: 0,
  total_projects_completed: 0,
  assigned_until: '',
})

const loadCraftspeople = async () => {
  try {
    loading.value = true
    craftspeople.value = await craftspersonService.getAllCraftspeople()
  } catch (error) {
    console.error('Failed to load craftspeople:', error)
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadCraftspeople()
})

const formatDate = (dateString: string) => {
  const date = new Date(dateString)
  return date.toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  })
}

const updateSkills = () => {
  newCraftsperson.value.skills = skillsInput.value
    .split(',')
    .map((skill) => skill.trim())
    .filter((skill) => skill.length > 0)
}

const addCraftsperson = async () => {
  try {
    loading.value = true
    const craftsperson = await craftspersonService.addCraftsperson(newCraftsperson.value)
    craftspeople.value.push(craftsperson)
    closeModal()
  } catch (error) {
    console.error('Failed to add craftsperson:', error)
  } finally {
    loading.value = false
  }
}

const editCraftsperson = async (_craftsperson: Craftsperson) => {
  // TODO: Implement edit functionality
}

const removeCraftsperson = async (id: string) => {
  try {
    loading.value = true
    await craftspersonService.deleteCraftsperson(id)
    craftspeople.value = craftspeople.value.filter((c) => c.id !== id)
  } catch (error) {
    console.error('Failed to remove craftsperson:', error)
  } finally {
    loading.value = false
  }
}

const closeModal = () => {
  showAddModal.value = false
  newCraftsperson.value = {
    name: '',
    surname: '',
    email: '',
    title: '',
    status: 'available',
    skills: [],
    active: true,
    current_project_count: 0,
    total_projects_completed: 0,
    assigned_until: '',
  }
  skillsInput.value = ''
}
</script>

<style scoped>
.view-section {
  padding: var(--spacing-lg);
  min-height: 100vh;
  background: transparent;
}

.view-card {
  background: var(--color-background);
  border-radius: 12px;
  border: 1px solid var(--color-border);
  overflow: hidden;
}

.actions {
  margin-bottom: var(--spacing-xl);
}

.add-craftsperson-button {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1rem;
  background: var(--color-background-soft);
  border: 1px solid var(--color-border);
  border-radius: 8px;
  color: var(--color-text);
  font-size: 0.875rem;
  cursor: pointer;
  transition: all 0.2s ease;
}

.add-craftsperson-button:hover {
  background: var(--color-background);
  border-color: var(--color-text);
}

.add-craftsperson-button svg {
  width: 16px;
  height: 16px;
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
  border-top-color: var(--color-text);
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

th {
  background: var(--color-background-mute);
  padding: 1rem 1.5rem;
  text-align: left;
  font-weight: 500;
  color: var(--color-text);
  font-size: 0.875rem;
  border-bottom: 1px solid var(--color-border);
  white-space: nowrap;
}

.table-row {
  border-bottom: 1px solid var(--color-border);
  transition: background-color 0.2s ease;
}

.table-row:hover {
  background: var(--color-background-mute);
}

td {
  padding: 1rem 1.5rem;
  vertical-align: middle;
  border-bottom: 1px solid var(--color-border);
}

.name-cell {
  font-weight: 500;
  color: var(--color-text);
}

.title-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.skills-container {
  display: flex;
  flex-wrap: wrap;
  gap: var(--spacing-xs);
}

.skill-tag {
  background: var(--color-background);
  color: var(--color-text);
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  border: 1px solid var(--color-border);
}

.status-badge {
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  font-weight: 500;
  text-transform: uppercase;
}

.status-badge.available {
  background: rgba(34, 197, 94, 0.1);
  color: rgb(34, 197, 94);
}

.status-badge.assigned {
  background: rgba(59, 130, 246, 0.1);
  color: rgb(59, 130, 246);
}

.status-badge.open {
  background: rgba(245, 158, 11, 0.1);
  color: rgb(245, 158, 11);
}

.status-badge.leave {
  background: rgba(156, 163, 175, 0.1);
  color: rgb(156, 163, 175);
}

.availability-cell {
  min-width: 120px;
}

.availability-info {
  display: flex;
  flex-direction: column;
}

.availability-text {
  font-size: 0.875rem;
  color: var(--color-text);
  opacity: 0.8;
}

.availability-text.available {
  color: rgb(34, 197, 94);
  opacity: 1;
}

.availability-text.leave {
  color: rgb(156, 163, 175);
  opacity: 0.7;
}

.actions-cell {
  display: flex;
  gap: 0.5rem;
}

.action-button {
  padding: 0.5rem 0.75rem;
  border-radius: 6px;
  font-size: 0.75rem;
  background: var(--color-background);
  border: 1px solid var(--color-border);
  color: var(--color-text);
  cursor: pointer;
  transition: all 0.2s ease;
}

.action-button:hover {
  background: var(--color-background-mute);
  border-color: var(--color-text);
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
  gap: var(--spacing-md);
}

.form-group {
  margin-bottom: var(--spacing-lg);
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
  color: var(--color-heading);
  font-weight: 400;
  font-size: 0.875rem;
}

.form-group input,
.form-group select {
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
.form-group select:focus {
  border-color: var(--color-text);
  outline: none;
}

.skills-preview {
  margin-top: var(--spacing-sm);
  display: flex;
  flex-wrap: wrap;
  gap: var(--spacing-xs);
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: var(--spacing-md);
  margin-top: var(--spacing-xl);
  padding-top: var(--spacing-md);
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

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

@media (max-width: 768px) {
  .view-section {
    padding: var(--spacing-md);
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .modal {
    margin: var(--spacing-md);
    max-width: none;
  }

  .actions-cell {
    flex-direction: column;
  }

  .skills-container {
    max-width: 200px;
  }
}
</style>
