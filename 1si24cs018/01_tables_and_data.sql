-- ============================================================================
-- RENTAL PROPERTY MANAGEMENT SYSTEM (MySQL 8.4)
-- File 1 of 2: Database, tables and sample data
-- Run this file first, then run 02_queries.sql
-- ============================================================================

CREATE DATABASE IF NOT EXISTS rental_property_db;
USE rental_property_db;

-- Drop objects in reverse dependency order so the file can be re-run cleanly
DROP VIEW IF EXISTS vw_vacant_units;
DROP TABLE IF EXISTS RentPayment;
DROP TABLE IF EXISTS Tenant;
DROP TABLE IF EXISTS Unit;
DROP TABLE IF EXISTS Property;

-- ============================================================================
-- 1. TABLE DEFINITIONS (DDL)
-- ============================================================================

CREATE TABLE Property (
    property_id INT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    city        VARCHAR(60)  NOT NULL,
    owner_name  VARCHAR(100) NOT NULL
);

CREATE TABLE Unit (
    unit_id      VARCHAR(10)    PRIMARY KEY,
    property_id  INT            NOT NULL,
    unit_type    VARCHAR(20)    NOT NULL,
    monthly_rent DECIMAL(10, 2) NOT NULL,
    status       VARCHAR(20)    NOT NULL DEFAULT 'Vacant',
    CONSTRAINT fk_unit_property
        FOREIGN KEY (property_id) REFERENCES Property(property_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_unit_rent
        CHECK (monthly_rent > 0),
    CONSTRAINT chk_unit_type
        CHECK (unit_type IN ('1BHK', '2BHK', '3BHK', 'Studio')),
    CONSTRAINT chk_unit_status
        CHECK (status IN ('Vacant', 'Occupied', 'Maintenance'))
);

CREATE TABLE Tenant (
    tenant_id    INT          PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    phone        VARCHAR(15)  NOT NULL UNIQUE,
    unit_id      VARCHAR(10)  NOT NULL UNIQUE,
    move_in_date DATE         NOT NULL,
    CONSTRAINT fk_tenant_unit
        FOREIGN KEY (unit_id) REFERENCES Unit(unit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE RentPayment (
    payment_id INT            PRIMARY KEY,
    tenant_id  INT            NOT NULL,
    pay_month  CHAR(7)        NOT NULL,  -- Format: YYYY-MM
    amount     DECIMAL(10, 2) NOT NULL,
    status     VARCHAR(20)    NOT NULL,
    CONSTRAINT fk_payment_tenant
        FOREIGN KEY (tenant_id) REFERENCES Tenant(tenant_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_payment_amount
        CHECK (amount > 0),
    CONSTRAINT chk_payment_status
        CHECK (status IN ('Paid', 'Pending', 'Late')),
    CONSTRAINT uq_tenant_month
        UNIQUE (tenant_id, pay_month)
);

-- ============================================================================
-- 2. SAMPLE DATA (DML)
-- ============================================================================

INSERT INTO Property (property_id, name, city, owner_name) VALUES
(1, 'Sunrise Apartments',  'Bengaluru', 'Rajesh Sharma'),
(2, 'Greenwood Residency', 'Pune',      'Meera Deshmukh'),
(3, 'Lakeview Enclave',    'Hyderabad', 'Vikram Reddy'),
(4, 'Metro Heights',       'Chennai',   'Ananya Krishnan');

INSERT INTO Unit (unit_id, property_id, unit_type, monthly_rent, status) VALUES
-- Sunrise Apartments (3 vacant units, 2 occupied)
('U101', 1, '2BHK',   18000.00, 'Occupied'),
('U102', 1, '2BHK',   16500.00, 'Vacant'),
('U103', 1, '1BHK',   12000.00, 'Vacant'),
('U104', 1, '2BHK',   19500.00, 'Vacant'),
('U105', 1, '3BHK',   28000.00, 'Occupied'),

-- Greenwood Residency (3 vacant units, 1 occupied)
('U201', 2, '2BHK',   15000.00, 'Vacant'),
('U202', 2, '2BHK',   22000.00, 'Vacant'),
('U203', 2, '3BHK',   26000.00, 'Occupied'),
('U204', 2, '1BHK',   11500.00, 'Vacant'),

-- Lakeview Enclave (1 vacant unit, 2 occupied)
('U301', 3, '2BHK',   17500.00, 'Occupied'),
('U302', 3, '3BHK',   25000.00, 'Occupied'),
('U303', 3, '1BHK',   13000.00, 'Vacant'),

-- Metro Heights (1 vacant unit, 1 occupied)
('U401', 4, '2BHK',   18500.00, 'Occupied'),
('U402', 4, '2BHK',   17000.00, 'Vacant');

INSERT INTO Tenant (tenant_id, name, phone, unit_id, move_in_date) VALUES
(101, 'Aarav Mehta',        '9876501101', 'U101', '2025-04-01'),
(102, 'Priya Nair',         '9876501102', 'U105', '2025-07-15'),
(103, 'Rohan Kulkarni',     '9876501103', 'U203', '2026-01-10'),
(104, 'Sneha Rao',          '9876501104', 'U301', '2026-03-01'),
(105, 'Karthik Iyer',       '9876501105', 'U302', '2025-11-05'),
(106, 'Vikramaditya Joshi', '9876501106', 'U401', '2026-06-01');

INSERT INTO RentPayment (payment_id, tenant_id, pay_month, amount, status) VALUES
-- October 2026
(1001, 101, '2026-10', 18000.00, 'Paid'),
(1002, 102, '2026-10', 28000.00, 'Paid'),
(1003, 103, '2026-10', 26000.00, 'Paid'),
(1004, 104, '2026-10', 17500.00, 'Late'),
(1005, 105, '2026-10', 25000.00, 'Paid'),
(1006, 106, '2026-10', 18500.00, 'Paid'),

-- November 2026
(1007, 101, '2026-11', 18000.00, 'Paid'),
(1008, 102, '2026-11', 28000.00, 'Paid'),
(1009, 103, '2026-11', 26000.00, 'Late'),
(1010, 104, '2026-11', 17500.00, 'Paid'),
(1011, 105, '2026-11', 25000.00, 'Paid'),
(1012, 106, '2026-11', 18500.00, 'Paid'),

-- December 2026 (current month)
(1013, 101, '2026-12', 18000.00, 'Paid'),
(1014, 102, '2026-12', 28000.00, 'Pending'),
(1015, 103, '2026-12', 26000.00, 'Paid'),
(1016, 104, '2026-12', 17500.00, 'Late'),
(1017, 105, '2026-12', 25000.00, 'Paid'),
(1018, 106, '2026-12', 18500.00, 'Pending');
