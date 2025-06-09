<template>
  <div class="page-container page-container-sm">
    <TitleBar title="Craftspeople" subtitle="demopolis" />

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
                <th>Employment</th>
                <th>Status</th>
                <th>Availability</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="craftsperson in craftspeople" :key="craftsperson.id">
                <td>{{ craftsperson.name }} {{ craftsperson.surname }}</td>
                <td>{{ craftsperson.title || '-' }}</td>
                <td>
                  <span v-if="craftsperson.employment_type" class="employment-type">
                    {{ formatEmploymentType(craftsperson.employment_type) }}
                  </span>
                  <span v-else>-</span>
                </td>
                <td>
                  <span :class="['badge', `badge-${craftsperson.status}`]">
                    {{ craftsperson.status }}
                  </span>
                </td>
                <td>
                  <div class="availability-info">
                    <span
                      v-if="craftsperson.status === 'assigned' && craftsperson.unavailable_until"
                      class="text-sm"
                    >
                      Until {{ formatDate(craftsperson.unavailable_until) }}
                    </span>
                    <span
                      v-else-if="craftsperson.status === 'available'"
                      class="text-sm text-success"
                    >
                      Now
                    </span>
                    <span v-else-if="craftsperson.status === 'leave'" class="text-sm text-muted">
                      On leave
                    </span>
                    <span
                      v-else-if="craftsperson.status === 'onboarding'"
                      class="text-sm text-info"
                    >
                      Onboarding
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
          <h2>Welcome a New Craftsperson</h2>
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

        <form @submit.prevent="addCraftsperson" class="modal-body">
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
            <input type="text" id="title" v-model="newCraftsperson.title" />
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="employment_type">Employment Type</label>
              <select id="employment_type" v-model="newCraftsperson.employment_type">
                <option value="">Select type</option>
                <option value="full_time">Full Time</option>
                <option value="part_time">Part Time</option>
                <option value="intern">Intern</option>
                <option value="outsourced">Outsourced</option>
              </select>
            </div>
            <div class="form-group">
              <label for="hire_date">Hire Date</label>
              <input type="date" id="hire_date" v-model="newCraftsperson.hire_date" required />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="status">Status</label>
              <select id="status" v-model="newCraftsperson.status" required>
                <option value="available">Available</option>
                <option value="assigned">Assigned</option>
                <option value="onboarding">Onboarding</option>
                <option value="leave">Leave</option>
              </select>
            </div>
          </div>

          <div
            class="form-group"
            v-if="newCraftsperson.status === 'assigned' || newCraftsperson.status === 'leave'"
          >
            <label for="unavailable_until">Unavailable Until</label>
            <input type="date" id="unavailable_until" v-model="newCraftsperson.unavailable_until" />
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
import { ref, onMounted, onActivated } from 'vue'
import type { Craftsperson, EmploymentType } from '@/types/craftsperson'
import { CraftspersonService } from '@/services/CraftspersonService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const craftspersonService = new CraftspersonService(api)
const craftspeople = ref<Craftsperson[]>([])
const showAddModal = ref(false)
const loading = ref(true)

const newCraftsperson = ref<Omit<Craftsperson, 'id' | 'created_at' | 'updated_at'>>({
  name: '',
  surname: '',
  email: '',
  title: '',
  status: 'available',
  employment_type: undefined,
  hire_date: new Date().toISOString().split('T')[0],
  unavailable_until: undefined,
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

onActivated(() => {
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

const formatEmploymentType = (type: EmploymentType) => {
  const typeMap: Record<EmploymentType, string> = {
    full_time: 'Full Time',
    part_time: 'Part Time',
    intern: 'Intern',
    outsourced: 'Outsourced',
    resigned: 'Resigned',
  }
  return typeMap[type] || type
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
    employment_type: undefined,
    hire_date: new Date().toISOString().split('T')[0],
    unavailable_until: undefined,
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

.employment-type {
  font-size: 0.875rem;
  color: var(--color-text-secondary);
}

.badge {
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  font-weight: 500;
}

.badge-available {
  background: var(--color-success-light);
  color: var(--color-success);
}

.badge-assigned {
  background: var(--color-primary-light);
  color: var(--color-primary);
}

.badge-onboarding {
  background: var(--color-info-light);
  color: var(--color-info);
}

.badge-leave {
  background: var(--color-text-light);
  color: var(--color-text-secondary);
}

.availability-info {
  display: flex;
  flex-direction: column;
}

.text-sm {
  font-size: 0.875rem;
}

.text-success {
  color: var(--color-success);
}

.text-info {
  color: var(--color-info);
}

.text-muted {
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
.form-group select {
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
.form-group select:focus {
  border-color: var(--color-primary);
  outline: none;
  box-shadow: 0 0 0 3px var(--color-primary-light);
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
}
</style>
