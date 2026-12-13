-- ============================================================================
-- RENTAL PROPERTY MANAGEMENT SYSTEM (MySQL 8.4)
-- File 2 of 2: Queries 1 to 10
-- Run 01_tables_and_data.sql first. Re-run it before running this file again,
-- because Query 9 inserts a tenant and changes data.
-- ============================================================================

USE rental_property_db;

-- Query 1: Vacant 2BHK units under a given rent (Rs. 20,000), sorted by rent
SELECT u.unit_id,
       p.name AS property_name,
       p.city,
       u.unit_type,
       u.monthly_rent,
       u.status
FROM Unit u
JOIN Property p ON u.property_id = p.property_id
WHERE u.unit_type = '2BHK'
  AND u.status = 'Vacant'
  AND u.monthly_rent < 20000
ORDER BY u.monthly_rent ASC;

-- Query 2: Total rent collected per property per month (GROUP BY)
SELECT p.property_id,
       p.name AS property_name,
       rp.pay_month,
       SUM(rp.amount) AS total_rent_collected
FROM Property p
JOIN Unit u         ON p.property_id = u.property_id
JOIN Tenant t       ON u.unit_id = t.unit_id
JOIN RentPayment rp ON t.tenant_id = rp.tenant_id
WHERE rp.status = 'Paid'
GROUP BY p.property_id, p.name, rp.pay_month
ORDER BY rp.pay_month ASC, p.property_id ASC;

-- Query 3: Properties with more than 2 vacant units (HAVING)
SELECT p.property_id,
       p.name AS property_name,
       p.city,
       COUNT(u.unit_id) AS vacant_unit_count
FROM Property p
JOIN Unit u ON p.property_id = u.property_id
WHERE u.status = 'Vacant'
GROUP BY p.property_id, p.name, p.city
HAVING COUNT(u.unit_id) > 2;

-- Query 4: Tenant, unit and property details (multi-table JOIN)
SELECT t.tenant_id,
       t.name AS tenant_name,
       t.phone,
       t.move_in_date,
       u.unit_id,
       u.unit_type,
       u.monthly_rent,
       p.name AS property_name,
       p.city
FROM Tenant t
JOIN Unit u     ON t.unit_id = u.unit_id
JOIN Property p ON u.property_id = p.property_id
ORDER BY p.property_id, u.unit_id;

-- Query 5: Units with no tenant (LEFT JOIN ... IS NULL)
SELECT u.unit_id,
       p.name AS property_name,
       u.unit_type,
       u.monthly_rent,
       u.status
FROM Unit u
JOIN Property p    ON u.property_id = p.property_id
LEFT JOIN Tenant t ON u.unit_id = t.unit_id
WHERE t.tenant_id IS NULL
ORDER BY u.unit_id;

-- Query 6: Pending / late rent payments for the current month (2026-12)
SELECT rp.payment_id,
       t.name AS tenant_name,
       t.phone,
       p.name AS property_name,
       u.unit_id,
       rp.pay_month,
       rp.amount,
       rp.status
FROM RentPayment rp
JOIN Tenant t   ON rp.tenant_id = t.tenant_id
JOIN Unit u     ON t.unit_id = u.unit_id
JOIN Property p ON u.property_id = p.property_id
WHERE rp.pay_month = '2026-12'
  AND rp.status IN ('Pending', 'Late')
ORDER BY rp.status, t.name;

-- Query 7: Tenants paying rent above the average unit rent (subquery)
SELECT t.tenant_id,
       t.name AS tenant_name,
       u.unit_id,
       u.unit_type,
       u.monthly_rent
FROM Tenant t
JOIN Unit u ON t.unit_id = u.unit_id
WHERE u.monthly_rent > (SELECT AVG(monthly_rent) FROM Unit)
ORDER BY u.monthly_rent DESC;

-- Query 8: Tenants who never made a late payment (NOT EXISTS)
SELECT tenant_id,
       name AS tenant_name,
       phone,
       unit_id
FROM Tenant t
WHERE NOT EXISTS (
    SELECT 1
    FROM RentPayment rp
    WHERE rp.tenant_id = t.tenant_id
      AND rp.status = 'Late'
)
ORDER BY tenant_id;

-- Query 10: Create reusable view vw_vacant_units (CREATE VIEW)
-- Runs before Query 9 so the view still lists U402 as vacant, matching the report.
DROP VIEW IF EXISTS vw_vacant_units;

CREATE VIEW vw_vacant_units AS
SELECT u.unit_id,
       p.property_id,
       p.name AS property_name,
       p.city,
       p.owner_name,
       u.unit_type,
       u.monthly_rent
FROM Unit u
JOIN Property p ON u.property_id = p.property_id
WHERE u.status = 'Vacant';

SELECT * FROM vw_vacant_units ORDER BY monthly_rent ASC;

-- Query 9: Update unit status to 'Occupied' when a tenant moves in (UPDATE)
-- Kept last because it changes data: tenant 107 moves into U402.
INSERT INTO Tenant (tenant_id, name, phone, unit_id, move_in_date)
VALUES (107, 'Neha Verma', '9876501107', 'U402', '2026-12-11');

UPDATE Unit
SET status = 'Occupied'
WHERE unit_id = 'U402';

SELECT unit_id, property_id, unit_type, monthly_rent, status
FROM Unit
WHERE unit_id = 'U402';
