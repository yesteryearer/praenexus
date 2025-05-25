<template>
  <div class="metadata">
    <TitleBar title="Metadata" subtitle="metagnosis" />

    <div class="actions">
      <button @click="showAddModal = true" class="add-button">
        <span class="button-text">Add Metadata</span>
      </button>
    </div>

    <div class="list-container" v-if="!loading">
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Key</th>
              <th>Value</th>
              <th>Type</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in metadata" :key="item.id" class="table-row">
              <td class="key-cell">{{ item.key }}</td>
              <td class="value-cell">{{ item.value }}</td>
              <td class="type-cell">{{ item.type }}</td>
              <td class="actions-cell">
                <button @click="editMetadata(item)" class="action-button edit">Edit</button>
                <button @click="removeMetadata(item.id)" class="action-button delete">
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
          <h2>Add New Metadata</h2>
          <div class="modal-accent"></div>
        </div>

        <form @submit.prevent="addMetadata" class="modal-form">
          <div class="form-group">
            <label for="key">Key</label>
            <input type="text" id="key" v-model="newMetadata.key" required />
          </div>

          <div class="form-group">
            <label for="value">Value</label>
            <input type="text" id="value" v-model="newMetadata.value" required />
          </div>

          <div class="form-group">
            <label for="type">Type</label>
            <select id="type" v-model="newMetadata.type" required>
              <option value="string">String</option>
              <option value="number">Number</option>
              <option value="boolean">Boolean</option>
              <option value="json">JSON</option>
            </select>
          </div>

          <div class="modal-actions">
            <button type="button" @click="closeModal" class="cancel-button">Cancel</button>
            <button type="submit" class="submit-button" :disabled="loading">Add Metadata</button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import TitleBar from '@/components/TitleBar.vue'

interface Metadata {
  id: string
  key: string
  value: string
  type: string
}

const metadata = ref<Metadata[]>([])
const showAddModal = ref(false)
const loading = ref(false)

const newMetadata = ref({
  key: '',
  value: '',
  type: 'string',
})

const addMetadata = async () => {
  try {
    loading.value = true
    const item: Metadata = {
      id: Date.now().toString(),
      ...newMetadata.value,
    }
    metadata.value.push(item)
    closeModal()
  } catch (error) {
    console.error('Failed to add metadata:', error)
  } finally {
    loading.value = false
  }
}

const editMetadata = (item: Metadata) => {
  // TODO: Implement edit functionality
}

const removeMetadata = async (id: string) => {
  try {
    loading.value = true
    metadata.value = metadata.value.filter((m) => m.id !== id)
  } catch (error) {
    console.error('Failed to remove metadata:', error)
  } finally {
    loading.value = false
  }
}

const closeModal = () => {
  showAddModal.value = false
  newMetadata.value = {
    key: '',
    value: '',
    type: 'string',
  }
}
</script>

<style scoped>
.metadata {
  padding: 2rem;
  color: var(--color-text);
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

.key-cell {
  font-weight: 400;
  color: var(--color-heading);
}

.value-cell {
  color: var(--color-text);
  opacity: 0.8;
}

.type-cell {
  color: var(--color-text);
  opacity: 0.8;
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
  .metadata {
    padding: 1.5rem;
  }

  .actions-cell {
    flex-direction: column;
  }
}

@media (max-width: 480px) {
  .metadata {
    padding: 1rem;
  }
}
</style>
