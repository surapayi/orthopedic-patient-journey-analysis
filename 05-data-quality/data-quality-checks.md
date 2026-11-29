# Data Quality Checks

Project: Outpatient Orthopedic Consult for Knee Pain

## Purpose

This page documents the SQL checks I wrote to find the 9 planted errors (E1 to E9) in my sample data.

The full SQL is in `05-data-quality/sql/03-dq-checks.sql`.

## Honest scope

- The data is synthetic. I made it myself. It is built from public sources and my own assumptions.
- I have not worked in a clinic. These checks test the rules I wrote in `sample-data-plan.md`. They are not checks from a real hospital system.
- The errors were planted on purpose. Each check was built to find one known error.
- Checks find problems. They do not fix data.

## Setup

- Database: SQLite, opened in DB Browser for SQLite.
- Foreign keys must be OFF so the planted errors can load. `PRAGMA foreign_keys;` should return 0.

## Results summary

I ran each check on its own and wrote down what I saw.

| Check | Rule (short) | Dimension | Expected rows | Rows returned | Which row | Match? |
|---|---|---|---|---|---|---|
| E1 | Charge with a claim_id must point to an existing claim | Consistency | 1 | | | |
| E2 | Claim total equals the sum of its charges | Consistency | 1 | | | |
| E3 | Result must point to an existing imaging order | Consistency | 1 | | | |
| E4 | Paid amount is not more than total amount | Consistency | 1 | | | |
| E5 | MRN must be unique | Uniqueness | 1 | | | |
| E6 | Created time is before appointment time | Consistency | 1 | | | |
| E7 | member_id must not be NULL or empty | Completeness | 1 | | | |
| E8 | Claim status must be an allowed value | Validity | 1 | | | |
| E9 | Completed order has at least one result | Consistency | 1 | | | |

## The four quality dimensions

- **Completeness: Required field must not be NULL. For example, member ID must exist in the coverage table.
- **Uniqueness: Primary key must be unique and must not share with other records. For example, each patient has one MRN and no two patients share it.
- **Validity: All values must align with allowed list of values or defined data type. For example, claim's status must not be something outside from pre-defined status list.
- **Consistency: Two columns in the same row disagree. For example, paid amount from payer must be less than or equal the total claim amount.

---

## E1. Charge points to a claim that does not exist

**Rule:** Every charge that has a claim_id must point to an existing claim.

**Dimension:** Consistency

**Expected result:** 1 row. Charge 9101 points to claim 10999, which does not exist.

**Must not flag:** Charges 9005 to 9008. They have an empty claim_id on purpose.

```sql
SELECT c.claim_id, c.charge_id AS charge_id, cl.claim_id AS matched_claim_id
FROM charge c
LEFT JOIN claim cl
ON c.claim_id = cl.claim_id
WHERE cl.claim_id IS NULL AND
      c.claim_id IS NOT NULL;
```

**Result:**

**What I learned:**

---

## E2. Claim total does not match its charges

**Rule:** Claim total equals the sum of its charge amounts.

**Dimension:** Consistency

**Expected result:** 1 row. Claim 10102, charge sum 250.00, total_amount 300.00.

**Must not flag:** Claims where the charges add up to the total. Charges with an empty claim_id.

```sql
SELECT c.claim_id, ROUND(SUM(c.amount),2) AS total_charge, cl.total_amount
FROM charge c
JOIN claim cl
ON c.claim_id = cl.claim_id
GROUP BY c.claim_id, cl.total_amount
HAVING ROUND(SUM(c.amount),2) != cl.total_amount;
```

**Result:**

**What I learned:**

---

## E3. Result points to an order that does not exist

**Rule:** Every result must point to an existing imaging order.

**Dimension:** Consistency

**Expected result:** 1 row. Result 7103 points to order 6999, which does not exist.

**Must not flag:** Results whose order_id exists. Order 6011 has no result on purpose. This check does not look in that direction.

```sql
SELECT r.result_id, r.order_id, i.order_id AS match_order_id
FROM result r
LEFT JOIN imaging_order i
ON r.order_id = i.order_id
WHERE i.order_id IS NULL;
```

**Result:**

**What I learned:**

---

## E4. Paid amount is more than total amount

**Rule:** Paid amount should not be more than total amount.

**Dimension:** Consistency

**Expected result:** 1 row. Claim 10104 (paid 300.00, total 250.00).

**Must not flag:** Claims with a blank paid_amount (S8, S9). Claims where paid equals total.

```sql
SELECT *
FROM claim
WHERE paid_amount > total_amount;
```

**Result:**

**What I learned:**

---

## E5. Duplicate MRN

**Rule:** MRN must be unique.

**Dimension:** Uniqueness

**Expected result:** 1 row. MRN-000123 is shared by patients 1001 and 1013, count 2.

**Must not flag:** MRNs that belong to only one patient. I checked: no patient has a NULL or empty MRN.

```sql
SELECT mrn, COUNT(*) AS mrn_count
FROM patient
GROUP BY mrn
HAVING COUNT(*) > 1;
```

**Result:**

**What I learned:**

---

## E6. Appointment created after the appointment date

**Rule:** Created time must be before appointment time.

**Dimension:** Consistency

**Expected result:** 1 row. Appointment 2106.

**Must not flag:** Appointments created before the appointment time. I checked: all dates use the same format.

```sql
SELECT *
FROM appointment
WHERE appointment_datetime <= create_datetime;
```

**Result:**

**What I learned:**

---

## E7. Empty member_id

**Rule:** member_id is required. It must not be NULL or an empty string.

**Dimension:** Completeness

**Expected result:** 1 row. Coverage 3107 (empty string).

**Must not flag:** Coverage rows that have a real member_id.

```sql
SELECT coverage_id, member_id
FROM coverage
WHERE member_id IS NULL OR
      member_id = '';
```

**Result:**

**What I learned:**

---

## E8. Claim status not allowed

**Rule:** Status can only be Ready, Submitted, Accepted, Rejected or Paid.

**Dimension:** Validity

**Expected result:** 1 row. Claim 10108 (status Pending).

**Must not flag:** Claims with an allowed status.

```sql
SELECT claim_id, status
FROM claim
WHERE status NOT IN ('Ready', 'Submitted', 'Accepted', 'Rejected', 'Paid');
```

**Result:**

**What I learned:**

---

## E9. Completed order with no result

**Rule:** A completed order should have at least one result.

**Dimension:** Consistency

**Expected result:** 1 row. Imaging order 6109.

**Must not flag:** Completed orders that have a result. Order 6011 has status Ordered with no result on purpose.

```sql
SELECT o.order_id AS order_id, o.status, r.order_id AS matched_result_order_id
FROM imaging_order o
LEFT JOIN result r
ON o.order_id = r.order_id
WHERE o.status = 'Completed' AND r.order_id IS NULL;
```

**Result:**

**What I learned:**

---

## What these checks do not cover

Add your own notes here. Some ideas from my work on the checks:

-
-
-

## What I learned overall

Write in your own words. Keep it short and honest.

-
-
-
