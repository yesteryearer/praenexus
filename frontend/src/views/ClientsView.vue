<template>
  <div class="view-section">
    <TitleBar title="Clients" subtitle="koinonos" />

    <div class="view-card">
      <div class="actions">
        <button @click="showAddModal = true" class="add-button">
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
          <span>Add Client</span>
        </button>
      </div>

      <div class="list-container" v-if="!loading">
        <div class="table-wrapper">
          <table>
            <thead>
              <tr>
                <th>Name</th>
                <th>Total Projects</th>
                <th>Active Projects</th>
                <th>Completed Projects</th>
                <th>Total Revenue</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="client in clients" :key="client.id" class="table-row">
                <td class="name-cell">{{ client.name }}</td>
                <td class="number-cell">{{ client.total_projects }}</td>
                <td class="number-cell">{{ client.active_projects }}</td>
                <td class="number-cell">{{ client.completed_projects }}</td>
                <td class="number-cell">${{ formatNumber(client.total_revenue) }}</td>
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
    </div>

    <div v-if="showAddModal" class="modal-overlay" @click="closeModal">
      <div class="modal view-card" @click.stop>
        <div class="modal-header">
          <h2 class="view-heading">Create New Client</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addClient" class="modal-form">
          <div class="form-group">
            <label for="name" class="view-text">Client Name</label>
            <input type="text" id="name" v-model="newClient.name" required class="view-subtext" />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="close-button">Cancel</button>
            <button type="submit" class="add-button" :disabled="loading">Create Client</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import type { Client } from '@/types/client'
import { ClientService } from '@/services/ClientService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const clientService = new ClientService(api)
const clients = ref<Client[]>([])
const showAddModal = ref(false)
const loading = ref(true)

const newClient = ref<
  Omit<
    Client,
    | 'id'
    | 'created_at'
    | 'updated_at'
    | 'total_projects'
    | 'active_projects'
    | 'completed_projects'
    | 'total_revenue'
  >
>({
  name: '',
})

const loadClients = async () => {
  try {
    loading.value = true
    clients.value = await clientService.getAllClients()
  } catch (error) {
    console.error('Failed to load clients:', error)
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadClients()
})

const formatNumber = (num: number) => {
  return new Intl.NumberFormat('en-US', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(num)
}

const addClient = async () => {
  try {
    loading.value = true
    const client = await clientService.addClient(newClient.value)
    clients.value.push(client)
    closeModal()
  } catch (error) {
    console.error('Failed to add client:', error)
  } finally {
    loading.value = false
  }
}

const editClient = async (_client: Client) => {
  // TODO: Implement edit functionality
}

const removeClient = async (id: string) => {
  try {
    loading.value = true
    await clientService.deleteClient(id)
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
  }
}
</script>

<style scoped>
.actions {
  margin-bottom: 2rem;
}

.add-button {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.25rem;
  background: var(--color-background-soft);
  border: 1px solid var(--color-border);
  border-radius: 8px;
  color: var(--color-heading);
  font-size: 0.95rem;
  cursor: pointer;
  transition: all 0.3s ease;
}

.add-button:hover {
  background: var(--color-background);
  transform: translateY(-2px);
}

.table-wrapper {
  width: 100%;
  overflow-x: auto;
}

table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 1rem;
}

th {
  text-align: left;
  padding: 1rem;
  font-weight: 400;
  color: var(--color-heading);
  border-bottom: 1px solid var(--color-border);
}

td {
  padding: 1rem;
  border-bottom: 1px solid var(--color-border);
}

.table-row {
  transition: background-color 0.3s ease;
}

.table-row:hover {
  background-color: var(--color-background-soft);
}

.name-cell {
  font-weight: 400;
  color: var(--color-heading);
}

.number-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.action-button {
  padding: 0.75rem 1.25rem;
  border-radius: 8px;
  font-size: 0.95rem;
  margin-right: 0.5rem;
  transition: all 0.3s ease;
  background: var(--color-background-soft);
  border: 1px solid var(--color-border);
  color: var(--color-heading);
  cursor: pointer;
}

.action-button.edit {
  color: var(--color-heading);
}

.action-button.delete {
  color: var(--color-text);
}

.action-button:hover {
  background: var(--color-background);
  transform: translateY(-2px);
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
  border: 3px solid var(--color-border);
  border-top-color: var(--color-heading);
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
}

.modal {
  width: 90%;
  max-width: 600px;
  max-height: 90vh;
  overflow-y: auto;
}

.modal-header {
  margin-bottom: 2rem;
}

.modal-accent {
  width: 40px;
  height: 3px;
  background: var(--color-heading);
  margin-top: 0.5rem;
}

.modal-form {
  margin-bottom: 2rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
}

.form-group input {
  width: 100%;
  padding: 0.75rem;
  border: 1px solid var(--color-border);
  border-radius: 8px;
  background: var(--color-background);
  color: var(--color-heading);
  font-size: 0.95rem;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
}

.close-button,
.add-button {
  padding: 0.75rem 1.5rem;
  border-radius: 8px;
  font-size: 0.95rem;
  transition: all 0.3s ease;
}

.close-button {
  background: var(--color-background-soft);
  color: var(--color-heading);
}

.add-button {
  background: var(--color-heading);
  color: var(--color-background);
}

.close-button:hover,
.add-button:hover {
  transform: translateY(-2px);
}

@keyframes spin {
  to {
    transform: rotate(360deg);
  }
}

@media (max-width: 768px) {
  .modal {
    width: 95%;
  }

  .modal-actions {
    flex-direction: column;
  }

  .close-button,
  .add-button {
    width: 100%;
  }
}
</style>
