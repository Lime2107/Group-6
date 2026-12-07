-- Community Kitchen Co-op (CKC) Database Schema & Sample Data
-- Target DBMS: MySQL 8.0.40 | Database: ckc_db | User: cst8288

CREATE DATABASE IF NOT EXISTS ckc_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ckc_db;

GRANT ALL PRIVILEGES ON ckc_db.* TO 'cst8288'@'%';
FLUSH PRIVILEGES;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS training_sessions;
DROP TABLE IF EXISTS ledger_transactions;
DROP TABLE IF EXISTS work_orders;
DROP TABLE IF EXISTS maintenance_logs;
DROP TABLE IF EXISTS usage_sessions;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS equipment;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Users Table (Standard User, Trainer, Kitchen-Tech)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    user_type ENUM('User', 'Trainer', 'Kitchen-Tech') NOT NULL DEFAULT 'User',
    credit_balance DECIMAL(10, 2) NOT NULL DEFAULT 50.00,
    certifications VARCHAR(255) DEFAULT 'Baking Safety, Prep Safety, Thermal Safety',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Equipment Table (Baking, Prep, Cooking & Cold Stations)
CREATE TABLE equipment (
    equipment_id INT AUTO_INCREMENT PRIMARY KEY,
    asset_tag VARCHAR(30) NOT NULL UNIQUE,
    make VARCHAR(80) NOT NULL,
    model VARCHAR(80) NOT NULL,
    category VARCHAR(80) NOT NULL,
    station VARCHAR(80) NOT NULL,
    status ENUM('AVAILABLE', 'IN_USE', 'MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
    hourly_rate DECIMAL(10, 2) NOT NULL,
    wear_hours DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    wear_limit DECIMAL(10, 2) NOT NULL DEFAULT 500.00,
    consumable_type VARCHAR(100) NOT NULL,
    diagnostic_notes VARCHAR(255) DEFAULT 'Normal operating telemetry'
);

-- 3. Usage Sessions Table (Check-In / Check-Out & Real-Time Occupancy)
CREATE TABLE usage_sessions (
    session_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    equipment_id INT NOT NULL,
    check_in_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    check_out_time TIMESTAMP NULL,
    consumables_used VARCHAR(255) DEFAULT 'None',
    debits_charged DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_session_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_session_equipment FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id) ON DELETE CASCADE
);

-- 4. Inventory Table (Shared Ingredients & Consumables)
CREATE TABLE inventory (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit VARCHAR(30) NOT NULL,
    current_stock DECIMAL(10, 2) NOT NULL,
    daily_usage_rate DECIMAL(10, 2) NOT NULL,
    credit_cost_per_unit DECIMAL(10, 2) NOT NULL
);

-- 5. Maintenance Logs Table (Predictive Wear & Manual Calibration)
CREATE TABLE maintenance_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    equipment_id INT NOT NULL,
    tech_id INT NOT NULL,
    description VARCHAR(255) NOT NULL,
    hours_spent DECIMAL(10, 2) NOT NULL,
    credits_earned DECIMAL(10, 2) NOT NULL,
    alert_resolved BOOLEAN NOT NULL DEFAULT FALSE,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_maint_equipment FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id) ON DELETE CASCADE,
    CONSTRAINT fk_maint_tech FOREIGN KEY (tech_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 6. Work Orders Table (External Client Catering & Member Prep Requests)
CREATE TABLE work_orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    client_name VARCHAR(120) NOT NULL,
    assigned_tech_id INT NULL,
    description VARCHAR(255) NOT NULL,
    due_date DATE NOT NULL,
    credit_reward DECIMAL(10, 2) NOT NULL,
    status ENUM('OPEN', 'IN_PROGRESS', 'COMPLETED') NOT NULL DEFAULT 'OPEN',
    priority_notes VARCHAR(255) DEFAULT 'Standard catering prep',
    CONSTRAINT fk_order_tech FOREIGN KEY (assigned_tech_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- 7. Ledger Transactions Table (Monthly Credits, Debits & 10-Day Settlement)
CREATE TABLE ledger_transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    type ENUM('CREDIT', 'DEBIT') NOT NULL,
    description VARCHAR(255) NOT NULL,
    billing_month VARCHAR(7) NOT NULL,
    is_settled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ledger_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 8. Training Sessions Table (Trainer Safety Classes & Certifications)
CREATE TABLE training_sessions (
    session_id INT AUTO_INCREMENT PRIMARY KEY,
    trainer_id INT NOT NULL,
    title VARCHAR(120) NOT NULL,
    station_cert VARCHAR(80) NOT NULL,
    session_date DATE NOT NULL,
    attendee_count INT NOT NULL DEFAULT 1,
    credits_earned DECIMAL(10, 2) NOT NULL DEFAULT 30.00,
    CONSTRAINT fk_training_trainer FOREIGN KEY (trainer_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =====================================================================
-- SAMPLE DATA FOR DEMO AND TESTING (Password: password123)
-- =====================================================================

INSERT INTO users (name, email, password_hash, user_type, credit_balance, certifications) VALUES
('Alex Rivera', 'alex@ckc.ca', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'User', 120.00, 'Baking Safety, Prep Safety, Thermal Safety'),
('Maria Chen', 'maria@ckc.ca', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'Trainer', 240.00, 'Baking Safety, Prep Safety, Thermal Safety, Lead Instructor'),
('Sam Patel', 'sam@ckc.ca', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'Kitchen-Tech', 310.00, 'Baking Safety, Prep Safety, Thermal Safety, High-Voltage Repair'),
('Jordan Taylor', 'jordan@ckc.ca', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'User', 35.00, 'Baking Safety, Prep Safety');

INSERT INTO equipment (asset_tag, make, model, category, station, status, hourly_rate, wear_hours, wear_limit, consumable_type, diagnostic_notes) VALUES
('CKC-BAK-01', 'Bakers Pride', 'D-125 Deck Oven', 'Commercial Deck Oven', 'Baking Station', 'AVAILABLE', 15.00, 488.00, 500.00, 'Parchment & Natural Gas', 'Heating element approaching 500h threshold'),
('CKC-BAK-02', 'Bakers Pride', 'D-125 Deck Oven', 'Commercial Deck Oven', 'Baking Station', 'IN_USE', 15.00, 210.00, 500.00, 'Parchment & Natural Gas', 'Active sourdough batch in progress'),
('CKC-BAK-03', 'Rondo', 'STM-513 Dough Sheeter', 'Dough Sheeter', 'Baking Station', 'AVAILABLE', 15.00, 140.00, 500.00, 'Dusting Flour & Belt Oil', 'Roller tension calibrated'),
('CKC-PRP-01', 'Hobart', 'HL600 Legacy Mixer', 'Heavy Stand Mixer', 'Prep Station', 'AVAILABLE', 10.00, 394.00, 400.00, 'Food-Grade Sanitizer', 'Motor brushes nearing 400h limit'),
('CKC-PRP-02', 'Hobart', 'HL600 Legacy Mixer', 'Heavy Stand Mixer', 'Prep Station', 'MAINTENANCE', 10.00, 408.00, 400.00, 'Food-Grade Sanitizer', 'ALERT: Mixer motor exceeded 400h wear limit'),
('CKC-PRP-03', 'Robot Coupe', 'R402 Food Processor', 'Industrial Food Processor', 'Prep Station', 'AVAILABLE', 10.00, 95.00, 400.00, 'Sanitizer & Bowl Liners', 'Blade torque optimal'),
('CKC-CKG-01', 'Kolpak', 'QS7-0810-FT Cooler', 'Walk-in Cooler', 'Cooking & Cold Station', 'AVAILABLE', 12.00, 620.00, 1000.00, 'Refrigerant & Gasket Seals', 'Compressor holding steady at 2.4C'),
('CKC-CKG-02', 'Vulcan', '36S-6B Gas Range', 'Commercial Gas Range', 'Cooking & Cold Station', 'AVAILABLE', 12.00, 310.00, 500.00, 'Natural Gas & Degreaser', 'All 6 burners ignited cleanly'),
('CKC-CKG-03', 'Vulcan', '36S-6B Gas Range', 'Commercial Gas Range', 'Cooking & Cold Station', 'AVAILABLE', 12.00, 180.00, 500.00, 'Natural Gas & Degreaser', 'Pilot pressure nominal'),
('CKC-CKG-04', 'PolyScience', 'HydroPro Plus', 'Sous-Vide Circulator', 'Cooking & Cold Station', 'AVAILABLE', 12.00, 150.00, 500.00, 'BPA-Free Vacuum Pouches', 'Impeller descaled'),
('CKC-CKG-05', 'PolyScience', 'HydroPro Plus', 'Sous-Vide Circulator', 'Cooking & Cold Station', 'AVAILABLE', 12.00, 88.00, 500.00, 'BPA-Free Vacuum Pouches', 'Thermal probe accurate within 0.1C');

INSERT INTO usage_sessions (user_id, equipment_id, check_in_time, check_out_time, consumables_used, debits_charged) VALUES
(4, 2, DATE_SUB(NOW(), INTERVAL 2 HOUR), NULL, 'Organic Bread Flour (2 kg), Parchment Sheets (10)', 0.00),
(1, 1, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 45 HOUR), 'Organic Bread Flour (5 kg)', 55.00);

INSERT INTO inventory (item_name, category, unit, current_stock, daily_usage_rate, credit_cost_per_unit) VALUES
('Organic Bread Flour', 'Baking Dry Goods', 'kg', 18.00, 5.50, 2.00),
('Extra Virgin Olive Oil', 'Cooking Oils', 'L', 6.00, 1.80, 4.50),
('Active Dry Yeast', 'Baking Leaveners', 'kg', 4.50, 0.40, 6.00),
('Commercial Parchment Sheets', 'Baking Consumables', 'sheets', 120.00, 35.00, 0.25),
('Sous-Vide Vacuum Pouches', 'Packaging Supplies', 'pouches', 450.00, 25.00, 0.30),
('Compostable Takeout Boxes', 'Packaging Supplies', 'boxes', 280.00, 40.00, 0.50);

INSERT INTO maintenance_logs (equipment_id, tech_id, description, hours_spent, credits_earned, alert_resolved) VALUES
(5, 3, 'Motor bearing inspection and armature wear check triggered at 408h', 1.50, 30.00, FALSE),
(10, 3, 'Routine citric acid descaling and probe calibration', 1.00, 20.00, TRUE);

INSERT INTO work_orders (client_name, assigned_tech_id, description, due_date, credit_reward, status, priority_notes) VALUES
('Rideau Canal Cafe', NULL, 'Bake 80 artisan sourdough boules and 120 croissants', DATE_ADD(CURDATE(), INTERVAL 2 DAY), 95.00, 'OPEN', 'Urgent morning delivery'),
('Ottawa Tech Summit Catering', 3, 'Prep 150 sous-vide chicken portions with herb jus', DATE_ADD(CURDATE(), INTERVAL 4 DAY), 140.00, 'IN_PROGRESS', 'High-value corporate event'),
('Glebe Farmers Market Co-op', NULL, 'Batch-mix 40 kg brioche dough and portion into trays', DATE_ADD(CURDATE(), INTERVAL 2 DAY), 65.00, 'OPEN', 'Same due date, lower reward than Rideau Canal Cafe');

INSERT INTO ledger_transactions (user_id, amount, type, description, billing_month, is_settled) VALUES
(1, 55.00, 'DEBIT', 'Baking Station CKC-BAK-01 (3h) + 5kg Organic Bread Flour', DATE_FORMAT(CURDATE(), '%Y-%m'), FALSE),
(1, 30.00, 'CREDIT', 'Donated 15kg Local Pastry Flour to Co-op Pantry', DATE_FORMAT(CURDATE(), '%Y-%m'), FALSE),
(2, 60.00, 'CREDIT', 'Delivered 2 Food & Equipment Safety Certification Sessions', DATE_FORMAT(CURDATE(), '%Y-%m'), FALSE),
(3, 50.00, 'CREDIT', 'Logged 2.5 hrs equipment maintenance & calibration', DATE_FORMAT(CURDATE(), '%Y-%m'), FALSE),
(4, 48.00, 'DEBIT', 'Prep & Baking Station usage last week', DATE_FORMAT(CURDATE(), '%Y-%m'), FALSE);

INSERT INTO training_sessions (trainer_id, title, station_cert, session_date, attendee_count, credits_earned) VALUES
(2, 'Commercial Deck Oven & Dough Sheeter Safety', 'Baking Safety', DATE_SUB(CURDATE(), INTERVAL 5 DAY), 6, 30.00),
(2, 'Thermal Sous-Vide & Gas Range Operations', 'Thermal Safety', DATE_ADD(CURDATE(), INTERVAL 3 DAY), 4, 30.00);
