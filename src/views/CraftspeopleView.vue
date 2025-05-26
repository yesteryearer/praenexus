<template>
  <div class="craftspeople">
    <TitleBar title="Craftspeople" subtitle="demopolis" />

    <div class="actions">
      <button @click="showAddModal = true" class="add-button">
        <span class="button-text">Add Craftsperson</span>
      </button>
    </div>

    <div class="list-container" v-if="!loading">
      <div class="table-wrapper">
        <table>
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
            <tr v-for="craftsperson in craftspeople" :key="craftsperson.id" class="table-row">
              <td class="name-cell">{{ craftsperson.name }} {{ craftsperson.surname }}</td>
              <td class="title-cell">{{ craftsperson.title }}</td>
              <td class="skills-cell">
                <div class="skills-container">
                  <span v-for="skill in craftsperson.skills" :key="skill" class="skill-tag">{{
                    skill
                  }}</span>
                </div>
              </td>
              <td>
                <span :class="['status-badge', craftsperson.status.toLowerCase()]">
                  {{ craftsperson.status }}
                </span>
              </td>
              <td class="availability-cell">
                <div class="availability-info">
                  <span
                    v-if="craftsperson.status === 'assigned' && craftsperson.assigned_until"
                    class="availability-text"
                  >
                    Until {{ formatDate(craftsperson.assigned_until) }}
                  </span>
                  <span
                    v-else-if="craftsperson.status === 'available'"
                    class="availability-text available"
                  >
                    Available now
                  </span>
                  <span v-else-if="craftsperson.status === 'leave'" class="availability-text leave">
                    On leave
                  </span>
                  <span v-else class="availability-text"> Status pending </span>
                </div>
              </td>
              <td class="actions-cell">
                <button @click="editCraftsperson(craftsperson)" class="action-button edit">
                  Edit
                </button>
                <button @click="removeCraftsperson(craftsperson.id)" class="action-button delete">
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
          <h2>Welcome a New Citizen</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addCraftsperson" class="modal-form">
          <div class="form-row">
            <div class="form-group">
              <label for="name">Name</label>
              <input type="text" id="name" v-model="newCraftsperson.name" required />
            </div>
            <div class="form-group">
              <label for="surname">Surname</label>
              <input type="text" id="surname" v-model="newCraftsperson.surname" required />
            </div>
          </div>

          <div class="form-group">
            <label for="email">Email</label>
            <input type="email" id="email" v-model="newCraftsperson.email" required />
          </div>

          <div class="form-group">
            <label for="title">Title</label>
            <input type="text" id="title" v-model="newCraftsperson.title" required />
          </div>

          <div class="form-group">
            <label for="skills">Skills</label>
            <input
              type="text"
              id="skills"
              v-model="skillsInput"
              placeholder="Enter skills separated by commas"
              @input="updateSkills"
            />
            <div class="skills-preview">
              <span v-for="skill in newCraftsperson.skills" :key="skill" class="skill-tag">{{
                skill
              }}</span>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="status">Status</label>
              <select id="status" v-model="newCraftsperson.status" required>
                <option value="available">Available</option>
                <option value="assigned">Assigned</option>
                <option value="open">Open</option>
                <option value="leave">Leave</option>
              </select>
            </div>
          </div>

          <div class="form-group" v-if="newCraftsperson.status === 'assigned'">
            <label for="assigned_until">Assignment End Date</label>
            <input type="date" id="assigned_until" v-model="newCraftsperson.assigned_until" />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="cancel-button">Cancel</button>
            <button type="submit" class="submit-button" :disabled="loading">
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
.craftspeople {
  padding: 2rem;
  color: var(--color-text);
  min-height: 100vh;
  background: var(--color-background);
}

.header {
  margin-bottom: 3rem;
  position: relative;
}

.header h1 {
  font-size: 2.5rem;
  font-weight: 300;
  color: var(--color-heading);
  margin: 0;
  letter-spacing: -0.02em;
}

.header-accent {
  width: 60px;
  height: 2px;
  background: linear-gradient(90deg, var(--color-text), transparent);
  margin-top: 0.5rem;
  opacity: 0.4;
}

.ethos {
  font-size: clamp(0.875rem, 2vw, 1rem);
  color: var(--color-text);
  opacity: 0.6;
  text-align: center;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  margin: 0;
  font-weight: 400;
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

.table-row:hover .title-cell {
  font-weight: 600;
}

td {
  padding: 1rem;
  vertical-align: middle;
}

.name-cell {
  font-weight: 400;
  color: var(--color-heading);
}

.title-cell {
  color: var(--color-text);
  opacity: 0.8;
  transition: font-weight 0.2s ease;
}

.skills-container {
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
}

.skill-tag {
  background: var(--color-background);
  color: var(--color-text);
  padding: 0.25rem 0.5rem;
  border-radius: 2px;
  font-size: 0.75rem;
  border: 1px solid var(--color-border);
}

.status-badge {
  padding: 0.25rem 0.5rem;
  border-radius: 2px;
  font-size: 0.75rem;
  font-weight: 400;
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
  margin-top: 0.5rem;
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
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
  .craftspeople {
    padding: 1rem;
  }

  .header h1 {
    font-size: 2rem;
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

  .skills-container {
    max-width: 200px;
  }
}
</style>
