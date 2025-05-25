<template>
  <div class="clients">
    <TitleBar title="Clients" subtitle="koinonos" />

    <div class="actions">
      <button @click="showAddModal = true" class="add-button">
        <span class="button-text">Add Client</span>
      </button>
    </div>

    <div class="list-container" v-if="!loading">
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>Industry</th>
              <th>Projects</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="client in clients" :key="client.id" class="table-row">
              <td class="name-cell">{{ client.name }}</td>
              <td class="industry-cell">{{ client.industry }}</td>
              <td class="projects-cell">{{ client.projects.length }}</td>
              <td>
                <span :class="['status-badge', client.status.toLowerCase()]">
                  {{ client.status }}
                </span>
              </td>
              <td class="actions-cell">
                <button @click="editClient(client)" class="action-button edit">Edit</button>
                <button @click="removeClient(client.id)" class="action-button delete">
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
          <h2>Add New Client</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addClient" class="modal-form">
          <div class="form-group">
            <label for="name">Client Name</label>
            <input type="text" id="name" v-model="newClient.name" required />
          </div>

          <div class="form-group">
            <label for="industry">Industry</label>
            <input type="text" id="industry" v-model="newClient.industry" required />
          </div>

          <div class="form-group">
            <label for="status">Status</label>
            <select id="status" v-model="newClient.status" required>
              <option value="Active">Active</option>
              <option value="Inactive">Inactive</option>
              <option value="Prospect">Prospect</option>
            </select>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="cancel-button">Cancel</button>
            <button type="submit" class="submit-button" :disabled="loading">Add Client</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import TitleBar from '@/components/TitleBar.vue'

interface Client {
  id: string
  name: string
  industry: string
  status: string
  projects: string[]
}

const clients = ref<Client[]>([])
const showAddModal = ref(false)
const loading = ref(false)

const newClient = ref({
  name: '',
  industry: '',
  status: 'Active',
  projects: [],
})

const addClient = async () => {
  try {
    loading.value = true
    const client: Client = {
      id: Date.now().toString(),
      ...newClient.value,
    }
    clients.value.push(client)
    closeModal()
  } catch (error) {
    console.error('Failed to add client:', error)
  } finally {
    loading.value = false
  }
}

const editClient = (client: Client) => {
  // TODO: Implement edit functionality
}

const removeClient = async (id: string) => {
  try {
    loading.value = true
    clients.value = clients.value.filter((c) => c.id !== id)
  } catch (error) {
    console.error('Failed to remove client:', error)
  } finally {
    loading.value = false
  }
}

const closeModal = () => {
  showAddModal.value = false
  newClient.value = {
    name: '',
    industry: '',
    status: 'Active',
    projects: [],
  }
}
</script>

<style scoped>
.clients {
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
  border-radius: 12px;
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
  font-weight: 400;
  color: var(--color-heading);
}

.industry-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.projects-cell {
  text-align: center;
  color: var(--color-text);
  opacity: 0.8;
}

.status-badge {
  padding: 0.25rem 0.5rem;
  border-radius: 2px;
  font-size: 0.75rem;
  font-weight: 400;
}

.status-badge.active {
  background: rgba(34, 197, 94, 0.1);
  color: rgb(34, 197, 94);
}

.status-badge.inactive {
  background: rgba(156, 163, 175, 0.1);
  color: rgb(156, 163, 175);
}

.status-badge.prospect {
  background: rgba(245, 158, 11, 0.1);
  color: rgb(245, 158, 11);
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
  border-radius: 12px;
  width: 100%;
  max-width: 500px;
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
  .clients {
    padding: 1.5rem;
  }

  .actions-cell {
    flex-direction: column;
  }
}

@media (max-width: 480px) {
  .clients {
    padding: 1rem;
  }
}
</style>
