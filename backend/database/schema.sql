-- Hospital Lab Management System Database Schema (Fixed)
-- Drop and recreate database
DROP DATABASE IF EXISTS hospital_lab_management;
CREATE DATABASE hospital_lab_management;
USE hospital_lab_management;

-- Set default storage engine
SET default_storage_engine
= INNODB;

-- Users and Authentication (Define first as other tables reference it)
CREATE TABLE user_roles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR
(50) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR
(100) UNIQUE NOT NULL,
    password_hash VARCHAR
(255) NOT NULL,
    first_name VARCHAR
(50) NOT NULL,
    last_name VARCHAR
(50) NOT NULL,
    role_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(role_id) REFERENCES user_roles
(id) ON
DELETE RESTRICT
);

-- Patient Management
CREATE TABLE patients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    mrn VARCHAR
(20) UNIQUE NOT NULL,
    first_name VARCHAR
(50) NOT NULL,
    last_name VARCHAR
(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM
('Male', 'Female', 'Other') NOT NULL,
    phone VARCHAR
(20),
    email VARCHAR
(100),
    address TEXT,
    emergency_contact_name VARCHAR
(100),
    emergency_contact_phone VARCHAR
(20),
    insurance_provider VARCHAR
(100),
    insurance_number VARCHAR
(50),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP
);

-- Test Catalog Management
CREATE TABLE test_categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR
(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE test_catalog (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR
(100) NOT NULL,
    description TEXT,
    category_id INT NOT NULL,
    specimen_type VARCHAR
(100) NOT NULL,
    volume_required VARCHAR
(50),
    turnaround_time_hours INT DEFAULT 24,
    price DECIMAL
(10,2),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(category_id) REFERENCES test_categories
(id) ON
DELETE RESTRICT
);

-- Order Management (Tables that don't depend on samples table)
CREATE TABLE lab_orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR
(50) UNIQUE NOT NULL,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM
('Pending', 'In Progress', 'Completed', 'Cancelled') DEFAULT 'Pending',
    priority ENUM
('Routine', 'Urgent', 'STAT') DEFAULT 'Routine',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(patient_id) REFERENCES patients
(id) ON
DELETE RESTRICT,
    FOREIGN KEY (doctor_id)
REFERENCES users
(id) ON
DELETE RESTRICT
);

-- Order Items (Temporarily without sample_id foreign key - will add after samples table)
CREATE TABLE lab_order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    test_id INT NOT NULL,
    status ENUM
('Ordered', 'Sample Collected', 'In Process', 'Completed', 'Cancelled') DEFAULT 'Ordered',
    sample_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(order_id) REFERENCES lab_orders
(id) ON
DELETE CASCADE,
    FOREIGN KEY (test_id)
REFERENCES test_catalog
(id) ON
DELETE RESTRICT
);

-- Sample Management
CREATE TABLE samples (
    id INT PRIMARY KEY AUTO_INCREMENT,
    barcode VARCHAR
(50) UNIQUE NOT NULL,
    order_id INT NOT NULL,
    test_id INT NOT NULL,
    specimen_type VARCHAR
(100) NOT NULL,
    volume VARCHAR
(50),
    collection_date TIMESTAMP,
    collection_time TIME,
    collected_by INT,
    status ENUM
('Collected', 'In Transit', 'Received', 'In Process', 'Completed') DEFAULT 'Collected',
    storage_location VARCHAR
(100),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(order_id) REFERENCES lab_orders
(id) ON
DELETE CASCADE,
    FOREIGN KEY (test_id)
REFERENCES test_catalog
(id) ON
DELETE RESTRICT,
    FOREIGN KEY (collected_by)
REFERENCES users
(id) ON
DELETE
SET NULL
);

-- Now add the missing foreign key to lab_order_items
ALTER TABLE lab_order_items 
ADD CONSTRAINT fk_lab_order_items_sample 
FOREIGN KEY (sample_id) REFERENCES samples(id) ON DELETE SET NULL;

-- Results Management
CREATE TABLE results (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sample_id INT NOT NULL,
    parameter_name VARCHAR
(100) NOT NULL,
    value TEXT,
    unit VARCHAR
(20),
    reference_range VARCHAR
(100),
    status ENUM
('Pending', 'Completed', 'Verified', 'Corrected') DEFAULT 'Pending',
    result_date TIMESTAMP,
    verified_by INT,
    verified_at TIMESTAMP NULL,
    instrument_id VARCHAR
(50),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(sample_id) REFERENCES samples
(id) ON
DELETE CASCADE,
    FOREIGN KEY (verified_by)
REFERENCES users
(id) ON
DELETE
SET NULL
);

-- Quality Control
CREATE TABLE qc_samples (
    id INT PRIMARY KEY AUTO_INCREMENT,
    lot_number VARCHAR
(50) NOT NULL,
    test_id INT NOT NULL,
    level ENUM
('Level 1', 'Level 2', 'Level 3') NOT NULL,
    expected_value DECIMAL
(10,2),
    target_range VARCHAR
(50),
    expiry_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY
(test_id) REFERENCES test_catalog
(id) ON
DELETE CASCADE
);

CREATE TABLE qc_results (
    id INT PRIMARY KEY AUTO_INCREMENT,
    qc_sample_id INT NOT NULL,
    test_id INT NOT NULL,
    run_date DATE NOT NULL,
    run_time TIME NOT NULL,
    value DECIMAL
(10,2),
    status ENUM
('Pass', 'Fail', 'Warning') DEFAULT 'Pass',
    instrument_id VARCHAR
(50),
    performed_by INT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY
(qc_sample_id) REFERENCES qc_samples
(id) ON
DELETE CASCADE,
    FOREIGN KEY (test_id)
REFERENCES test_catalog
(id) ON
DELETE CASCADE,
    FOREIGN KEY (performed_by)
REFERENCES users
(id) ON
DELETE
SET NULL
);

-- Inventory Management
CREATE TABLE suppliers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR
(100) NOT NULL,
    contact_person VARCHAR
(100),
    phone VARCHAR
(20),
    email VARCHAR
(100),
    address TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE inventory_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR
(100) NOT NULL,
    category ENUM
('Reagent', 'Consumable', 'Equipment', 'Maintenance') NOT NULL,
    supplier_id INT,
    catalog_number VARCHAR
(50),
    unit_of_measure VARCHAR
(20),
    current_stock INT DEFAULT 0,
    minimum_stock INT DEFAULT 0,
    unit_cost DECIMAL
(10,2),
    lot_tracking BOOLEAN DEFAULT FALSE,
    expiry_tracking BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON
UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY
(supplier_id) REFERENCES suppliers
(id) ON
DELETE
SET NULL
);

CREATE TABLE inventory_transactions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    item_id INT NOT NULL,
    transaction_type ENUM
('Purchase', 'Usage', 'Adjustment', 'Expiry', 'Transfer') NOT NULL,
    quantity INT NOT NULL,
    unit_cost DECIMAL
(10,2),
    lot_number VARCHAR
(50),
    expiry_date DATE,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    performed_by INT,
    reference_number VARCHAR
(50),
    notes TEXT,
    FOREIGN KEY
(item_id) REFERENCES inventory_items
(id) ON
DELETE CASCADE,
    FOREIGN KEY (performed_by)
REFERENCES users
(id) ON
DELETE
SET NULL
);

-- Audit Logging
CREATE TABLE audit_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    table_name VARCHAR
(50) NOT NULL,
    record_id INT NOT NULL,
    action ENUM
('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    old_values JSON,
    new_values JSON,
    user_id INT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR
(45),
    FOREIGN KEY
(user_id) REFERENCES users
(id) ON
DELETE
SET NULL
);

-- Indexes for performance
CREATE INDEX idx_patients_mrn ON patients(mrn);
CREATE INDEX idx_patients_name ON patients(first_name, last_name);
CREATE INDEX idx_orders_patient ON lab_orders(patient_id);
CREATE INDEX idx_orders_status ON lab_orders(status);
CREATE INDEX idx_orders_date ON lab_orders(order_date);
CREATE INDEX idx_samples_barcode ON samples(barcode);
CREATE INDEX idx_samples_order ON samples(order_id);
CREATE INDEX idx_results_sample ON results(sample_id);
CREATE INDEX idx_results_status ON results(status);
CREATE INDEX idx_inventory_category ON inventory_items(category);
CREATE INDEX idx_audit_logs_table ON audit_logs(table_name, timestamp);
