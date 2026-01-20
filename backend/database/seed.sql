USE hospital_lab_management;

-- Insert user roles
INSERT INTO user_roles
    (name, description)
VALUES
    ('Super Admin', 'Full system access'),
    ('Lab Director', 'Laboratory oversight and reporting'),
    ('Lab Technician', 'Sample processing and result entry'),
    ('Lab Assistant', 'Sample collection and basic data entry'),
    ('Doctor', 'Order creation and result viewing'),
    ('Data Entry Clerk', 'Patient registration and order entry');

-- Insert sample users (password: password123)
-- Using bcrypt hash for 'password123'
INSERT INTO users
    (email, password_hash, first_name, last_name, role_id)
VALUES
    ('admin@hospital.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System', 'Administrator', 1),
    ('director@hospital.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Lab', 'Director', 2),
    ('technician@hospital.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Jane', 'Smith', 3),
    ('assistant@hospital.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Doe', 4),
    ('doctor@hospital.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Dr. Sarah', 'Johnson', 5),
    ('clerk@hospital.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Data', 'Clerk', 6);

-- Insert sample patients
INSERT INTO patients
    (mrn, first_name, last_name, date_of_birth, gender, phone, email, address)
VALUES
    ('MRN000001', 'Alice', 'Williams', '1985-03-15', 'Female', '555-0101', 'alice.williams@email.com', '123 Main St, Anytown, USA'),
    ('MRN000002', 'Bob', 'Brown', '1978-07-22', 'Male', '555-0102', 'bob.brown@email.com', '456 Oak Ave, Somewhere, USA'),
    ('MRN000003', 'Carol', 'Davis', '1992-11-08', 'Female', '555-0103', 'carol.davis@email.com', '789 Pine Rd, Elsewhere, USA'),
    ('MRN000004', 'David', 'Johnson', '1988-05-20', 'Male', '555-0104', 'david.johnson@email.com', '321 Elm St, Nowhere, USA'),
    ('MRN000005', 'Emma', 'Wilson', '1995-09-12', 'Female', '555-0105', 'emma.wilson@email.com', '654 Maple Dr, Anywhere, USA');

-- Insert test categories
INSERT INTO test_categories
    (name, description)
VALUES
    ('Hematology', 'Blood-related tests'),
    ('Chemistry', 'Biochemical analysis'),
    ('Microbiology', 'Infectious disease testing'),
    ('Immunology', 'Immune system testing'),
    ('Pathology', 'Tissue and cell analysis');

-- Insert test catalog
INSERT INTO test_catalog
    (name, description, category_id, specimen_type, volume_required, turnaround_time_hours, price)
VALUES
    ('Complete Blood Count (CBC)', 'Comprehensive blood analysis including RBC, WBC, platelets', 1, 'Whole Blood', '3-5 mL', 2, 75.00),
    ('Basic Metabolic Panel', 'Glucose, electrolytes, kidney function tests', 2, 'Serum', '5-7 mL', 4, 60.00),
    ('Lipid Profile', 'Cholesterol and triglyceride levels', 2, 'Serum', '5-7 mL', 12, 80.00),
    ('HbA1c', 'Average blood sugar levels', 2, 'Whole Blood', '2-3 mL', 24, 45.00),
    ('Urinalysis', 'Comprehensive urine analysis', 1, 'Urine', '15-30 mL', 4, 35.00),
    ('Blood Culture', 'Detection of bacteria in blood', 3, 'Blood', '20 mL', 48, 150.00),
    ('Thyroid Function Tests', 'TSH, T3, T4 levels', 2, 'Serum', '5-7 mL', 24, 90.00),
    ('Liver Function Tests', 'ALT, AST, bilirubin levels', 2, 'Serum', '5-7 mL', 8, 70.00);

-- Insert sample suppliers
INSERT INTO suppliers
    (name, contact_person, phone, email, address)
VALUES
    ('BioMedical Supplies Inc.', 'Mike Johnson', '555-2001', 'mike@biomedsupplies.com', '100 Supply Lane, Medical City, USA'),
    ('Lab Equipment Co.', 'Lisa Chen', '555-2002', 'lisa@labequipment.com', '200 Equipment Ave, Science Park, USA'),
    ('Reagent Masters', 'Tom Wilson', '555-2003', 'tom@reagentmasters.com', '300 Chemical Blvd, Research District, USA'),
    ('Precision Instruments', 'Sarah Davis', '555-2004', 'sarah@precisioninst.com', '400 Instrument Way, Tech Valley, USA');

-- Insert sample inventory items
INSERT INTO inventory_items
    (name, category, supplier_id, catalog_number, unit_of_measure, current_stock, minimum_stock, unit_cost, lot_tracking, expiry_tracking)
VALUES
    ('CBC Reagent Kit', 'Reagent', 3, 'CBC-RK-001', 'Kit', 25, 5, 150.00, TRUE, TRUE),
    ('Blood Collection Tubes - EDTA', 'Consumable', 1, 'BCT-EDTA-005', 'Box of 100', 15, 10, 45.00, FALSE, FALSE),
    ('Blood Collection Tubes - Serum', 'Consumable', 1, 'BCT-SERUM-005', 'Box of 100', 12, 10, 45.00, FALSE, FALSE),
    ('Microscope Slides', 'Consumable', 1, 'MS-100', 'Box of 72', 8, 5, 25.00, FALSE, FALSE),
    ('Centrifuge Maintenance Kit', 'Maintenance', 2, 'CMK-200', 'Kit', 3, 1, 300.00, TRUE, FALSE),
    ('Pipette Tips - 1000µL', 'Consumable', 1, 'PT-1000', 'Box of 960', 20, 5, 85.00, FALSE, FALSE),
    ('Glucose Test Strips', 'Reagent', 3, 'GTS-050', 'Box of 50', 30, 10, 120.00, TRUE, TRUE),
    ('Incubator Temperature Probe', 'Equipment', 4, 'ITP-300', 'Each', 2, 1, 250.00, FALSE, FALSE);

-- Insert sample QC samples
INSERT INTO qc_samples
    (lot_number, test_id, level, expected_value, target_range, expiry_date)
VALUES
    ('QC-CBC-001', 1, 'Level 1', 5.0, '4.5-5.5', '2024-12-31'),
    ('QC-CBC-002', 1, 'Level 2', 8.0, '7.5-8.5', '2024-12-31'),
    ('QC-BMP-001', 2, 'Level 1', 90.0, '85-95', '2024-11-30'),
    ('QC-HBA1C-001', 4, 'Level 1', 6.5, '6.0-7.0', '2024-10-31');

-- Insert sample orders
INSERT INTO lab_orders
    (order_number, patient_id, doctor_id, priority, notes)
VALUES
    ('ORD-2024-000001', 1, 5, 'Routine', 'Annual checkup'),
    ('ORD-2024-000002', 2, 5, 'Urgent', 'Patient showing symptoms'),
    ('ORD-2024-000003', 3, 5, 'STAT', 'Emergency case'),
    ('ORD-2024-000004', 1, 5, 'Routine', 'Follow-up test'),
    ('ORD-2024-000005', 4, 5, 'Routine', 'Pre-surgery screening');

-- Insert sample order items
INSERT INTO lab_order_items
    (order_id, test_id, status)
VALUES
    (1, 1, 'Completed'),
    -- CBC
    (1, 2, 'Completed'),
    -- BMP
    (2, 1, 'In Process'),
    -- CBC
    (2, 5, 'Ordered'),
    -- Urinalysis
    (3, 6, 'Sample Collected'),
    -- Blood Culture
    (3, 2, 'Ordered'),
    -- BMP
    (4, 4, 'Ordered'),
    -- HbA1c
    (5, 1, 'Ordered'),
    -- CBC
    (5, 7, 'Ordered');
-- Thyroid Function Tests

-- Insert sample samples
INSERT INTO samples
    (barcode, order_id, test_id, specimen_type, volume, collection_date, collected_by, status, storage_location)
VALUES
    ('SMP001', 1, 1, 'Whole Blood', '3 mL', NOW(), 4, 'Completed', 'Refrigerator A1'),
    ('SMP002', 1, 2, 'Serum', '5 mL', NOW(), 4, 'Completed', 'Refrigerator A2'),
    ('SMP003', 2, 1, 'Whole Blood', '3 mL', NOW(), 4, 'In Process', 'Refrigerator B1'),
    ('SMP004', 3, 6, 'Blood', '20 mL', NOW(), 4, 'Collected', 'Room Temperature'),
    ('SMP005', 5, 1, 'Whole Blood', '3 mL', NOW(), 4, 'Received', 'Refrigerator C1');

-- Update order items with sample IDs
UPDATE lab_order_items SET sample_id = 1 WHERE order_id = 1 AND test_id = 1;
UPDATE lab_order_items SET sample_id = 2 WHERE order_id = 1 AND test_id = 2;
UPDATE lab_order_items SET sample_id = 3 WHERE order_id = 2 AND test_id = 1;
UPDATE lab_order_items SET sample_id = 4 WHERE order_id = 3 AND test_id = 6;
UPDATE lab_order_items SET sample_id = 5 WHERE order_id = 5 AND test_id = 1;

-- Insert sample results
INSERT INTO results
    (sample_id, parameter_name, value, unit, reference_range, status, result_date, verified_by)
VALUES
    (1, 'Hemoglobin', '13.5', 'g/dL', '12.0-16.0', 'Verified', NOW(), 3),
    (1, 'White Blood Cells', '6.2', '10^3/µL', '4.5-11.0', 'Verified', NOW(), 3),
    (1, 'Red Blood Cells', '4.8', '10^6/µL', '4.2-5.4', 'Verified', NOW(), 3),
    (1, 'Platelets', '280', '10^3/µL', '150-400', 'Verified', NOW(), 3),
    (2, 'Glucose', '95', 'mg/dL', '70-100', 'Verified', NOW(), 3),
    (2, 'Sodium', '140', 'mmol/L', '136-145', 'Verified', NOW(), 3),
    (2, 'Potassium', '4.2', 'mmol/L', '3.5-5.0', 'Verified', NOW(), 3);

-- Insert sample inventory transactions
INSERT INTO inventory_transactions
    (item_id, transaction_type, quantity, unit_cost, performed_by, reference_number, notes)
VALUES
    (1, 'Purchase', 10, 150.00, 1, 'PO-001', 'Initial stock'),
    (2, 'Purchase', 5, 45.00, 1, 'PO-002', 'Monthly replenishment'),
    (3, 'Usage', -2, 45.00, 3, 'USG-001', 'Used for CBC tests'),
    (4, 'Usage', -1, 25.00, 3, 'USG-002', 'Used for slide preparation'),
    (5, 'Purchase', 2, 300.00, 1, 'PO-003', 'Preventive maintenance'),
    (6, 'Usage', -5, 85.00, 3, 'USG-003', 'Used for sample processing'),
    (7, 'Purchase', 5, 120.00, 1, 'PO-004', 'QC monitoring');

-- Create a few audit log entries
INSERT INTO audit_logs
    (table_name, record_id, action, new_values, user_id, ip_address)
VALUES
    ('patients', 1, 'INSERT', JSON_OBJECT('mrn', 'MRN000001', 'first_name', 'Alice'), 6, '192.168.1.100'),
    ('lab_orders', 1, 'INSERT', JSON_OBJECT('order_number', 'ORD-2024-000001'), 5, '192.168.1.101'),
    ('samples', 1, 'INSERT', JSON_OBJECT('barcode', 'SMP001'), 4, '192.168.1.102');

SELECT 'Database setup completed successfully!' AS message;
