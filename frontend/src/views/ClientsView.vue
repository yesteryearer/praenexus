<template>
  <div class="view-section">
    <TitleBar title="Clients" subtitle="koinonos" />

    <div class="view-card">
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
                <th>Total Projects</th>
                <th>Active Projects</th>
                <th>Completed Projects</th>
                <th>Total Revenue</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="client in clients" :key="client.id">
                <td>{{ client.name }}</td>
                <td>{{ client.total_projects }}</td>
                <td>{{ client.active_projects }}</td>
                <td>{{ client.completed_projects }}</td>
                <td>${{ formatNumber(client.total_revenue) }}</td>
                <td>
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
      <div class="modal view-card" @click.stop>
        <div class="modal-header">
          <h2 class="view-heading">Create New Client</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addClient" class="modal-form">
          <div class="form-group">
            <label for="name" class="view-text">Client Name</label>
            <input type="text" id="name" v-model="newClient.name" required class="input" />
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="btn btn-secondary">Cancel</button>
            <button type="submit" class="btn btn-primary" :disabled="loading">Create Client</button>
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
  margin-bottom: var(--spacing-xl);
}

.table-wrapper {
  width: 100%;
  overflow-x: auto;
}

.modal-form {
  margin-bottom: var(--spacing-xl);
}

.form-group {
  margin-bottom: var(--spacing-lg);
}

.form-group label {
  display: block;
  margin-bottom: var(--spacing-sm);
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: var(--spacing-md);
}

@media (max-width: 768px) {
  .modal {
    width: 95%;
  }

  .modal-actions {
    flex-direction: column;
  }

  .btn {
    width: 100%;
  }
}
</style>
