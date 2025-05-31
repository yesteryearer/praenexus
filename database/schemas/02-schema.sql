-- PostgreSQL Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Application Tables

-- NOTE: This assumes that the user is authenticated via Google.
-- CREATE TABLE users (
--     id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
--     email VARCHAR(255) UNIQUE NOT NULL,
--     google_id VARCHAR(255) UNIQUE NOT NULL,
--     craftsperson_id UUID UNIQUE REFERENCES craftspeople(id),
--     role VARCHAR(50) NOT NULL DEFAULT 'member' CHECK (role IN ('superadmin', 'admin', 'member', 'guest')),
--     is_active BOOLEAN DEFAULT true,
--     last_login_at TIMESTAMP WITH TIME ZONE,
--     failed_login_attempts INTEGER DEFAULT 0,
--     created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
-- );

-- CREATE INDEX idx_users_email ON users(email);
-- CREATE INDEX idx_users_google_id ON users(google_id);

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

-- Liquid Tables

CREATE TABLE craftspeople (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID,
    email VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    surname VARCHAR(255) NOT NULL,
    avatar VARCHAR(255),
    title VARCHAR(255),
    employment_type VARCHAR(50) CHECK (employment_type IN ('intern', 'full_time', 'part_time', 'outsourced', 'resigned')),
    status VARCHAR(50) DEFAULT 'available' CHECK (status IN ('available', 'assigned', 'onboarding', 'leave')),
    hire_date DATE NOT NULL,
    unavailable_until DATE,
    resignation_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(email)
);

CREATE TABLE teams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL UNIQUE,
    mandate TEXT,
    avatar VARCHAR(255),
    status VARCHAR(50) DEFAULT 'forming' CHECK (status IN ('forming', 'active', 'paused', 'dissolved')),
    formed_date DATE NOT NULL DEFAULT CURRENT_DATE,
    dissolved_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(name, formed_date)
);

CREATE TABLE team_memberships (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    team_id UUID REFERENCES teams(id),
    craftsperson_id UUID REFERENCES craftspeople(id),
    team_role VARCHAR(100),
    allocation DECIMAL(3,2) DEFAULT 1.00 CHECK (allocation >= 0 AND allocation <= 1),
    joined_date DATE NOT NULL DEFAULT CURRENT_DATE,
    left_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(team_id, craftsperson_id, joined_date)
);

CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL UNIQUE,
    primary_email VARCHAR(255),
    primary_contact_person VARCHAR(255),
    industry VARCHAR(100),
    status VARCHAR(50) DEFAULT 'prospect' CHECK (status IN ('prospect', 'active', 'paused', 'churned')),
    engaged_date DATE,
    churned_date DATE,
    avatar VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(name)
);

CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    client_id UUID REFERENCES clients(id) NOT NULL,
    project_temporality VARCHAR(50) NOT NULL CHECK (project_temporality IN ('finite', 'perpetual')),
    required_total_allocation DECIMAL(3,2) DEFAULT 1.00 CHECK (required_total_allocation >= 0 AND required_total_allocation <= 1),
    start_date DATE NOT NULL,
    end_date DATE,
    completed_at TIMESTAMP WITH TIME ZONE,
    
    status VARCHAR(50) DEFAULT 'primed' CHECK (status IN (
        'primed',
        'active',
        'paused',
        'completed',
        'abandoned'
    )),
    priority VARCHAR(20) DEFAULT 'medium' CHECK (priority IN ('critical', 'high', 'medium', 'low')),
    health VARCHAR(20) DEFAULT 'healthy' CHECK (health IN ('thriving', 'healthy', 'struggling')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE project_allocations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID REFERENCES projects(id),
    craftsperson_id UUID REFERENCES craftspeople(id),
    allocation DECIMAL(3,2) DEFAULT 1.00 CHECK (allocation >= 0 AND allocation <= 1),
    project_role VARCHAR(100),
    start_date DATE NOT NULL,
    end_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(project_id, craftsperson_id)
);

CREATE TABLE project_teams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id UUID REFERENCES projects(id),
    team_id UUID REFERENCES teams(id),
    total_allocation DECIMAL(3,2) DEFAULT 1.00 CHECK (total_allocation >= 0),
    assigned_date DATE NOT NULL DEFAULT CURRENT_DATE,
    unassigned_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(project_id, team_id)
);

-- Metadata Tables (lattice/crystals/shards)

CREATE TABLE lattice (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_date DATE NOT NULL UNIQUE,
    verification_hash VARCHAR(64),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Craftspeople Crystal
CREATE TABLE craftspeople_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lattice_id UUID REFERENCES lattice(id),
    
    -- Aggregate metrics
    total_active INTEGER,
    total_inactive INTEGER,
    total_available INTEGER,
    total_interns INTEGER,
    total_capacity_applied DECIMAL(6,2),
    capacity_utilization_rate DECIMAL(3,2),
    craftspeople_over_capacity INTEGER,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE craftsperson_shard (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES craftspeople_crystal(id),
    craftsperson_id UUID NOT NULL,
    email VARCHAR(255) NOT NULL,
    title VARCHAR(255),
    status VARCHAR(50),
    total_allocation DECIMAL(3,2),
    team_count INTEGER,
    active_project_count INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, craftsperson_id)
);

-- Teams Crystal
CREATE TABLE teams_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lattice_id UUID REFERENCES lattice(id),
    
    -- Aggregate metrics
    total_active INTEGER,
    total_capacity_applied DECIMAL(6,2),
    team_flux_count INTEGER,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE team_shard (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES teams_crystal(id),
    team_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(50),
    active_member_count INTEGER,
    total_allocation DECIMAL(5,2),
    active_project_count INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, team_id)
);

-- Projects Crystal
CREATE TABLE projects_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lattice_id UUID REFERENCES lattice(id),
    
    -- Aggregate metrics
    total_active INTEGER,
    projects_overdue INTEGER,
    projects_completed_to_date INTEGER,
    projects_started_today INTEGER,
    projects_completed_today INTEGER,
    avg_project_velocity DECIMAL(5,2),
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE project_shard (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES projects_crystal(id),
    project_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    client_id UUID NOT NULL,
    status VARCHAR(50),
    health VARCHAR(20),
    priority VARCHAR(20),
    required_total_allocation DECIMAL(3,2) DEFAULT 1.00 CHECK (required_total_allocation >= 0),
    project_temporality VARCHAR(50),
    project_start_date DATE,
    project_end_date DATE,
    is_overdue BOOLEAN,
    days_overdue INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, project_id)
);

-- Clients Crystal
CREATE TABLE clients_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lattice_id UUID REFERENCES lattice(id),
    
    -- Aggregate metrics
    total_active INTEGER,
    total_prospects INTEGER,
    total_churned INTEGER,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE client_shard (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES clients_crystal(id),
    client_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(50),
    active_project_count INTEGER,
    total_historic_project_count INTEGER,
    total_craftspeople_assigned INTEGER,
    total_allocation DECIMAL(5,2),
    total_team_allocation DECIMAL(5,2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, client_id)
);

-- Indices
CREATE INDEX idx_lattice_date ON lattice(crystal_date);
CREATE INDEX idx_craftsperson_shard ON craftsperson_shard(crystal_id, craftsperson_id);
CREATE INDEX idx_team_shard ON team_shard(crystal_id, team_id);
CREATE INDEX idx_project_shard ON project_shard(crystal_id, project_id);
CREATE INDEX idx_client_shard ON client_shard(crystal_id, client_id);
CREATE INDEX idx_lattice_capacity ON craftspeople_crystal(capacity_utilization_rate);
CREATE INDEX idx_project_overdue ON project_shard(crystal_id) WHERE is_overdue = true;

-- Validation Triggers

-- Update timestamp trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_craftspeople_updated_at BEFORE UPDATE ON craftspeople
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_teams_updated_at BEFORE UPDATE ON teams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_team_memberships_updated_at BEFORE UPDATE ON team_memberships
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_clients_updated_at BEFORE UPDATE ON clients
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_projects_updated_at BEFORE UPDATE ON projects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_project_allocations_updated_at BEFORE UPDATE ON project_allocations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_project_teams_updated_at BEFORE UPDATE ON project_teams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Validate project dates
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

-- Validate team membership dates
CREATE OR REPLACE FUNCTION validate_team_membership_dates()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.left_date IS NOT NULL AND NEW.joined_date > NEW.left_date THEN
        RAISE EXCEPTION 'Team member left date cannot be before joined date';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER validate_team_membership_dates_trigger
    BEFORE INSERT OR UPDATE ON team_memberships
    FOR EACH ROW
    EXECUTE FUNCTION validate_team_membership_dates();

-- Validate project allocation dates
CREATE OR REPLACE FUNCTION validate_project_allocation_dates()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.end_date IS NOT NULL AND NEW.start_date > NEW.end_date THEN
        RAISE EXCEPTION 'Project allocation end date cannot be before start date';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER validate_project_allocation_dates_trigger
    BEFORE INSERT OR UPDATE ON project_allocations
    FOR EACH ROW
    EXECUTE FUNCTION validate_project_allocation_dates();

-- Immutability Triggers
CREATE OR REPLACE FUNCTION prevent_update() 
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'Updates are not allowed on % table', TG_TABLE_NAME;
END;
$$ LANGUAGE plpgsql;

-- Apply to all metadata tables
CREATE TRIGGER prevent_lattice_update 
    BEFORE UPDATE ON lattice 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_craftspeople_crystal_update 
    BEFORE UPDATE ON craftspeople_crystal 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_craftsperson_shard_update 
    BEFORE UPDATE ON craftsperson_shard 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_teams_crystal_update 
    BEFORE UPDATE ON teams_crystal 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_team_shard_update 
    BEFORE UPDATE ON team_shard 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_projects_crystal_update 
    BEFORE UPDATE ON projects_crystal 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_project_shard_update 
    BEFORE UPDATE ON project_shard 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_clients_crystal_update 
    BEFORE UPDATE ON clients_crystal 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();

CREATE TRIGGER prevent_client_shard_update 
    BEFORE UPDATE ON client_shard 
    FOR EACH ROW EXECUTE FUNCTION prevent_update();