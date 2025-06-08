<template>
  <div class="page-container page-container-sm">
    <TitleBar title="Clients" subtitle="Xenoi" />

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
          <span>Add Client</span>
        </button>
      </div>

      <div class="list-container" v-if="!loading">
        <div class="table-wrapper">
          <table class="table">
            <thead>
              <tr>
                <th>Name</th>
                <th>Contact Person</th>
                <th>Email</th>
                <th>Industry</th>
                <th>Status</th>
                <th>Projects</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="client in clients" :key="client.id">
                <td class="name-cell">{{ client.name }}</td>
                <td>{{ client.primary_contact_person || '-' }}</td>
                <td class="email-cell">{{ client.primary_email || '-' }}</td>
                <td>{{ client.industry || '-' }}</td>
                <td>
                  <span :class="['badge', `badge-${client.status}`]">
                    {{ client.status }}
                  </span>
                </td>
                <td class="projects-cell">{{ (client as any).total_projects || 0 }}</td>
                <td class="actions-cell">
                  <button @click="editClient(client)" class="btn btn-secondary">Edit</button>
                  <button @click="removeClient(client.id)" class="btn btn-danger">Remove</button>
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
          <h2>Add New Client</h2>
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

        <form @submit.prevent="addClient" class="modal-body">
          <div class="form-group">
            <label for="name">Company Name</label>
            <input type="text" id="name" v-model="newClient.name" required />
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="contact_person">Contact Person</label>
              <input type="text" id="contact_person" v-model="newClient.primary_contact_person" />
            </div>
            <div class="form-group">
              <label for="email">Email</label>
              <input type="email" id="email" v-model="newClient.primary_email" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label for="industry">Industry</label>
              <input type="text" id="industry" v-model="newClient.industry" />
            </div>
            <div class="form-group">
              <label for="status">Status</label>
              <select id="status" v-model="newClient.status" required>
                <option value="prospect">Prospect</option>
                <option value="active">Active</option>
                <option value="paused">Paused</option>
                <option value="churned">Churned</option>
              </select>
            </div>
          </div>

          <div class="form-group" v-if="newClient.status === 'active'">
            <label for="engaged_date">Engaged Date</label>
            <input type="date" id="engaged_date" v-model="newClient.engaged_date" />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn btn-secondary">Cancel</button>
            <button type="submit" class="btn btn-primary" :disabled="loading">Add Client</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import type { Client, ClientStatus } from '@/types/client'
import { ClientService } from '@/services/ClientService'
import { DatabaseApi } from '@/integration/api/DatabaseApi'
import TitleBar from '@/components/TitleBar.vue'

const api = new DatabaseApi(import.meta.env.VITE_API_URL || 'http://localhost:3001')
const clientService = new ClientService(api)

const clients = ref<(Client & { total_projects?: number })[]>([])
const showAddModal = ref(false)
const loading = ref(true)

const newClient = ref<Omit<Client, 'id' | 'created_at' | 'updated_at'>>({
  name: '',
  primary_contact_person: '',
  primary_email: '',
  industry: '',
  status: 'prospect',
  engaged_date: undefined,
})

// Watch for status changes to set engaged date
watch(
  () => newClient.value.status,
  (newStatus) => {
    if (newStatus === 'active' && !newClient.value.engaged_date) {
      newClient.value.engaged_date = new Date().toISOString().split('T')[0]
    }
  },
)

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

const addClient = async () => {
  try {
    loading.value = true
    const client = await clientService.addClient(newClient.value)
    await loadClients() // Reload to get updated project counts
    closeModal()
  } catch (error) {
    console.error('Failed to add client:', error)
  } finally {
    loading.value = false
  }
}

const editClient = async (client: Client) => {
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
    primary_contact_person: '',
    primary_email: '',
    industry: '',
    status: 'prospect',
    engaged_date: undefined,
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

.email-cell {
  color: var(--color-text);
  opacity: 0.8;
  font-size: 0.875rem;
}

.projects-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.badge {
  padding: 0.25rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  font-weight: 500;
}

.badge-prospect {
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

.badge-churned {
  background: var(--color-danger-light);
  color: var(--color-danger);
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

  .actions-cell {
    flex-direction: column;
  }

  .modal-actions {
    flex-direction: column;
  }

  .modal-actions .btn {
    width: 100%;
  }
}
</style>
