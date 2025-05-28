CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DROP TABLE IF EXISTS project_employees CASCADE;
DROP TABLE IF EXISTS team_members CASCADE;
DROP TABLE IF EXISTS metadata CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS teams CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL CHECK (role IN ('admin', 'employee', 'guest')),
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'banned')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    last_login_at TIMESTAMP WITH TIME ZONE,
    login_count INTEGER DEFAULT 0,
    failed_login_attempts INTEGER DEFAULT 0,
    password_changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    contact_person VARCHAR(255),
    industry VARCHAR(100),
    status VARCHAR(50) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    total_projects_count INTEGER DEFAULT 0,
    active_projects_count INTEGER DEFAULT 0
);

CREATE TABLE teams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    active_member_count INTEGER DEFAULT 0,
    total_projects_count INTEGER DEFAULT 0
);

CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID,
    email VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    surname VARCHAR(255) NOT NULL,
    title VARCHAR(255),
    status VARCHAR(50) DEFAULT 'available' CHECK (status IN ('assigned', 'open', 'leave', 'available')),
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    hire_date DATE DEFAULT CURRENT_DATE,
    leave_date DATE,
    total_projects_completed INTEGER DEFAULT 0,
    current_project_count INTEGER DEFAULT 0,
    skills TEXT[],
    last_status_change TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    assigned_until DATE,
    role VARCHAR(50) DEFAULT 'citizen' CHECK (role IN ('citizen', 'resident', 'visitor'))
);

CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID,
    team_id UUID,
    start_date DATE NOT NULL,
    end_date DATE,
    active BOOLEAN DEFAULT true,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    budget DECIMAL(12,2),
    actual_cost DECIMAL(12,2),
    progress_percentage DECIMAL(5,2) DEFAULT 0.00,
    status VARCHAR(50) DEFAULT 'planning' CHECK (status IN ('planning', 'in_progress', 'completed', 'on_hold', 'cancelled')),
    priority VARCHAR(20) DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    days_overdue INTEGER DEFAULT 0
);

CREATE TABLE metadata (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    number_of_employees INTEGER,
    number_of_projects INTEGER,
    unassigned_employees INTEGER,
    number_of_teams INTEGER,
    number_of_clients INTEGER,
    active_projects_count INTEGER,
    completed_projects_month INTEGER,
    new_employees_month INTEGER,
    new_clients_month INTEGER,
    avg_project_duration_days DECIMAL(10,2),
    total_revenue_month DECIMAL(12,2),
    utilization_rate DECIMAL(5,2),
    metadata_type VARCHAR(50) DEFAULT 'daily_snapshot',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE team_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    team_id UUID,
    employee_id UUID NOT NULL,
    role_in_team VARCHAR(100),
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    left_at TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true
);

CREATE TABLE project_employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL,
    employee_id UUID NOT NULL,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    removed_at TIMESTAMP WITH TIME ZONE,
    role_in_project VARCHAR(100),
    allocation_percentage DECIMAL(5,2) DEFAULT 100.00,
    hours_logged DECIMAL(10,2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT true
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_clients_name ON clients(name);
CREATE INDEX idx_clients_status ON clients(status);
CREATE INDEX idx_clients_industry ON clients(industry);
CREATE INDEX idx_employees_user_id ON employees(user_id);
CREATE INDEX idx_employees_status ON employees(status);
CREATE INDEX idx_employees_active ON employees(active);
CREATE INDEX idx_projects_active ON projects(active);
CREATE INDEX idx_projects_client_id ON projects(client_id);
CREATE INDEX idx_projects_team ON projects(team_id);
CREATE INDEX idx_projects_dates ON projects(start_date, end_date);
CREATE INDEX idx_metadata_timestamp ON metadata(timestamp);
CREATE INDEX idx_metadata_type_timestamp ON metadata(metadata_type, timestamp);
CREATE INDEX idx_employees_skills ON employees USING GIN(skills);
CREATE INDEX idx_team_members_team_id ON team_members(team_id);
CREATE INDEX idx_team_members_employee_id ON team_members(employee_id);
CREATE INDEX idx_project_employees_project_id ON project_employees(project_id);
CREATE INDEX idx_project_employees_employee_id ON project_employees(employee_id);
CREATE INDEX idx_users_deleted_at ON users(deleted_at);
CREATE INDEX idx_clients_deleted_at ON clients(deleted_at);
CREATE INDEX idx_teams_deleted_at ON teams(deleted_at);
CREATE INDEX idx_employees_deleted_at ON employees(deleted_at);
CREATE INDEX idx_projects_deleted_at ON projects(deleted_at);
CREATE INDEX idx_users_active ON users(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_clients_active ON clients(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_teams_active ON teams(id) WHERE deleted_at IS NULL;
CREATE INDEX idx_employees_active_status ON employees(status) WHERE active = true AND deleted_at IS NULL;
CREATE INDEX idx_projects_active_status ON projects(status) WHERE active = true AND deleted_at IS NULL;
CREATE INDEX idx_projects_dates_status ON projects(start_date, end_date, status) WHERE active = true AND deleted_at IS NULL;
CREATE INDEX idx_employees_hire_leave ON employees(hire_date, leave_date) WHERE active = true AND deleted_at IS NULL;
CREATE INDEX idx_project_employees_active ON project_employees(project_id, employee_id) WHERE is_active = true;

ALTER TABLE projects ADD CONSTRAINT fk_projects_client FOREIGN KEY (client_id) REFERENCES clients(id);
ALTER TABLE projects ADD CONSTRAINT fk_projects_team FOREIGN KEY (team_id) REFERENCES teams(id);
ALTER TABLE employees ADD CONSTRAINT fk_employees_user FOREIGN KEY (user_id) REFERENCES users(id);
ALTER TABLE team_members ADD CONSTRAINT fk_team_members_team FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE SET NULL;
ALTER TABLE team_members ADD CONSTRAINT fk_team_members_employee FOREIGN KEY (employee_id) REFERENCES employees(id);
ALTER TABLE project_employees ADD CONSTRAINT fk_project_employees_project FOREIGN KEY (project_id) REFERENCES projects(id);
ALTER TABLE project_employees ADD CONSTRAINT fk_project_employees_employee FOREIGN KEY (employee_id) REFERENCES employees(id);

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_clients_updated_at BEFORE UPDATE ON clients
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_employees_updated_at BEFORE UPDATE ON employees
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_teams_updated_at BEFORE UPDATE ON teams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_projects_updated_at BEFORE UPDATE ON projects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE FUNCTION capture_metadata_snapshot(snapshot_type VARCHAR DEFAULT 'daily_snapshot')
RETURNS void AS $$
BEGIN
    INSERT INTO metadata (
        number_of_employees,
        number_of_projects,
        unassigned_employees,
        number_of_teams,
        number_of_clients,
        active_projects_count,
        completed_projects_month,
        new_employees_month,
        new_clients_month,
        avg_project_duration_days,
        utilization_rate,
        metadata_type
    )
    SELECT 
        (SELECT COUNT(*) FROM employees WHERE active = true),
        (SELECT COUNT(*) FROM projects),
        (SELECT COUNT(*) FROM employees WHERE status = 'available' AND active = true),
        (SELECT COUNT(*) FROM teams),
        (SELECT COUNT(*) FROM clients WHERE status = 'active'),
        (SELECT COUNT(*) FROM projects WHERE active = true),
        (SELECT COUNT(*) FROM projects WHERE completed_at >= CURRENT_DATE - INTERVAL '30 days'),
        (SELECT COUNT(*) FROM employees WHERE created_at >= CURRENT_DATE - INTERVAL '30 days'),
        (SELECT COUNT(*) FROM clients WHERE created_at >= CURRENT_DATE - INTERVAL '30 days'),
        (SELECT AVG(EXTRACT(DAY FROM (COALESCE(end_date, CURRENT_DATE) - start_date))) FROM projects),
        CASE 
            WHEN (SELECT COUNT(*) FROM employees WHERE active = true) > 0 
            THEN ((SELECT COUNT(*) FROM employees WHERE status = 'assigned' AND active = true)::DECIMAL / (SELECT COUNT(*) FROM employees WHERE active = true)) * 100
            ELSE 0 
        END,
        snapshot_type;
END;
$$ LANGUAGE 'plpgsql';

CREATE OR REPLACE VIEW v_employee_utilization AS
SELECT 
    e.id,
    e.name || ' ' || e.surname AS full_name,
    e.title,
    e.status,
    e.current_project_count,
    COALESCE(SUM(pe.allocation_percentage), 0) AS total_allocation,
    COUNT(DISTINCT pe.project_id) FILTER (WHERE pe.is_active = true) AS active_projects,
    ARRAY_AGG(DISTINCT c.name) FILTER (WHERE pe.is_active = true) AS current_clients
FROM employees e
LEFT JOIN project_employees pe ON e.id = pe.employee_id AND pe.is_active = true
LEFT JOIN projects p ON pe.project_id = p.id AND p.active = true
LEFT JOIN clients c ON p.client_id = c.id
WHERE e.active = true
GROUP BY e.id, e.name, e.surname, e.title, e.status, e.current_project_count;

CREATE OR REPLACE VIEW v_project_health AS
SELECT 
    p.id,
    p.name,
    c.name AS client_name,
    t.name AS team_name,
    p.status,
    p.progress_percentage,
    p.start_date,
    p.end_date,
    p.days_overdue,
    COUNT(DISTINCT pe.employee_id) AS team_size,
    p.budget,
    p.actual_cost,
    CASE 
        WHEN p.budget > 0 THEN (p.actual_cost / p.budget) * 100 
        ELSE 0 
    END AS budget_utilization
FROM projects p
LEFT JOIN clients c ON p.client_id = c.id
LEFT JOIN teams t ON p.team_id = t.id
LEFT JOIN project_employees pe ON p.id = pe.project_id AND pe.is_active = true
GROUP BY p.id, p.name, c.name, t.name, p.status, p.progress_percentage, 
         p.start_date, p.end_date, p.days_overdue, p.budget, p.actual_cost;

CREATE OR REPLACE VIEW v_team_analytics AS
SELECT 
    t.id,
    t.name,
    COUNT(DISTINCT tm.employee_id) FILTER (WHERE tm.is_active = true) AS current_members,
    COUNT(DISTINCT p.id) FILTER (WHERE p.active = true) AS active_projects,
    COUNT(DISTINCT p.id) FILTER (WHERE p.status = 'completed') AS completed_projects,
    ARRAY_AGG(DISTINCT e.title) FILTER (WHERE tm.is_active = true) AS team_roles
FROM teams t
LEFT JOIN team_members tm ON t.id = tm.team_id
LEFT JOIN employees e ON tm.employee_id = e.id
LEFT JOIN projects p ON t.id = p.team_id
GROUP BY t.id, t.name;

CREATE OR REPLACE VIEW v_client_analytics AS
SELECT 
    c.id,
    c.name,
    c.industry,
    c.status,
    COUNT(DISTINCT p.id) AS total_projects,
    COUNT(DISTINCT p.id) FILTER (WHERE p.active = true) AS active_projects,
    COUNT(DISTINCT p.id) FILTER (WHERE p.status = 'completed') AS completed_projects,
    COALESCE(SUM(p.budget), 0) AS total_budget,
    COALESCE(SUM(p.actual_cost), 0) AS total_actual_cost,
    COALESCE(AVG(p.progress_percentage), 0) AS avg_progress
FROM clients c
LEFT JOIN projects p ON c.id = p.client_id
GROUP BY c.id, c.name, c.industry, c.status;

CREATE OR REPLACE FUNCTION soft_delete()
RETURNS TRIGGER AS $$
BEGIN
    NEW.deleted_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER soft_delete_users BEFORE UPDATE ON users
    FOR EACH ROW WHEN (NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
    EXECUTE FUNCTION soft_delete();

CREATE TRIGGER soft_delete_clients BEFORE UPDATE ON clients
    FOR EACH ROW WHEN (NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
    EXECUTE FUNCTION soft_delete();

CREATE TRIGGER soft_delete_teams BEFORE UPDATE ON teams
    FOR EACH ROW WHEN (NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
    EXECUTE FUNCTION soft_delete();

CREATE TRIGGER soft_delete_employees BEFORE UPDATE ON employees
    FOR EACH ROW WHEN (NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
    EXECUTE FUNCTION soft_delete();

CREATE TRIGGER soft_delete_projects BEFORE UPDATE ON projects
    FOR EACH ROW WHEN (NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
    EXECUTE FUNCTION soft_delete();

CREATE OR REPLACE FUNCTION calculate_project_overdue_days()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.end_date IS NOT NULL AND NEW.end_date < CURRENT_DATE AND NEW.status NOT IN ('completed', 'cancelled') THEN
        NEW.days_overdue = CURRENT_DATE - NEW.end_date;
    ELSE
        NEW.days_overdue = 0;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER update_project_overdue_days
    BEFORE INSERT OR UPDATE ON projects
    FOR EACH ROW
    EXECUTE FUNCTION calculate_project_overdue_days();

CREATE OR REPLACE FUNCTION update_employee_project_counts()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE employees
        SET current_project_count = current_project_count + 1
        WHERE id = NEW.employee_id;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE employees
        SET current_project_count = current_project_count - 1
        WHERE id = OLD.employee_id;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER update_employee_project_counts_trigger
    AFTER INSERT OR DELETE ON project_employees
    FOR EACH ROW
    EXECUTE FUNCTION update_employee_project_counts();

CREATE OR REPLACE FUNCTION validate_project_dates()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.end_date IS NOT NULL AND NEW.start_date > NEW.end_date THEN
        RAISE EXCEPTION 'Project end date cannot be before start date';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER validate_project_dates_trigger
    BEFORE INSERT OR UPDATE ON projects
    FOR EACH ROW
    EXECUTE FUNCTION validate_project_dates();

CREATE OR REPLACE FUNCTION get_employee_utilization(employee_id UUID)
RETURNS TABLE (
    total_allocation DECIMAL,
    active_projects INTEGER,
    current_clients TEXT[]
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COALESCE(SUM(pe.allocation_percentage), 0),
        COUNT(DISTINCT pe.project_id) FILTER (WHERE pe.is_active = true),
        ARRAY_AGG(DISTINCT c.name) FILTER (WHERE pe.is_active = true)
    FROM project_employees pe
    JOIN projects p ON pe.project_id = p.id
    JOIN clients c ON p.client_id = c.id
    WHERE pe.employee_id = employee_id
    AND pe.is_active = true
    AND p.active = true
    AND p.deleted_at IS NULL;
END;
$$ LANGUAGE 'plpgsql';