# <span class="blue">Prae</span><span class="orange">nexus</span>

An operating based system for tracking, managing, and orchestrating the internal workings of Praelexis.

## Docker Setup & Development

> "The uncontainerized code is not worth running." - Socrates, probably

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- Ensure Docker Desktop is started before running any docker commands

### Important: Docker Daemon Status

⚠️ **Before running any commands, ensure the Docker daemon is running:**

- Check that Docker Desktop is open and fully initialized
- Look for the Docker icon in your system tray (Windows) or menu bar (Mac)
- The icon should be steady, not blinking or showing an error state
- If Docker is not running, start Docker Desktop and wait for it to fully load

### Running the Application

1. **Start Docker Desktop** - Make sure Docker is running (check for Docker icon in system tray/menu bar)

2. **Build and start all services**:

   ```bash
   docker compose up --build
   ```

3. **Run in background** (detached mode):

   ```bash
   docker compose up --build -d
   ```

4. **Stop all services**:
   ```bash
   docker compose down
   ```

### Troubleshooting

**"Cannot connect to the Docker daemon" error:**

- Ensure Docker Desktop is running
- Wait for Docker to fully initialize (Docker icon should be steady, not blinking)
- Try restarting Docker Desktop if issues persist

**"Version attribute is obsolete" warning:**

- This warning can be safely ignored, or remove the `version:` line from `docker-compose.yaml`

### Services

- **Frontend**: [http://localhost:3000](http://localhost:3000)
- **Backend**: [http://localhost:8000](http://localhost:8000)
- **Database**: PostgreSQL on port 5432

### Development Commands
