-- 03-dq-checks.sql
-- Project: Outpatient Orthopedic Consult for Knee Pain
-- Purpose: Find the 9 planted errors (E1 to E9) in the sample data.
-- Database: SQLite. Foreign keys must be OFF (PRAGMA foreign_keys; returns 0).
-- Note: Checks find problems. They do not fix data.

-- Check ID: E1
-- Rule: Every charge that has a claim_id must point to an existing claim.
-- Dimension: Consistency (a charge points to a claim in another table, and the two must agree).
-- Expected result: 1 row. Charge 9101 links to claim_id 10999 which does not exist in claim table.
--   Must not flag the charge that links to a existing claim.
--   Must not flag charge_id 9005, 9006, 9007 and 9008 because the patients either do not have insurance coverage or did not pass eligibility check.

SELECT c.claim_id, c.charge_id AS charge_id, cl.claim_id AS matched_claim_id
FROM charge c
LEFT JOIN claim cl
ON c.claim_id = cl.claim_id
WHERE cl.claim_id IS NULL AND
      c.claim_id IS NOT NULL;


-- Check ID: E2
-- Rule: Claim total equals sum of its charge amounts.
-- Dimension: Consistency (the claim total must match the sum of its charges, across two tables).
-- Expected result: 1 row. Claim 10102, charge sum 250.00, total_amount 300.00.
--   Must not flag the claim that total charge is equal to the total claim amount.
--   There is no claim with no charges.
--   There are charges with empty claim.

SELECT c.claim_id, ROUND(SUM(c.amount),2) as total_charge, cl.total_amount
FROM charge c
JOIN claim cl
ON c.claim_id = cl.claim_id
GROUP BY c.claim_id, cl.total_amount
HAVING ROUND(SUM(c.amount),2) != cl.total_amount;


-- Check ID: E3
-- Rule: Every result must point to an existing imaging order.
-- Dimension: Consistency (Foreign key must link to another table's primary key).
-- Expected result: 1 row, result 7103, which points to order 6999. That order does not exist.
--   Must not flag results whose order_id exists in imaging_order.
--   Order 6011 has no result on purpose. This check does not look in that direction.
--   No result has a NULL order_id.
SELECT r.result_id, r.order_id, i.order_id as match_order_id
FROM result r
LEFT JOIN imaging_order i
ON r.order_id = i.order_id
WHERE i.order_id IS NULL;


-- Check ID: E4
-- Rule: Paid amount should not be more than total amount.
-- Dimension: Consistency (two columns in the same row disagree).
-- Expected result: 1 row, claim 10104 (paid 300.00, total 250.00).
--   Must not flag claims with a blank paid_amount (S8, S9) or where paid equals total.
SELECT *
FROM claim
WHERE paid_amount > total_amount;


-- Check ID: E5
-- Rule: MRN must be unique.
-- Dimension: Uniqueness (each patient has one MRN and no two patients share it).
-- Expected result: 1 row. The MRN-000123 shared by patients 1001 and 1013, count 2.
--   Must not flag MRNs that belong to only one patient.
--   No patient has a NULL MRN or an empty MRN, so the check is safe.

SELECT mrn, COUNT(*) as mrn_count
FROM patient
GROUP BY mrn
HAVING COUNT(*) > 1;

-- Check ID: E6
-- Rule: Created time must be before appointment time.
-- Dimension: Consistency (creation time must come before the appointment time).
-- Expected result: 1 row, appointment 2106.
--   Must not flag appointments created before the appointment time.
SELECT *
FROM appointment
WHERE appointment_datetime <= create_datetime;


-- Check ID: E7
-- Rule: member_id is required. It must not be NULL or an empty string.
-- Dimension: Completeness (required field must have a value).
-- Expected result: 1 row, coverage 3107 (empty string).
--   Must not flag coverage rows that have a real member_id.
SELECT coverage_id, member_id
FROM coverage
WHERE member_id IS NULL OR
	  member_id = '';
	  

-- Check ID: E8
-- Rule: Status value can only be Ready, Submitted, Accepted, Rejected, Paid.
-- Dimension: Validity (values are not allowed).
-- Expected result: 1 row, claim 10108 (status Pending).
--   Must not flag claims with status Ready, Submitted, Accepted, Rejected or Paid.
SELECT claim_id, status
FROM claim
WHERE status NOT IN ('Ready', 'Submitted', 'Accepted', 'Rejected', 'Paid');

	  
-- Check ID: E9
-- Rule: A completed order should have at least one result.
-- Dimension: Consistency (Order with completed status must have at least one result).
-- Expected result: 1 row. Imaging order 6109, an order with completed status, but does not point to any result.
--   Must not flag completed orders with result.
--   Order 6011 has status Ordered with no result on purpose.

SELECT o.order_id AS order_id, o.status, r.order_id AS matched_result_order_id
FROM imaging_order o
LEFT JOIN result r
ON o.order_id = r.order_id
WHERE o.status = 'Completed' AND r.order_id IS NULL;
