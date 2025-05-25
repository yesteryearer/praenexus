<template>
  <div class="projects">
    <TitleBar title="Projects" subtitle="pragma" />
    <div class="actions">
      <button @click="showAddModal = true" class="add-button">Add Project</button>
    </div>
    <div class="list-container">
      <table>
        <thead>
          <tr>
            <th>Name</th>
            <th>Client</th>
            <th>Team</th>
            <th>Start Date</th>
            <th>End Date</th>
            <th>Status</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="project in projects" :key="project.id">
            <td>{{ project.name }}</td>
            <td>{{ project.client }}</td>
            <td>{{ project.team }}</td>
            <td>{{ project.startDate }}</td>
            <td>{{ project.endDate }}</td>
            <td>{{ project.status }}</td>
            <td>
              <button @click="editProject(project)" class="edit-button">Edit</button>
              <button @click="removeProject(project.id)" class="delete-button">Remove</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    <div v-if="showAddModal" class="modal">
      <div class="modal-content">
        <h2>Add New Project</h2>
        <form @submit.prevent="addProject">
          <div class="form-group">
            <label for="name">Project Name</label>
            <input type="text" id="name" v-model="newProject.name" required />
          </div>
          <div class="form-group">
            <label for="client">Client</label>
            <input type="text" id="client" v-model="newProject.client" required />
          </div>
          <div class="form-group">
            <label for="team">Team</label>
            <input type="text" id="team" v-model="newProject.team" required />
          </div>
          <div class="form-group">
            <label for="startDate">Start Date</label>
            <input type="date" id="startDate" v-model="newProject.startDate" required />
          </div>
          <div class="form-group">
            <label for="endDate">End Date</label>
            <input type="date" id="endDate" v-model="newProject.endDate" required />
          </div>
          <div class="form-group">
            <label for="status">Status</label>
            <select id="status" v-model="newProject.status" required>
              <option value="Planning">Planning</option>
              <option value="In Progress">In Progress</option>
              <option value="Completed">Completed</option>
              <option value="On Hold">On Hold</option>
            </select>
          </div>
          <div class="modal-actions">
            <button type="submit" class="submit-button">Add</button>
            <button type="button" @click="showAddModal = false" class="cancel-button">
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import TitleBar from '@/components/TitleBar.vue'

interface Project {
  id: number
  name: string
  client: string
  team: string
  startDate: string
  endDate: string
  status: string
}

const projects = ref<Project[]>([])
const showAddModal = ref(false)
const newProject = ref({
  name: '',
  client: '',
  team: '',
  startDate: '',
  endDate: '',
  status: 'Planning',
})

const addProject = () => {
  const project: Project = {
    id: Date.now(),
    ...newProject.value,
  }
  projects.value.push(project)
  showAddModal.value = false
  newProject.value = {
    name: '',
    client: '',
    team: '',
    startDate: '',
    endDate: '',
    status: 'Planning',
  }
}

const editProject = (project: Project) => {
  // TODO: Implement edit functionality
}

const removeProject = (id: number) => {
  projects.value = projects.value.filter((p) => p.id !== id)
}
</script>

<style scoped>
.projects {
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

th,
td {
  padding: 1rem;
  text-align: left;
  border-bottom: 1px solid var(--color-border);
}

th {
  background-color: var(--color-background-mute);
  font-weight: 600;
  color: var(--color-heading);
}

.edit-button,
.delete-button {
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
