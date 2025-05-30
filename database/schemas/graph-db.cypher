// ═══════════════════════════════════════════════════════════════════════════
// CONSTRAINTS & INDEXES - The Foundation
// ═══════════════════════════════════════════════════════════════════════════

// Unique constraints for entity integrity
CREATE CONSTRAINT user_email IF NOT EXISTS FOR (u:User) REQUIRE u.email IS UNIQUE;
CREATE CONSTRAINT user_google_id IF NOT EXISTS FOR (u:User) REQUIRE u.google_id IS UNIQUE;
CREATE CONSTRAINT craftsperson_id IF NOT EXISTS FOR (c:Craftsperson) REQUIRE c.id IS UNIQUE;
CREATE CONSTRAINT craftsperson_email IF NOT EXISTS FOR (c:Craftsperson) REQUIRE c.email IS UNIQUE;
CREATE CONSTRAINT team_id IF NOT EXISTS FOR (t:Team) REQUIRE t.id IS UNIQUE;
CREATE CONSTRAINT project_id IF NOT EXISTS FOR (p:Project) REQUIRE p.id IS UNIQUE;
CREATE CONSTRAINT client_id IF NOT EXISTS FOR (c:Client) REQUIRE c.id IS UNIQUE;
CREATE CONSTRAINT hyperlattice_date IF NOT EXISTS FOR (h:Hyperlattice) REQUIRE h.date IS UNIQUE;

// Performance indexes for temporal queries
CREATE INDEX craftsperson_status IF NOT EXISTS FOR (c:Craftsperson) ON (c.status);
CREATE INDEX project_status IF NOT EXISTS FOR (p:Project) ON (p.status);
CREATE INDEX team_status IF NOT EXISTS FOR (t:Team) ON (t.status);
CREATE INDEX client_status IF NOT EXISTS FOR (c:Client) ON (c.status);
CREATE INDEX hyperlattice_year_month IF NOT EXISTS FOR (h:Hyperlattice) ON (h.year, h.month);
CREATE INDEX rel_valid_from IF NOT EXISTS FOR ()-[r:MEMBER_OF]-() ON (r.valid_from);
CREATE INDEX rel_valid_to IF NOT EXISTS FOR ()-[r:MEMBER_OF]-() ON (r.valid_to);
CREATE INDEX rel_allocated_from IF NOT EXISTS FOR ()-[r:ALLOCATED_TO]-() ON (r.valid_from);
CREATE INDEX rel_allocated_to IF NOT EXISTS FOR ()-[r:ALLOCATED_TO]-() ON (r.valid_to);

// ═══════════════════════════════════════════════════════════════════════════
// CORE ENTITIES - The Living Elements
// ═══════════════════════════════════════════════════════════════════════════

// User - Authentication vessel
CREATE (u:User {
  id: randomUUID(),
  email: 'user@example.com',
  google_id: 'google_123',
  role: 'member', // superadmin | admin | member | guest
  is_active: true,
  last_login_at: datetime(),
  failed_login_attempts: 0,
  created_at: datetime()
})

// Craftsperson - The artisan
CREATE (c:Craftsperson {
  id: randomUUID(),
  email: 'craftsperson@example.com',
  name: 'Name',
  surname: 'Surname',
  avatar: 'https://...',
  title: 'Senior Engineer',
  employment_type: 'full_time', // intern | full_time | part_time | outsourced | resigned
  status: 'available', // available | assigned | onboarding | leave
  hire_date: date('2024-01-01'),
  unavailable_until: null,
  resignation_date: null,
  created_at: datetime()
})

// Team - The collective
CREATE (t:Team {
  id: randomUUID(),
  name: 'Alpha Team',
  mandate: 'Build exceptional products',
  avatar: 'https://...',
  status: 'active', // forming | active | paused | dissolved
  formed_date: date('2024-01-01'),
  dissolved_date: null,
  created_at: datetime()
})

// Project - The work
CREATE (p:Project {
  id: randomUUID(),
  name: 'Project Phoenix',
  description: 'Revolutionary platform',
  temporality: 'finite', // finite | perpetual
  required_total_allocation: 1.0,
  start_date: date('2024-01-01'),
  end_date: date('2024-12-31'),
  status: 'active', // primed | active | paused | completed | abandoned
  priority: 'high', // critical | high | medium | low
  health: 'healthy', // thriving | healthy | struggling
  created_at: datetime()
})

// Client - The patron
CREATE (cl:Client {
  id: randomUUID(),
  name: 'Innovative Corp',
  primary_email: 'contact@corp.com',
  primary_contact_person: 'John Doe',
  industry: 'Technology',
  status: 'active', // prospect | active | paused | churned
  engaged_date: date('2024-01-01'),
  churned_date: null,
  avatar: 'https://...',
  created_at: datetime()
})

// ═══════════════════════════════════════════════════════════════════════════
// TEMPORAL RELATIONSHIPS - The Flow
// ═══════════════════════════════════════════════════════════════════════════

// User identity link (eternal)
MATCH (c:Craftsperson {email: 'craftsperson@example.com'})
MATCH (u:User {email: 'user@example.com'})
CREATE (c)-[:IS_USER {
  linked_at: datetime()
}]->(u)

// Team membership (temporal)
MATCH (c:Craftsperson {id: $craftsperson_id})
MATCH (t:Team {id: $team_id})
CREATE (c)-[:MEMBER_OF {
  id: randomUUID(),
  role: 'Lead Engineer',
  allocation: 1.0,
  valid_from: date('2024-01-01'),
  valid_to: null, // null means currently active
  created_at: datetime()
}]->(t)

// Project allocation (temporal)
MATCH (c:Craftsperson {id: $craftsperson_id})
MATCH (p:Project {id: $project_id})
CREATE (c)-[:ALLOCATED_TO {
  id: randomUUID(),
  allocation: 0.75,
  role: 'Backend Lead',
  valid_from: date('2024-01-01'),
  valid_to: date('2024-06-30'),
  created_at: datetime()
}]->(p)

// Team assignment to project (temporal)
MATCH (t:Team {id: $team_id})
MATCH (p:Project {id: $project_id})
CREATE (t)-[:ASSIGNED_TO {
  id: randomUUID(),
  total_allocation: 3.0,
  valid_from: date('2024-01-01'),
  valid_to: null,
  created_at: datetime()
}]->(p)

// Project client relationship (eternal)
MATCH (p:Project {id: $project_id})
MATCH (cl:Client {id: $client_id})
CREATE (p)-[:WORKS_FOR {
  contracted_at: datetime()
}]->(cl)

// ═══════════════════════════════════════════════════════════════════════════
// HYPERLATTICE PATTERN - The Crystallized Time
// ═══════════════════════════════════════════════════════════════════════════

// Daily snapshot root - partitioned by year/month for performance
CREATE (h:Hyperlattice:Snapshot2024M01 {
  id: randomUUID(),
  date: date('2024-01-15'),
  year: 2024,
  month: 1,
  verification_hash: 'sha256:...',
  created_at: datetime()
})

// Domain crystals with pre-computed aggregates
CREATE (cc:Crystal:CraftspeopleCrystal {
  id: randomUUID(),
  total_active: 45,
  total_inactive: 5,
  total_available: 40,
  total_interns: 8,
  total_capacity_applied: 36.75,
  capacity_utilization_rate: 0.82,
  craftspeople_over_capacity: 3,
  snapshot_date: date('2024-01-15')
})

CREATE (tc:Crystal:TeamsCrystal {
  id: randomUUID(),
  total_active: 12,
  total_capacity_applied: 48.5,
  team_flux_count: 2,
  snapshot_date: date('2024-01-15')
})

CREATE (pc:Crystal:ProjectsCrystal {
  id: randomUUID(),
  total_active: 15,
  projects_overdue: 3,
  projects_completed_to_date: 142,
  projects_started_today: 1,
  projects_completed_today: 0,
  avg_project_velocity: 0.73,
  snapshot_date: date('2024-01-15')
})

CREATE (clc:Crystal:ClientsCrystal {
  id: randomUUID(),
  total_active: 8,
  total_prospects: 12,
  total_churned: 3,
  snapshot_date: date('2024-01-15')
})

// Connect crystals to hyperlattice
MATCH (h:Hyperlattice {date: date('2024-01-15')})
MATCH (cc:CraftspeopleCrystal {snapshot_date: date('2024-01-15')})
MATCH (tc:TeamsCrystal {snapshot_date: date('2024-01-15')})
MATCH (pc:ProjectsCrystal {snapshot_date: date('2024-01-15')})
MATCH (clc:ClientsCrystal {snapshot_date: date('2024-01-15')})
CREATE (h)-[:CONTAINS]->(cc)
CREATE (h)-[:CONTAINS]->(tc)
CREATE (h)-[:CONTAINS]->(pc)
CREATE (h)-[:CONTAINS]->(clc)

// ═══════════════════════════════════════════════════════════════════════════
// SHARDS AS RELATIONSHIPS - The State Captures
// ═══════════════════════════════════════════════════════════════════════════

// Craftsperson state capture
MATCH (cc:CraftspeopleCrystal {snapshot_date: date('2024-01-15')})
MATCH (c:Craftsperson {id: $craftsperson_id})
CREATE (cc)-[:CAPTURES {
  email: c.email,
  title: c.title,
  status: c.status,
  total_allocation: 0.75,
  team_count: 2,
  active_project_count: 3
}]->(c)

// Team state capture
MATCH (tc:TeamsCrystal {snapshot_date: date('2024-01-15')})
MATCH (t:Team {id: $team_id})
CREATE (tc)-[:CAPTURES {
  name: t.name,
  status: t.status,
  active_member_count: 8,
  total_allocation: 6.5,
  active_project_count: 3
}]->(t)

// Project state capture
MATCH (pc:ProjectsCrystal {snapshot_date: date('2024-01-15')})
MATCH (p:Project {id: $project_id})
CREATE (pc)-[:CAPTURES {
  name: p.name,
  client_id: $client_id,
  status: p.status,
  health: p.health,
  priority: p.priority,
  required_total_allocation: p.required_total_allocation,
  temporality: p.temporality,
  start_date: p.start_date,
  end_date: p.end_date,
  is_overdue: false,
  days_overdue: 0
}]->(p)

// Client state capture
MATCH (clc:ClientsCrystal {snapshot_date: date('2024-01-15')})
MATCH (cl:Client {id: $client_id})
CREATE (clc)-[:CAPTURES {
  name: cl.name,
  status: cl.status,
  active_project_count: 3,
  total_historic_project_count: 15,
  total_craftspeople_assigned: 12,
  total_allocation: 9.5,
  total_team_allocation: 2.0
}]->(cl)

// ═══════════════════════════════════════════════════════════════════════════
// QUERY PATTERNS - The Paths of Insight
// ═══════════════════════════════════════════════════════════════════════════

// 1. Current state of a craftsperson
MATCH (c:Craftsperson {id: $craftsperson_id})
OPTIONAL MATCH (c)-[m:MEMBER_OF {valid_to: null}]->(t:Team)
OPTIONAL MATCH (c)-[a:ALLOCATED_TO {valid_to: null}]->(p:Project)
RETURN c, collect(DISTINCT t) as current_teams, collect(DISTINCT p) as current_projects

// 2. Point-in-time reconstruction
WITH date('2024-01-15') as snapshot_date
MATCH (h:Hyperlattice {date: snapshot_date})-[:CONTAINS]->(crystal)
MATCH (crystal)-[capture:CAPTURES]->(entity)
RETURN crystal, capture, entity

// 3. Capacity utilization over time
MATCH (h:Hyperlattice)-[:CONTAINS]->(cc:CraftspeopleCrystal)
WHERE h.date >= date('2024-01-01') AND h.date <= date('2024-01-31')
RETURN h.date, cc.capacity_utilization_rate
ORDER BY h.date

// 4. Active relationships at a point in time
WITH date('2024-01-15') as check_date
MATCH (c:Craftsperson)-[r:ALLOCATED_TO]->(p:Project)
WHERE r.valid_from <= check_date 
  AND (r.valid_to IS NULL OR r.valid_to >= check_date)
RETURN c, r, p

// 5. Team composition history
MATCH (t:Team {id: $team_id})
MATCH (c:Craftsperson)-[m:MEMBER_OF]->(t)
RETURN c.name, m.role, m.valid_from, m.valid_to
ORDER BY m.valid_from

// 6. Client portfolio analysis
MATCH (cl:Client {id: $client_id})
MATCH (cl)<-[:WORKS_FOR]-(p:Project)
OPTIONAL MATCH (p)<-[a:ALLOCATED_TO {valid_to: null}]-(c:Craftsperson)
RETURN cl, collect(DISTINCT p) as projects, collect(DISTINCT c) as craftspeople

// 7. Overallocated craftspeople detection
MATCH (c:Craftsperson)
MATCH (c)-[a:ALLOCATED_TO {valid_to: null}]->(p:Project)
WITH c, sum(a.allocation) as total_allocation
WHERE total_allocation > 1.0
RETURN c, total_allocation

// 8. Project health dashboard
MATCH (h:Hyperlattice {date: date()})-[:CONTAINS]->(pc:ProjectsCrystal)
MATCH (pc)-[capture:CAPTURES {health: 'struggling'}]->(p:Project)
MATCH (p)-[:WORKS_FOR]->(cl:Client)
RETURN p.name, cl.name, capture.days_overdue

// ═══════════════════════════════════════════════════════════════════════════
// MAINTENANCE PATTERNS - The Eternal Garden
// ═══════════════════════════════════════════════════════════════════════════

// Close a team membership
MATCH (c:Craftsperson {id: $craftsperson_id})-[m:MEMBER_OF {valid_to: null}]->(t:Team {id: $team_id})
SET m.valid_to = date()

// Archive old snapshots (keep 90 days)
MATCH (h:Hyperlattice)
WHERE h.date < date() - duration('P90D')
DETACH DELETE h

// Validate snapshot integrity
MATCH (h:Hyperlattice {date: $check_date})
MATCH (h)-[:CONTAINS]->(crystal)
MATCH (crystal)-[:CAPTURES]->(entity)
WITH h, count(DISTINCT crystal) as crystal_count, count(DISTINCT entity) as entity_count
RETURN h.verification_hash, crystal_count, entity_count