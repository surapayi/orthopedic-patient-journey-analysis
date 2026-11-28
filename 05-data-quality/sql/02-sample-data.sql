-- 02-sample-data.sql
-- Loads made-up rows into the 10 tables.
-- All data is synthetic. Nothing comes from a real clinic or patient.
-- Scenario and error IDs (S1, E5, ...) match sample-data-plan.md.
-- Run 01-create-tables.sql first. To run this file again, run 01 first.
--
-- Batches in this file:
--   Batch 1: all patients, and scenario S1 (full happy path)
-- Dates are in the past so that Paid claims make sense.

PRAGMA foreign_keys = OFF;

-- =====================================================================
-- Batch 1a: patients 1001 to 1013
-- 1001 to 1010 are the normal scenarios S1 to S10.
-- 1011 is S11 and 1012 is S12.
-- 1013 is planted error E5: same MRN as patient 1001.
-- Patient 1005 has an empty address on purpose (address is optional).
-- =====================================================================
INSERT INTO patient (patient_id, name, birth_date, address, mrn) VALUES
(1001, 'Anna Reyes',    '1968-04-12', '100 Sample Ave, Springfield, WA 98000', 'MRN-000123'),
(1002, 'Ben Carter',    '1975-09-03', '102 Sample Ave, Springfield, WA 98000', 'MRN-000124'),
(1003, 'Carla Nguyen',  '1982-01-27', '104 Sample Ave, Springfield, WA 98000', 'MRN-000125'),
(1004, 'David Okafor',  '1959-11-15', '106 Sample Ave, Springfield, WA 98000', 'MRN-000126'),
(1005, 'Elena Petrova', '1990-06-08', NULL,                                    'MRN-000127'),
(1006, 'Frank Dubois',  '1971-03-22', '110 Sample Ave, Springfield, WA 98000', 'MRN-000128'),
(1007, 'Grace Kim',     '1963-12-30', '112 Sample Ave, Springfield, WA 98000', 'MRN-000129'),
(1008, 'Henry Alvarez', '1985-07-19', '114 Sample Ave, Springfield, WA 98000', 'MRN-000130'),
(1009, 'Irene Novak',   '1978-02-14', '116 Sample Ave, Springfield, WA 98000', 'MRN-000131'),
(1010, 'James Tanaka',  '1954-10-05', '118 Sample Ave, Springfield, WA 98000', 'MRN-000132'),
(1011, 'Karen Singh',   '1969-05-21', '120 Sample Ave, Springfield, WA 98000', 'MRN-000133'),
(1012, 'Luis Moreno',   '1988-08-09', '122 Sample Ave, Springfield, WA 98000', 'MRN-000134'),
-- E5 (planted error): a different person with the same MRN as patient 1001
(1013, 'Mia Johnson',   '1995-04-17', '124 Sample Ave, Springfield, WA 98000', 'MRN-000123');

-- =====================================================================
-- Batch 1b: S1 full happy path (patient 1001)
-- Appointment, active coverage, eligibility check, finished encounter,
-- right knee X-ray with a Final result, a filled prescription,
-- two charges on one Paid claim.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2001, 1001, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 3', '2026-09-14 09:30', 'Chronic right knee pain', '2026-09-02 14:05');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3001, 1001, 'MEM-778899', 'Sample PPO Gold', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4001, 3001, 2001, '2026-09-13 08:00', 1, 40.00, 1500.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5001, 1001, 2001, 'Finished', 'Dr. Sample Lee', '2026-09-14 09:22', 'Chronic right knee pain');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6001, 5001, 'Completed', 'Dr. Sample Lee', '73560', 'M25.561', '2026-09-14 09:50', 'Right', 'Routine');

INSERT INTO result (result_id, order_id, status, result_text, issued_at, exam_datetime, reader, image_reference) VALUES
(7001, 6001, 'Final', 'No fracture. Mild joint space narrowing.', '2026-09-14 11:10', '2026-09-14 10:05', 'Dr. Sample Chen', 'IMG-STUDY-0001');

-- medication_code is a real RxNorm code from RxNav. 197807 is ibuprofen 800 MG Oral Tablet
INSERT INTO prescription (prescription_id, encounter_id, prescriber, prescribed_at, medication_code, medication_dose, directions, status, pharmacy_id) VALUES
(8001, 5001, 'Dr. Sample Lee', '2026-09-14 11:30', '197807', '1 tablet', 'Take 1 tablet by mouth every 8 hours with food', 'Filled', 'PHARM-0001');

-- Claim is loaded before its charges, because charges point to it.
INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10001, 5001, 3001, 'Paid', 400.00, '2026-09-15 16:00', 280.00, 120.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9001, 5001, 10001, 'Dr. Sample Lee', '2026-09-14', '99204', 'M25.561', 1, 250.00),
(9002, 5001, 10001, 'Dr. Sample Lee', '2026-09-14', '73560', 'M25.561', 1, 150.00);

-- =====================================================================
-- S2 walk-in (patient 1002)
-- No appointment. The encounter and the eligibility check both have an
-- empty appointment_id. Active coverage, left knee X-ray with a Final
-- result, a prescription, two charges on one Paid claim.
-- =====================================================================
INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3002, 1002, 'MEM-112233', 'Sample HMO Silver', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4002, 3002, NULL, '2026-09-16 09:45', 1, 30.00, 2000.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5002, 1002, NULL, 'Finished', 'Dr. Sample Lee', '2026-09-16 09:40', 'Left knee pain, walk-in');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6002, 5002, 'Completed', 'Dr. Sample Lee', '73560', 'M25.562', '2026-09-16 10:05', 'Left', 'Routine');

INSERT INTO result (result_id, order_id, status, result_text, issued_at, exam_datetime, reader, image_reference) VALUES
(7002, 6002, 'Final', 'No fracture seen.', '2026-09-16 11:00', '2026-09-16 10:20', 'Dr. Sample Chen', 'IMG-STUDY-0002');

INSERT INTO prescription (prescription_id, encounter_id, prescriber, prescribed_at, medication_code, medication_dose, directions, status, pharmacy_id) VALUES
(8002, 5002, 'Dr. Sample Lee', '2026-09-16 11:30', '197807', '1 tablet', 'Take 1 tablet by mouth every 8 hours with food', 'Sent', 'PHARM-0002');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10002, 5002, 3002, 'Paid', 400.00, '2026-09-17 15:30', 300.00, 100.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9003, 5002, 10002, 'Dr. Sample Lee', '2026-09-16', '99204', 'M25.562', 1, 250.00),
(9004, 5002, 10002, 'Dr. Sample Lee', '2026-09-16', '73560', 'M25.562', 1, 150.00);

-- =====================================================================
-- S3 self-pay (patient 1003)
-- Appointment and encounter, right knee X-ray with a Final result.
-- No coverage, no eligibility check, no claim.
-- Both charges have an empty claim_id.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2003, 1003, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 2', '2026-09-18 10:00', 'Right knee pain', '2026-09-10 11:20');

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5003, 1003, 2003, 'Finished', 'Dr. Sample Lee', '2026-09-18 09:55', 'Right knee pain');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6003, 5003, 'Completed', 'Dr. Sample Lee', '73560', 'M25.561', '2026-09-18 10:20', 'Right', 'Routine');

INSERT INTO result (result_id, order_id, status, result_text, issued_at, exam_datetime, reader, image_reference) VALUES
(7003, 6003, 'Final', 'No fracture seen.', '2026-09-18 11:15', '2026-09-18 10:35', 'Dr. Sample Chen', 'IMG-STUDY-0003');

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9005, 5003, NULL, 'Dr. Sample Lee', '2026-09-18', '99204', 'M25.561', 1, 250.00),
(9006, 5003, NULL, 'Dr. Sample Lee', '2026-09-18', '73560', 'M25.561', 1, 150.00);

-- =====================================================================
-- S4 inactive coverage (patient 1004)
-- Coverage row exists, but the eligibility check says is_active = 0.
-- copay and deductible are empty because the payer gave no benefits.
-- The visit still happens, with a left knee X-ray (Final result) and a
-- prescription. The charges are not sent to the payer, so claim_id is
-- empty. There is no claim.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2004, 1004, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 3', '2026-09-21 14:00', 'Left knee pain', '2026-09-12 09:40');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3004, 1004, 'MEM-445566', 'Sample PPO Basic', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4004, 3004, 2004, '2026-09-20 08:15', 0, NULL, NULL);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5004, 1004, 2004, 'Finished', 'Dr. Sample Lee', '2026-09-21 13:50', 'Left knee pain');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6004, 5004, 'Completed', 'Dr. Sample Lee', '73560', 'M25.562', '2026-09-21 14:15', 'Left', 'Routine');

INSERT INTO result (result_id, order_id, status, result_text, issued_at, exam_datetime, reader, image_reference) VALUES
(7004, 6004, 'Final', 'No fracture seen.', '2026-09-21 15:10', '2026-09-21 14:30', 'Dr. Sample Chen', 'IMG-STUDY-0004');

INSERT INTO prescription (prescription_id, encounter_id, prescriber, prescribed_at, medication_code, medication_dose, directions, status, pharmacy_id) VALUES
(8004, 5004, 'Dr. Sample Lee', '2026-09-21 15:30', '197807', '1 tablet', 'Take 1 tablet by mouth every 8 hours with food', 'Received', 'PHARM-0004');

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9007, 5004, NULL, 'Dr. Sample Lee', '2026-09-21', '99204', 'M25.562', 1, 250.00),
(9008, 5004, NULL, 'Dr. Sample Lee', '2026-09-21', '73560', 'M25.562', 1, 150.00);

-- =====================================================================
-- S5 no-show (patient 1005)
-- Appointment with status No-show. The eligibility check was run the day
-- before. No encounter and no charges.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2005, 1005, 'Dr. Sample Lee', 'New patient', 'No-show', 'Ortho Clinic, Room 3', '2026-09-23 11:00', 'Chronic right knee pain', '2026-09-14 10:30');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3005, 1005, 'MEM-556677', 'Sample PPO Gold', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4005, 3005, 2005, '2026-09-22 08:30', 1, 40.00, 1200.00);

-- =====================================================================
-- S6 cancelled appointment (patient 1006)
-- Appointment with status Cancelled. No coverage row, no check,
-- no encounter, no charges.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2006, 1006, 'Dr. Sample Lee', 'New patient', 'Cancelled', 'Ortho Clinic, Room 2', '2026-09-24 15:30', 'Left knee pain', '2026-09-15 13:10');

-- =====================================================================
-- S7 preliminary, then final (patient 1007)
-- One X-ray order with two results: Preliminary, then Final.
-- Two charges on one Paid claim. No prescription.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2007, 1007, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 3', '2026-09-25 09:00', 'Right knee pain', '2026-09-16 09:15');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3007, 1007, 'MEM-778800', 'Sample HMO Silver', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4007, 3007, 2007, '2026-09-24 08:00', 1, 30.00, 2000.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5007, 1007, 2007, 'Finished', 'Dr. Sample Lee', '2026-09-25 08:55', 'Right knee pain');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6007, 5007, 'Completed', 'Dr. Sample Lee', '73560', 'M25.561', '2026-09-25 09:25', 'Right', 'Routine');

INSERT INTO result (result_id, order_id, status, result_text, issued_at, exam_datetime, reader, image_reference) VALUES
(7007, 6007, 'Preliminary', 'Preliminary read. No obvious fracture.', '2026-09-25 10:10', '2026-09-25 09:40', 'Dr. Sample Chen', 'IMG-STUDY-0007'),
(7008, 6007, 'Final', 'No fracture. Mild joint space narrowing.', '2026-09-25 14:30', '2026-09-25 09:40', 'Dr. Sample Chen', 'IMG-STUDY-0007');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10007, 5007, 3007, 'Paid', 400.00, '2026-09-26 16:00', 320.00, 80.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9009, 5007, 10007, 'Dr. Sample Lee', '2026-09-25', '99204', 'M25.561', 1, 250.00),
(9010, 5007, 10007, 'Dr. Sample Lee', '2026-09-25', '73560', 'M25.561', 1, 150.00);

-- =====================================================================
-- S8 rejected claim (patient 1008)
-- Visit only. The claim is Rejected. paid_amount and patient_owes are
-- empty. The reason for the rejection is not modeled.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2008, 1008, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 2', '2026-09-28 13:00', 'Left knee pain', '2026-09-18 15:45');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3008, 1008, 'MEM-889900', 'Sample PPO Basic', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4008, 3008, 2008, '2026-09-27 08:20', 1, 50.00, 3000.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5008, 1008, 2008, 'Finished', 'Dr. Sample Lee', '2026-09-28 12:55', 'Left knee pain');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10008, 5008, 3008, 'Rejected', 250.00, '2026-09-29 16:00', NULL, NULL);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9011, 5008, 10008, 'Dr. Sample Lee', '2026-09-28', '99204', 'M25.562', 1, 250.00);

-- =====================================================================
-- S9 claim in progress (patient 1009)
-- Visit only. The claim is Submitted. paid_amount and patient_owes are
-- empty because the payer has not replied.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2009, 1009, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 3', '2026-10-02 10:30', 'Chronic right knee pain', '2026-09-22 11:00');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3009, 1009, 'MEM-990011', 'Sample PPO Gold', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4009, 3009, 2009, '2026-10-01 08:10', 1, 40.00, 1500.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5009, 1009, 2009, 'Finished', 'Dr. Sample Lee', '2026-10-02 10:25', 'Chronic right knee pain');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10009, 5009, 3009, 'Submitted', 250.00, '2026-10-03 16:00', NULL, NULL);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9012, 5009, 10009, 'Dr. Sample Lee', '2026-10-02', '99204', 'M25.561', 1, 250.00);

-- =====================================================================
-- S10 consult only (patient 1010)
-- Visit only. No X-ray and no prescription. The claim is Paid.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2010, 1010, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 2', '2026-10-05 14:00', 'Left knee pain', '2026-09-25 09:30');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3010, 1010, 'MEM-001122', 'Sample HMO Silver', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4010, 3010, 2010, '2026-10-04 08:00', 1, 30.00, 2000.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5010, 1010, 2010, 'Finished', 'Dr. Sample Lee', '2026-10-05 13:55', 'Left knee pain');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10010, 5010, 3010, 'Paid', 250.00, '2026-10-06 16:00', 200.00, 50.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9013, 5010, 10010, 'Dr. Sample Lee', '2026-10-05', '99204', 'M25.562', 1, 250.00);

-- =====================================================================
-- S11 order not completed (patient 1011)
-- The surgeon orders an X-ray. The patient leaves without the scan.
-- The order stays Ordered, so there is no result. This is normal.
-- Only the visit is billed. There is no X-ray charge.
-- (Planted error E9 is the opposite: status Completed but no result.)
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2011, 1011, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 3', '2026-10-07 09:00', 'Chronic right knee pain', '2026-09-28 14:20');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3011, 1011, 'MEM-223344', 'Sample PPO Gold', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4011, 3011, 2011, '2026-10-06 08:00', 1, 40.00, 1500.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5011, 1011, 2011, 'Finished', 'Dr. Sample Lee', '2026-10-07 08:55', 'Chronic right knee pain');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6011, 5011, 'Ordered', 'Dr. Sample Lee', '73560', 'M25.561', '2026-10-07 09:30', 'Right', 'Routine');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10011, 5011, 3011, 'Paid', 250.00, '2026-10-08 16:00', 210.00, 40.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9014, 5011, 10011, 'Dr. Sample Lee', '2026-10-07', '99204', 'M25.561', 1, 250.00);

-- =====================================================================
-- S12 prescription only (patient 1012)
-- No X-ray order. One prescription with status Sent.
-- The visit charge goes on a Paid claim.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2012, 1012, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 2', '2026-10-09 11:30', 'Left knee pain', '2026-09-30 10:10');

INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3012, 1012, 'MEM-334455', 'Sample HMO Silver', 'Sample Health Insurance');

INSERT INTO eligibility_check (check_id, coverage_id, appointment_id, checked_at, is_active, copay, deductible) VALUES
(4012, 3012, 2012, '2026-10-08 08:00', 1, 30.00, 2000.00);

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5012, 1012, 2012, 'Finished', 'Dr. Sample Lee', '2026-10-09 11:25', 'Left knee pain');

INSERT INTO prescription (prescription_id, encounter_id, prescriber, prescribed_at, medication_code, medication_dose, directions, status, pharmacy_id) VALUES
(8012, 5012, 'Dr. Sample Lee', '2026-10-09 12:00', '197807', '1 tablet', 'Take 1 tablet by mouth every 8 hours with food', 'Sent', 'PHARM-0002');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10012, 5012, 3012, 'Paid', 250.00, '2026-10-10 16:00', 220.00, 30.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9015, 5012, 10012, 'Dr. Sample Lee', '2026-10-09', '99204', 'M25.562', 1, 250.00);


-- Coverage for the error patient. Used by the claims in E2, E4, and E8.
INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3013, 1013, 'MEM-131313', 'Sample PPO Gold', 'Sample Health Insurance');

-- =====================================================================
-- E1: a charge points to a claim that does not exist
-- Charge 9101 has claim_id 10999. There is no claim 10999.
-- =====================================================================
INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5101, 1013, NULL, 'Finished', 'Dr. Sample Lee', '2026-10-14 09:00', 'Right knee pain, walk-in');

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9101, 5101, 10999, 'Dr. Sample Lee', '2026-10-14', '99204', 'M25.561', 1, 250.00);

-- =====================================================================
-- E2: claim total does not equal the sum of its charges
-- Claim 10102 says 300.00. Its one charge (9102) is 250.00.
-- =====================================================================
INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5102, 1013, NULL, 'Finished', 'Dr. Sample Lee', '2026-10-15 09:00', 'Right knee pain, walk-in');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10102, 5102, 3013, 'Paid', 300.00, '2026-10-16 16:00', 240.00, 60.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9102, 5102, 10102, 'Dr. Sample Lee', '2026-10-15', '99204', 'M25.561', 1, 250.00);

-- =====================================================================
-- E3: a result points to an order that does not exist
-- Result 7103 has order_id 6999. There is no order 6999.
-- =====================================================================
INSERT INTO result (result_id, order_id, status, result_text, issued_at, exam_datetime, reader, image_reference) VALUES
(7103, 6999, 'Final', 'No fracture seen.', '2026-10-15 11:00', '2026-10-15 10:20', 'Dr. Sample Chen', 'IMG-STUDY-0103');

-- =====================================================================
-- E4: paid_amount is bigger than total_amount
-- Claim 10104 total is 250.00. paid_amount is 300.00.
-- The charge (9104) matches the total, so only this rule breaks.
-- =====================================================================
INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5104, 1013, NULL, 'Finished', 'Dr. Sample Lee', '2026-10-16 09:00', 'Right knee pain, walk-in');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10104, 5104, 3013, 'Paid', 250.00, '2026-10-17 16:00', 300.00, 0.00);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9104, 5104, 10104, 'Dr. Sample Lee', '2026-10-16', '99204', 'M25.561', 1, 250.00);

-- =====================================================================
-- E6: appointment was created after the appointment date
-- Appointment 2106 is for 2026-10-12 but was created on 2026-10-13.
-- It has a matching encounter so no other rule breaks.
-- =====================================================================
INSERT INTO appointment (appointment_id, patient_id, provider, visit_type, status, location, appointment_datetime, appointment_reason, create_datetime) VALUES
(2106, 1013, 'Dr. Sample Lee', 'New patient', 'Arrived', 'Ortho Clinic, Room 3', '2026-10-12 09:00', 'Right knee pain', '2026-10-13 10:00');

INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5106, 1013, 2106, 'Finished', 'Dr. Sample Lee', '2026-10-12 08:55', 'Right knee pain');

-- =====================================================================
-- E7: member_id is an empty string, not a real ID
-- Coverage 3107 has member_id ''. It is not NULL, so NOT NULL does not block it.
-- No claim uses this coverage.
-- =====================================================================
INSERT INTO coverage (coverage_id, patient_id, member_id, plan, payer_name) VALUES
(3107, 1013, '', 'Sample PPO Basic', 'Sample Health Insurance');

-- =====================================================================
-- E8: claim status is not in the allowed list
-- Claim 10108 has status Pending. The allowed values are Ready, Submitted,
-- Accepted, Rejected, and Paid.
-- =====================================================================
INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5108, 1013, NULL, 'Finished', 'Dr. Sample Lee', '2026-10-19 09:00', 'Right knee pain, walk-in');

INSERT INTO claim (claim_id, encounter_id, coverage_id, status, total_amount, submitted_at, paid_amount, patient_owes) VALUES
(10108, 5108, 3013, 'Pending', 250.00, '2026-10-20 16:00', NULL, NULL);

INSERT INTO charge (charge_id, encounter_id, claim_id, provider, service_date, cpt_code, diagnosis_code, units, amount) VALUES
(9108, 5108, 10108, 'Dr. Sample Lee', '2026-10-19', '99204', 'M25.561', 1, 250.00);

-- =====================================================================
-- E9: order is Completed but has no result
-- Order 6109 has status Completed. No result points to it.
-- (S11 order 6011 has status Ordered and no result. That one is normal.)
-- =====================================================================
INSERT INTO encounter (encounter_id, patient_id, appointment_id, status, provider, arrival_datetime, reason) VALUES
(5109, 1013, NULL, 'Finished', 'Dr. Sample Lee', '2026-10-20 09:00', 'Right knee pain, walk-in');

INSERT INTO imaging_order (order_id, encounter_id, status, ordering_provider, exam_code, diagnosis_code, ordered_datetime, laterality, priority) VALUES
(6109, 5109, 'Completed', 'Dr. Sample Lee', '73560', 'M25.561', '2026-10-20 09:30', 'Right', 'Routine');
