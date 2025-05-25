CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

DROP TABLE IF EXISTS metadata CASCADE;
DROP TABLE IF EXISTS team_members CASCADE;
DROP TABLE IF EXISTS project_employees CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS teams CASCADE;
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
    last_login_at TIMESTAMP WITH TIME ZONE,
    login_count INTEGER DEFAULT 0,
    failed_login_attempts INTEGER DEFAULT 0,
    password_changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE teams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    active_member_count INTEGER DEFAULT 0,
    total_projects_count INTEGER DEFAULT 0
);

CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    surname VARCHAR(255) NOT NULL,
    title VARCHAR(255),
    status VARCHAR(50) DEFAULT 'available' CHECK (status IN ('assigned', 'open', 'leave', 'available')),
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    hire_date DATE DEFAULT CURRENT_DATE,
    leave_date DATE,
    total_projects_completed INTEGER DEFAULT 0,
    current_project_count INTEGER DEFAULT 0,
    skills TEXT[],
    performance_score DECIMAL(3,2),
    last_status_change TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client VARCHAR(255) NOT NULL,
    team UUID REFERENCES teams(id),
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
    completed_at TIMESTAMP WITH TIME ZONE,
    days_overdue INTEGER GENERATED ALWAYS AS (
        CASE 
            WHEN end_date IS NOT NULL AND CURRENT_DATE > end_date AND active = true 
            THEN EXTRACT(DAY FROM CURRENT_DATE - end_date)::INTEGER 
            ELSE 0 
        END
    ) STORED
);

CREATE TABLE metadata (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    number_of_employees INTEGER,
    number_of_projects INTEGER,
    unassigned_employees INTEGER,
    number_of_teams INTEGER,
    active_projects_count INTEGER,
    completed_projects_month INTEGER,
    new_employees_month INTEGER,
    avg_project_duration_days DECIMAL(10,2),
    total_revenue_month DECIMAL(12,2),
    utilization_rate DECIMAL(5,2),
    metadata_type VARCHAR(50) DEFAULT 'daily_snapshot',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE team_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    team_id UUID NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    role_in_team VARCHAR(100),
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    left_at TIMESTAMP WITH TIME ZONE,
    is_active BOOLEAN DEFAULT true,
    UNIQUE(team_id, employee_id, joined_at)
);

CREATE TABLE project_employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    removed_at TIMESTAMP WITH TIME ZONE,
    role_in_project VARCHAR(100),
    allocation_percentage DECIMAL(5,2) DEFAULT 100.00,
    hours_logged DECIMAL(10,2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT true,
    UNIQUE(project_id, employee_id, assigned_at)
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_employees_user_id ON employees(user_id);
CREATE INDEX idx_employees_status ON employees(status);
CREATE INDEX idx_employees_active ON employees(active);
CREATE INDEX idx_projects_active ON projects(active);
CREATE INDEX idx_projects_client ON projects(client);
CREATE INDEX idx_projects_team ON projects(team);
CREATE INDEX idx_projects_dates ON projects(start_date, end_date);
CREATE INDEX idx_metadata_timestamp ON metadata(timestamp);
CREATE INDEX idx_metadata_type_timestamp ON metadata(metadata_type, timestamp);

CREATE INDEX idx_employees_skills ON employees USING GIN(skills);

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_employees_updated_at BEFORE UPDATE ON employees
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_teams_updated_at BEFORE UPDATE ON teams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_projects_updated_at BEFORE UPDATE ON projects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE OR REPLACE FUNCTION update_employee_project_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.is_active = true AND OLD.is_active = false) THEN
        UPDATE employees 
        SET current_project_count = current_project_count + 1,
            status = CASE WHEN status = 'available' THEN 'assigned' ELSE status END
        WHERE id = NEW.employee_id;
    ELSIF TG_OP = 'DELETE' OR (TG_OP = 'UPDATE' AND NEW.is_active = false AND OLD.is_active = true) THEN
        UPDATE employees 
        SET current_project_count = GREATEST(current_project_count - 1, 0)
        WHERE id = COALESCE(OLD.employee_id, NEW.employee_id);
        
        UPDATE employees 
        SET status = 'available'
        WHERE id = COALESCE(OLD.employee_id, NEW.employee_id)
        AND current_project_count = 0
        AND status = 'assigned';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER update_employee_project_count_trigger
AFTER INSERT OR UPDATE OR DELETE ON project_employees
FOR EACH ROW EXECUTE FUNCTION update_employee_project_count();

CREATE OR REPLACE FUNCTION capture_metadata_snapshot(snapshot_type VARCHAR DEFAULT 'daily_snapshot')
RETURNS void AS $$
BEGIN
    INSERT INTO metadata (
        number_of_employees,
        number_of_projects,
        unassigned_employees,
        number_of_teams,
        active_projects_count,
        completed_projects_month,
        new_employees_month,
        avg_project_duration_days,
        utilization_rate,
        metadata_type
    )
    SELECT 
        COUNT(DISTINCT e.id),
        COUNT(DISTINCT p.id),
        COUNT(DISTINCT e.id) FILTER (WHERE e.status = 'available'),
        COUNT(DISTINCT t.id),
        COUNT(DISTINCT p.id) FILTER (WHERE p.active = true),
        COUNT(DISTINCT p.id) FILTER (WHERE p.completed_at >= CURRENT_DATE - INTERVAL '30 days'),
        COUNT(DISTINCT e.id) FILTER (WHERE e.created_at >= CURRENT_DATE - INTERVAL '30 days'),
        AVG(EXTRACT(DAY FROM (COALESCE(p.end_date, CURRENT_DATE) - p.start_date))) FILTER (WHERE p.id IS NOT NULL),
        (COUNT(DISTINCT e.id) FILTER (WHERE e.status = 'assigned')::DECIMAL / NULLIF(COUNT(DISTINCT e.id), 0)) * 100,
        snapshot_type
    FROM employees e
    CROSS JOIN projects p
    CROSS JOIN teams t
    WHERE e.active = true;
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
    ARRAY_AGG(DISTINCT p.client) FILTER (WHERE pe.is_active = true) AS current_clients
FROM employees e
LEFT JOIN project_employees pe ON e.id = pe.employee_id AND pe.is_active = true
LEFT JOIN projects p ON pe.project_id = p.id AND p.active = true
WHERE e.active = true
GROUP BY e.id, e.name, e.surname, e.title, e.status, e.current_project_count;

CREATE OR REPLACE VIEW v_project_health AS
SELECT 
    p.id,
    p.name,
    p.client,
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
LEFT JOIN teams t ON p.team = t.id
LEFT JOIN project_employees pe ON p.id = pe.project_id AND pe.is_active = true
GROUP BY p.id, p.name, p.client, t.name, p.status, p.progress_percentage, 
         p.start_date, p.end_date, p.days_overdue, p.budget, p.actual_cost;

CREATE OR REPLACE VIEW v_team_analytics AS
SELECT 
    t.id,
    t.name,
    COUNT(DISTINCT tm.employee_id) FILTER (WHERE tm.is_active = true) AS current_members,
    COUNT(DISTINCT p.id) FILTER (WHERE p.active = true) AS active_projects,
    COUNT(DISTINCT p.id) FILTER (WHERE p.status = 'completed') AS completed_projects,
    AVG(e.performance_score) AS avg_team_performance,
    ARRAY_AGG(DISTINCT e.title) FILTER (WHERE tm.is_active = true) AS team_roles
FROM teams t
LEFT JOIN team_members tm ON t.id = tm.team_id
LEFT JOIN employees e ON tm.employee_id = e.id
LEFT JOIN projects p ON t.id = p.team
GROUP BY t.id, t.name;