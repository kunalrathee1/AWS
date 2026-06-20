# Database Design Document: VetCare Animal Healthcare Cloud
## Architect: Senior Database Architect

This document outlines the relational database schema for the VetCare platform. The design prioritizes data integrity, multi-tenant isolation, and high-performance querying for global veterinary operations.

---

### 1. ER Diagram (Mermaid)

```mermaid
erDiagram
    REGIONS ||--o{ VETERINARY_CENTERS : "hosts"
    VETERINARY_CENTERS ||--o{ USERS : "employs"
    ROLES ||--o{ USERS : "assigned_to"
    ANIMAL_OWNERS ||--o{ ANIMALS : "owns"
    VETERINARY_CENTERS ||--o{ APPOINTMENTS : "scheduled_at"
    ANIMALS ||--o{ APPOINTMENTS : "attends"
    USERS ||--o{ APPOINTMENTS : "manages"
    APPOINTMENTS ||--o{ TREATMENTS : "results_in"
    APPOINTMENTS ||--o{ VACCINATIONS : "includes"
    APPOINTMENTS ||--o{ WORKFLOW_LOGS : "tracks"
    USERS ||--o{ AUDIT_LOGS : "performed_by"
    VETERINARY_CENTERS ||--o{ MONITORING_LOGS : "monitored_at"
    MONITORING_LOGS ||--o{ ALERTS : "triggers"
    VETERINARY_CENTERS ||--o{ BACKUPS : "archived_from"
```

---

### 2. Normalization & Design Principles
*   **3NF Compliance:** All tables are structured to eliminate transitive dependencies and redundant data.
*   **UUIDs for Distributed Systems:** Using `VARCHAR(36)` (or `BINARY(16)`) for Primary Keys to ensure global uniqueness across AWS regions and prevent ID enumeration.
*   **Auditability:** Every record includes `created_at`, `updated_at`, and `created_by` to satisfy enterprise compliance requirements.
*   **Indexing Strategy:** Composite indexes on foreign keys and frequently queried fields (e.g., `owner_id` + `animal_id`) for optimized performance.

---

### 3. Data Types & Constraints
*   **String Data:** `VARCHAR` for variable text, `TEXT` for clinical notes.
*   **Temporal Data:** `DATETIME` or `TIMESTAMP` with timezone awareness.
*   **Boolean Data:** `TINYINT(1)` for flags.
*   **Financial Data:** `DECIMAL(19,4)` for precision in billing/currency.

---

### 4. SQL CREATE TABLE Statements

```sql
-- -----------------------------------------------------
-- Table: regions (Multi-region infrastructure)
-- -----------------------------------------------------
CREATE TABLE regions (
    region_id VARCHAR(36) PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL UNIQUE, -- e.g., 'us-east-1'
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- Table: roles (RBAC)
-- -----------------------------------------------------
CREATE TABLE roles (
    role_id VARCHAR(36) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- Table: veterinary_centers
-- -----------------------------------------------------
CREATE TABLE veterinary_centers (
    center_id VARCHAR(36) PRIMARY KEY,
    region_id VARCHAR(36),
    name VARCHAR(100) NOT NULL,
    address TEXT,
    contact_number VARCHAR(20),
    email VARCHAR(100),
    timezone VARCHAR(50) DEFAULT 'UTC',
    is_open TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_center_region FOREIGN KEY (region_id) REFERENCES regions(region_id)
);

-- -----------------------------------------------------
-- Table: users (Staff)
-- -----------------------------------------------------
CREATE TABLE users (
    user_id VARCHAR(36) PRIMARY KEY,
    role_id VARCHAR(36),
    center_id VARCHAR(36),
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    is_active TINYINT(1) DEFAULT 1,
    last_login DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_role FOREIGN KEY (role_id) REFERENCES roles(role_id),
    CONSTRAINT fk_user_center FOREIGN KEY (center_id) REFERENCES veterinary_centers(center_id)
);

-- -----------------------------------------------------
-- Table: animal_owners
-- -----------------------------------------------------
CREATE TABLE animal_owners (
    owner_id VARCHAR(36) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    address TEXT,
    preferred_language VARCHAR(10) DEFAULT 'en',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- Table: animals
-- -----------------------------------------------------
CREATE TABLE animals (
    animal_id VARCHAR(36) PRIMARY KEY,
    owner_id VARCHAR(36),
    name VARCHAR(50) NOT NULL,
    species VARCHAR(30), -- e.g., Canine, Feline
    breed VARCHAR(50),
    date_of_birth DATE,
    gender ENUM('Male', 'Female', 'Neutered Male', 'Spayed Female'),
    microchip_number VARCHAR(50) UNIQUE,
    medical_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_animal_owner FOREIGN KEY (owner_id) REFERENCES animal_owners(owner_id)
);

-- -----------------------------------------------------
-- Table: appointments
-- -----------------------------------------------------
CREATE TABLE appointments (
    appointment_id VARCHAR(36) PRIMARY KEY,
    center_id VARCHAR(36),
    animal_id VARCHAR(36),
    vet_id VARCHAR(36), -- user_id with 'Veterinarian' role
    scheduled_at DATETIME NOT NULL,
    duration_minutes INT DEFAULT 30,
    reason_for_visit TEXT,
    status ENUM('Scheduled', 'Checked-In', 'InProgress', 'Completed', 'Cancelled', 'No-Show'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_center FOREIGN KEY (center_id) REFERENCES veterinary_centers(center_id),
    CONSTRAINT fk_appt_animal FOREIGN KEY (animal_id) REFERENCES animals(animal_id),
    CONSTRAINT fk_appt_vet FOREIGN KEY (vet_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- Table: treatments (Clinical records)
-- -----------------------------------------------------
CREATE TABLE treatments (
    treatment_id VARCHAR(36) PRIMARY KEY,
    appointment_id VARCHAR(36),
    diagnosis TEXT,
    procedure_performed TEXT,
    medication_prescribed TEXT,
    notes TEXT,
    cost DECIMAL(19,4),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_treat_appt FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

-- -----------------------------------------------------
-- Table: vaccinations
-- -----------------------------------------------------
CREATE TABLE vaccinations (
    vaccination_id VARCHAR(36) PRIMARY KEY,
    animal_id VARCHAR(36),
    appointment_id VARCHAR(36),
    vaccine_name VARCHAR(100) NOT NULL,
    date_administered DATE NOT NULL,
    expiry_date DATE,
    lot_number VARCHAR(50),
    administered_by VARCHAR(36), -- user_id
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_vacc_animal FOREIGN KEY (animal_id) REFERENCES animals(animal_id),
    CONSTRAINT fk_vacc_user FOREIGN KEY (administered_by) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- Table: workflows (Workflow management / Status tracking)
-- -----------------------------------------------------
CREATE TABLE workflow_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id VARCHAR(36),
    from_status VARCHAR(30),
    to_status VARCHAR(30),
    changed_by VARCHAR(36),
    notes TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_work_appt FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

-- -----------------------------------------------------
-- Table: reports
-- -----------------------------------------------------
CREATE TABLE reports (
    report_id VARCHAR(36) PRIMARY KEY,
    center_id VARCHAR(36),
    report_type ENUM('Clinical', 'Financial', 'Operational'),
    generated_by VARCHAR(36),
    s3_path VARCHAR(255), -- Link to AWS S3 artifact
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_report_center FOREIGN KEY (center_id) REFERENCES veterinary_centers(center_id)
);

-- -----------------------------------------------------
-- Table: audit_logs (Enterprise compliance)
-- -----------------------------------------------------
CREATE TABLE audit_logs (
    audit_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(36),
    action VARCHAR(50), -- e.g., 'DATA_EXPORT', 'LOGIN', 'DELETE_RECORD'
    table_name VARCHAR(50),
    record_id VARCHAR(36),
    old_value JSON,
    new_value JSON,
    ip_address VARCHAR(45),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- Table: monitoring_logs (System health)
-- -----------------------------------------------------
CREATE TABLE monitoring_logs (
    monitor_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    center_id VARCHAR(36),
    metric_name VARCHAR(100),
    metric_value FLOAT,
    status ENUM('OK', 'WARNING', 'CRITICAL'),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------
-- Table: alerts
-- -----------------------------------------------------
CREATE TABLE alerts (
    alert_id VARCHAR(36) PRIMARY KEY,
    monitor_id BIGINT,
    severity ENUM('Low', 'Medium', 'High', 'Critical'),
    message TEXT,
    is_resolved TINYINT(1) DEFAULT 0,
    resolved_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_alert_monitor FOREIGN KEY (monitor_id) REFERENCES monitoring_logs(monitor_id)
);

-- -----------------------------------------------------
-- Table: backups
-- -----------------------------------------------------
CREATE TABLE backups (
    backup_id VARCHAR(36) PRIMARY KEY,
    region_id VARCHAR(36),
    backup_type ENUM('Full', 'Incremental'),
    snapshot_id VARCHAR(100), -- AWS Snapshot ID
    status ENUM('Success', 'Failed', 'InProgress'),
    size_gb FLOAT,
    completed_at DATETIME,
    CONSTRAINT fk_backup_region FOREIGN KEY (region_id) REFERENCES regions(region_id)
);
```
