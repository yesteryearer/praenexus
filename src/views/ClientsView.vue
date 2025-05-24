<template>
  <div class="clients">
    <h1>Clients</h1>
    <div class="actions">
      <button @click="showAddModal = true" class="add-button">Add Client</button>
    </div>
    <div class="list-container">
      <table>
        <thead>
          <tr>
            <th>Name</th>
            <th>Contact Person</th>
            <th>Email</th>
            <th>Phone</th>
            <th>Projects</th>
            <th>Status</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="client in clients" :key="client.id">
            <td>{{ client.name }}</td>
            <td>{{ client.contactPerson }}</td>
            <td>{{ client.email }}</td>
            <td>{{ client.phone }}</td>
            <td>{{ client.projects.length }}</td>
            <td>{{ client.status }}</td>
            <td>
              <button @click="editClient(client)" class="edit-button">Edit</button>
              <button @click="removeClient(client.id)" class="delete-button">Remove</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    <div v-if="showAddModal" class="modal">
      <div class="modal-content">
        <h2>Add New Client</h2>
        <form @submit.prevent="addClient">
          <div class="form-group">
            <label for="name">Client Name</label>
            <input type="text" id="name" v-model="newClient.name" required>
          </div>
          <div class="form-group">
            <label for="contactPerson">Contact Person</label>
            <input type="text" id="contactPerson" v-model="newClient.contactPerson" required>
          </div>
          <div class="form-group">
            <label for="email">Email</label>
            <input type="email" id="email" v-model="newClient.email" required>
          </div>
          <div class="form-group">
            <label for="phone">Phone</label>
            <input type="tel" id="phone" v-model="newClient.phone" required>
          </div>
          <div class="form-group">
            <label for="status">Status</label>
            <select id="status" v-model="newClient.status" required>
              <option value="Active">Active</option>
              <option value="Inactive">Inactive</option>
            </select>
          </div>
          <div class="modal-actions">
            <button type="submit" class="submit-button">Add</button>
            <button type="button" @click="showAddModal = false" class="cancel-button">Cancel</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'

interface Client {
  id: number
  name: string
  contactPerson: string
  email: string
  phone: string
  projects: string[]
  status: string
}

const clients = ref<Client[]>([])
const showAddModal = ref(false)
const newClient = ref({
  name: '',
  contactPerson: '',
  email: '',
  phone: '',
  projects: [],
  status: 'Active'
})

const addClient = () => {
  const client: Client = {
    id: Date.now(),
    ...newClient.value
  }
  clients.value.push(client)
  showAddModal.value = false
  newClient.value = {
    name: '',
    contactPerson: '',
    email: '',
    phone: '',
    projects: [],
    status: 'Active'
  }
}

const editClient = (client: Client) => {
  // TODO: Implement edit functionality
}

const removeClient = (id: number) => {
  clients.value = clients.value.filter(c => c.id !== id)
}
</script>

<style scoped>
.clients {
  padding: 2rem;
  color: var(--color-text);
}

.actions {
  margin-bottom: 1rem;
}

.add-button {
  background-color: rgb(20, 73, 131);
  color: var(--vt-c-white);
  padding: 0.5rem 1rem;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  transition: 0.4s;
}

.add-button:hover {
  background-color: hsla(160, 100%, 37%, 0.2);
}

.list-container {
  background: var(--color-background-soft);
  border-radius: 8px;
  box-shadow: 0 2px 4px var(--color-border);
  overflow: hidden;
}

table {
  width: 100%;
  border-collapse: collapse;
}

th, td {
  padding: 1rem;
  text-align: left;
  border-bottom: 1px solid var(--color-border);
}

th {
  background-color: var(--color-background-mute);
  font-weight: 600;
  color: var(--color-heading);
}

.edit-button, .delete-button {
  padding: 0.25rem 0.5rem;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  margin-right: 0.5rem;
  transition: 0.4s;
}

.edit-button {
  background-color: rgb(20, 73, 131);
  color: var(--vt-c-white);
}

.edit-button:hover {
  background-color: hsla(160, 100%, 37%, 0.2);
}

.delete-button {
  background-color: rgb(204, 88, 40);
  color: var(--vt-c-white);
}

.delete-button:hover {
  background-color: hsla(160, 100%, 37%, 0.2);
}

.modal {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background-color: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
}

.modal-content {
  background: var(--color-background);
  padding: 2rem;
  border-radius: 8px;
  width: 100%;
  max-width: 500px;
  color: var(--color-text);
}

.form-group {
  margin-bottom: 1rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
  color: var(--color-heading);
}

.form-group input,
.form-group select {
  width: 100%;
  padding: 0.5rem;
  border: 1px solid var(--color-border);
  border-radius: 4px;
  background: var(--color-background);
  color: var(--color-text);
}

.form-group input:focus,
.form-group select:focus {
  border-color: var(--color-border-hover);
  outline: none;
}

.modal-actions {
  display: flex;
  justify-content: flex-end;
  gap: 1rem;
  margin-top: 1rem;
}

.submit-button,
.cancel-button {
  padding: 0.5rem 1rem;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  transition: 0.4s;
}

.submit-button {
  background-color: rgb(20, 73, 131);
  color: var(--vt-c-white);
}

.submit-button:hover {
  background-color: hsla(160, 100%, 37%, 0.2);
}

.cancel-button {
  background-color: var(--color-background-mute);
  color: var(--color-text);
}

.cancel-button:hover {
  background-color: var(--color-border);
}
</style> 