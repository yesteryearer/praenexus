<template>
  <div class="craftspeople">
    <div class="header">
      <h1>Craftspeople</h1>
      <div class="header-accent"></div>
    </div>
    
    <div class="actions">
      <button @click="showAddModal = true" class="add-button">
        <span class="button-text">Add Craftsperson</span>
      </button>
    </div>

    <div class="list-container">
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Title</th>
              <th>Skills</th>
              <th>Status</th>
              <th>Availability</th>
              <th>Performance</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="craftsperson in craftspeople" :key="craftsperson.id" class="table-row">
              <td class="name-cell">{{ craftsperson.name }} {{ craftsperson.surname }}</td>
              <td class="title-cell">{{ craftsperson.title }}</td>
              <td class="skills-cell">
                <div class="skills-container">
                  <span v-for="skill in craftsperson.skills" :key="skill" class="skill-tag">{{ skill }}</span>
                </div>
              </td>
              <td>
                <span :class="['status-badge', craftsperson.status.toLowerCase()]">
                  {{ craftsperson.status }}
                </span>
              </td>
              <td class="availability-cell">
                <div class="availability-info">
                  <span v-if="craftsperson.status === 'assigned' && craftsperson.assigned_until" class="availability-text">
                    Until {{ formatDate(craftsperson.assigned_until) }}
                  </span>
                  <span v-else-if="craftsperson.status === 'available'" class="availability-text available">
                    Available now
                  </span>
                  <span v-else-if="craftsperson.status === 'leave'" class="availability-text leave">
                    On leave
                  </span>
                  <span v-else class="availability-text">
                    Status pending
                  </span>
                </div>
              </td>
              <td class="performance-cell">
                <div class="performance-indicator">
                  <div class="performance-bar">
                    <div 
                      class="performance-fill" 
                      :style="{ width: (craftsperson.performance_score * 20) + '%' }"
                    ></div>
                  </div>
                  <span class="performance-score">{{ craftsperson.performance_score }}/5</span>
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

    <div v-if="showAddModal" class="modal-overlay" @click="closeModal">
      <div class="modal" @click.stop>
        <div class="modal-header">
          <h2>Add New Craftsperson</h2>
          <div class="modal-accent"></div>
        </div>
        
        <form @submit.prevent="addCraftsperson" class="modal-form">
          <div class="form-row">
            <div class="form-group">
              <label for="name">Name</label>
              <input type="text" id="name" v-model="newCraftsperson.name" required>
            </div>
            <div class="form-group">
              <label for="surname">Surname</label>
              <input type="text" id="surname" v-model="newCraftsperson.surname" required>
            </div>
          </div>

          <div class="form-group">
            <label for="email">Email</label>
            <input type="email" id="email" v-model="newCraftsperson.email" required>
          </div>

          <div class="form-group">
            <label for="title">Title</label>
            <input type="text" id="title" v-model="newCraftsperson.title" required>
          </div>

          <div class="form-group">
            <label for="skills">Skills</label>
            <input 
              type="text" 
              id="skills" 
              v-model="skillsInput" 
              placeholder="Enter skills separated by commas"
              @input="updateSkills"
            >
            <div class="skills-preview">
              <span v-for="skill in newCraftsperson.skills" :key="skill" class="skill-tag">{{ skill }}</span>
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
            <div class="form-group">
              <label for="performance">Performance Score</label>
              <input 
                type="number" 
                id="performance" 
                v-model="newCraftsperson.performance_score" 
                min="0" 
                max="5" 
                step="0.1"
              >
            </div>
          </div>

          <div class="form-group" v-if="newCraftsperson.status === 'assigned'">
            <label for="assigned_until">Assignment End Date</label>
            <input 
              type="date" 
              id="assigned_until" 
              v-model="newCraftsperson.assigned_until"
            >
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="cancel-button">Cancel</button>
            <button type="submit" class="submit-button">Add Craftsperson</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

interface Craftsperson {
  id: string
  name: string
  surname: string
  email: string
  title: string
  status: 'available' | 'assigned' | 'open' | 'leave'
  skills: string[]
  performance_score: number
  active: boolean
  current_project_count: number
  total_projects_completed: number
  assigned_until?: string
}

const craftspeople = ref<Craftsperson[]>([])
const showAddModal = ref(false)
const skillsInput = ref('')

const newCraftsperson = ref({
  name: '',
  surname: '',
  email: '',
  title: '',
  status: 'available' as 'available' | 'assigned' | 'open' | 'leave',
  skills: [] as string[],
  performance_score: 0,
  active: true,
  current_project_count: 0,
  total_projects_completed: 0,
  assigned_until: ''
})

const formatDate = (dateString: string) => {
  const date = new Date(dateString)
  return date.toLocaleDateString('en-US', { 
    month: 'short', 
    day: 'numeric', 
    year: 'numeric' 
  })
}

const updateSkills = () => {
  newCraftsperson.value.skills = skillsInput.value
    .split(',')
    .map(skill => skill.trim())
    .filter(skill => skill.length > 0)
}

const addCraftsperson = () => {
  const craftsperson: Craftsperson = {
    id: crypto.randomUUID(),
    ...newCraftsperson.value,
    assigned_until: newCraftsperson.value.assigned_until || undefined
  }
  craftspeople.value.push(craftsperson)
  closeModal()
}

const editCraftsperson = (craftsperson: Craftsperson) => {
  // TODO: Implement edit functionality
}

const removeCraftsperson = (id: string) => {
  craftspeople.value = craftspeople.value.filter(c => c.id !== id)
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
    performance_score: 0,
    active: true,
    current_project_count: 0,
    total_projects_completed: 0,
    assigned_until: ''
  }
  skillsInput.value = ''
}
</script>

<style scoped>
.craftspeople {
  padding: 2rem;
  color: var(--color-text);
  min-height: 100vh;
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
  height: 3px;
  background: linear-gradient(90deg, var(--color-text), transparent);
  margin-top: 0.5rem;
  opacity: 0.6;
}

.actions {
  margin-bottom: 2rem;
  display: flex;
  justify-content: flex-end;
}

.add-button {
  background: linear-gradient(135deg, #1a4a83, #2563eb);
  color: white;
  border: none;
  padding: 0.75rem 1.5rem;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.3s ease;
  font-weight: 500;
  box-shadow: 0 2px 8px rgba(37, 99, 235, 0.2);
}

.add-button:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 16px rgba(37, 99, 235, 0.3);
}

.list-container {
  background: var(--color-background-soft);
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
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
  padding: 1.25rem 1rem;
  text-align: left;
  font-weight: 600;
  color: var(--color-heading);
  font-size: 0.875rem;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  border-bottom: 2px solid var(--color-border);
}

.table-row {
  transition: all 0.2s ease;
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
  font-weight: 500;
  color: var(--color-heading);
}

.title-cell {
  color: var(--color-text);
  opacity: 0.8;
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
  border-radius: 4px;
  font-size: 0.75rem;
  border: 1px solid var(--color-border);
}

.status-badge {
  padding: 0.375rem 0.75rem;
  border-radius: 6px;
  font-size: 0.75rem;
  font-weight: 500;
  text-transform: uppercase;
  letter-spacing: 0.05em;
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
  font-weight: 500;
  opacity: 1;
}

.availability-text.leave {
  color: rgb(156, 163, 175);
  opacity: 0.7;
}

.performance-indicator {
  display: flex;
  align-items: center;
  gap: 0.5rem;
}

.performance-bar {
  width: 60px;
  height: 6px;
  background: var(--color-border);
  border-radius: 3px;
  overflow: hidden;
}

.performance-fill {
  height: 100%;
  background: linear-gradient(90deg, #ef4444, #f59e0b, #22c55e);
  transition: width 0.3s ease;
}

.performance-score {
  font-size: 0.75rem;
  color: var(--color-text);
  opacity: 0.7;
}

.actions-cell {
  display: flex;
  gap: 0.5rem;
}

.action-button {
  padding: 0.375rem 0.75rem;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 0.75rem;
  font-weight: 500;
  transition: all 0.2s ease;
}

.action-button.edit {
  background: rgba(59, 130, 246, 0.1);
  color: rgb(59, 130, 246);
}

.action-button.edit:hover {
  background: rgba(59, 130, 246, 0.2);
}

.action-button.delete {
  background: rgba(239, 68, 68, 0.1);
  color: rgb(239, 68, 68);
}

.action-button.delete:hover {
  background: rgba(239, 68, 68, 0.2);
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.6);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
  backdrop-filter: blur(4px);
}

.modal {
  background: var(--color-background);
  border-radius: 16px;
  width: 100%;
  max-width: 600px;
  max-height: 90vh;
  overflow-y: auto;
  box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
}

.modal-header {
  padding: 2rem 2rem 1rem;
  border-bottom: 1px solid var(--color-border);
}

.modal-header h2 {
  margin: 0;
  font-size: 1.5rem;
  font-weight: 500;
  color: var(--color-heading);
}

.modal-accent {
  width: 40px;
  height: 2px;
  background: linear-gradient(90deg, var(--color-text), transparent);
  margin-top: 0.5rem;
  opacity: 0.6;
}

.modal-form {
  padding: 2rem;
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
  font-weight: 500;
  font-size: 0.875rem;
}

.form-group input,
.form-group select {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid var(--color-border);
  border-radius: 8px;
  background: var(--color-background);
  color: var(--color-text);
  transition: border-color 0.2s ease;
  font-size: 0.875rem;
}

.form-group input:focus,
.form-group select:focus {
  border-color: rgb(59, 130, 246);
  outline: none;
  box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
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
  padding: 0.75rem 1.5rem;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-weight: 500;
  transition: all 0.2s ease;
}

.submit-button {
  background: linear-gradient(135deg, #1a4a83, #2563eb);
  color: white;
  box-shadow: 0 2px 8px rgba(37, 99, 235, 0.2);
}

.submit-button:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 16px rgba(37, 99, 235, 0.3);
}

.cancel-button {
  background: var(--color-background-mute);
  color: var(--color-text);
}

.cancel-button:hover {
  background: var(--color-border);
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