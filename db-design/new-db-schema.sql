-- Application Tables

-- NOTE: This assumes that the user is authenticated via Google.
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    google_id VARCHAR(255) UNIQUE NOT NULL,
    craftsperson_id UUID UNIQUE REFERENCES craftspeople(id),
    role VARCHAR(50) NOT NULL DEFAULT 'member' CHECK (role IN ('superadmin', 'admin', 'member', 'guest')),
    is_active BOOLEAN DEFAULT true,
    last_login_at TIMESTAMP WITH TIME ZONE,
    failed_login_attempts INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_google_id ON users(google_id);



-- Base Tables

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
        'abandoned',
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

-- Metedata Tables (Crystals)

CREATE TABLE daily_hyperlattice (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_date DATE NOT NULL UNIQUE,
    crystallized_at TIMESTAMP WITH TIME ZONE NOT NULL,
    verification_hash VARCHAR(64), -- SHA-256 of all captured states
    total_active_craftspeople INTEGER,
    total_inactive_craftspeople INTEGER,
    total_available_craftspeople INTEGER,
    total_interns INTEGER,
    total_active_teams INTEGER,
    total_active_projects INTEGER,
    total_active_clients INTEGER,
    total_craftsperson_capacity_applied DECIMAL(6,2),
    total_team_capacity_applied DECIMAL(6,2),
    craftspeople_over_capacity INTEGER,
    capacity_utilization_rate DECIMAL(3,2),
    projects_overdue INTEGER,
    projects_completed_to_date INTEGER,
    projects_started_today INTEGER,
    projects_completed_today INTEGER,
    avg_project_velocity DECIMAL(5,2),
    team_flux_count INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_date)
);


CREATE TABLE craftsperson_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES daily_hyperlattice(id),
    craftsperson_id UUID NOT NULL,
    email VARCHAR(255) NOT NULL,
    title VARCHAR(255),
    status VARCHAR(50),
    total_allocation DECIMAL(3,2),
    team_count INTEGER,
    active_project_count INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, craftsperson_id)
);

CREATE TABLE team_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES daily_hyperlattice(id),
    team_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(50),
    active_member_count INTEGER,
    total_allocation DECIMAL(5,2),
    active_project_count INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, team_id)
);


CREATE TABLE project_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES daily_hyperlattice(id),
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
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, project_id)
);

CREATE TABLE client_crystal (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    crystal_id UUID REFERENCES daily_hyperlattice(id),
    client_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(50),
    active_project_count INTEGER,
    total_historic_project_count INTEGER,
    total_craftspeople_assigned INTEGER,
    total_allocation DECIMAL(5,2),
    total_team_allocation DECIMAL(5,2),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(crystal_id, client_id)
);

CREATE INDEX idx_crystal_date ON daily_hyperlattice(crystal_date);
CREATE INDEX idx_craftsperson_crystal ON craftsperson_crystal(crystal_id, craftsperson_id);
CREATE INDEX idx_team_crystal ON team_crystal(crystal_id, team_id);
CREATE INDEX idx_project_crystal ON project_crystal(crystal_id, project_id);
CREATE INDEX idx_client_crystal ON client_crystal(crystal_id, client_id);
CREATE INDEX idx_crystal_capacity ON daily_hyperlattice(capacity_utilization_rate);
CREATE INDEX idx_project_overdue ON project_crystal(crystal_id) WHERE is_overdue = true;