# 🏥 Hospital Care Analytics (MySQL)

A MySQL project that models the day-to-day work of a hospital (appointments, admissions, prescriptions, billing and payments) and answers business questions with SQL.

> All data in this project is sample data created for learning purposes.

## 📌 Project Highlights

- Relational database with **10 tables**, using primary keys, foreign keys and `CHECK` constraints
- **18 analytics queries**, from basic aggregation to CTEs and window functions
- **2 views** for doctor performance and bill payment status
- **1 stored procedure** for a patient's medical history
- **1 trigger** for automatic pharmacy stock control
- DML practice: payments, discharge, fee revision and referential integrity

## 🛠️ Tech Stack

- MySQL 8.0.16 or later (needed for enforced `CHECK` constraints)
- MySQL Workbench

## 🗂️ Database Schema

| Table | Description | Sample rows |
|---|---|---|
| `departments` | Hospital departments and their location | 5 |
| `doctors` | Doctor details, fees and experience | 7 |
| `patients` | Patient demographics | 8 |
| `rooms` | Room type, daily charge and availability | 5 |
| `medicines` | Price, stock and expiry date | 8 |
| `appointments` | OPD appointments and their status | 12 |
| `admissions` | IPD admissions and discharges | 4 |
| `prescriptions` | Medicines prescribed per appointment | 15 |
| `bills` | OPD and IPD bills | 12 |
| `payments` | Payments made against bills | 12 |

### Relationships

```mermaid
erDiagram
    departments ||--o{ doctors : has
    patients ||--o{ appointments : books
    doctors ||--o{ appointments : attends
    patients ||--o{ admissions : has
    doctors ||--o{ admissions : supervises
    rooms ||--o{ admissions : allotted
    appointments ||--o{ prescriptions : includes
    medicines ||--o{ prescriptions : used_in
    patients ||--o{ bills : receives
    appointments ||--o| bills : billed_as
    admissions ||--o| bills : billed_as
    bills ||--o{ payments : paid_by
```

## 📊 Business Questions Answered

**Core Analytics**
- Total billed, collected and outstanding amount
- Appointments by status
- Department-wise visits and consultation revenue
- Doctor workload and missed appointments
- Top medicines by revenue
- Average bill value: OPD vs IPD
- Repeat patients
- Unpaid and partially paid bills
- Collection by payment mode with share %

**Date and Time Analytics**
- Length of stay and room charges
- Currently admitted patients
- Patient age-group distribution
- OPD bills above the OPD average
- Daily appointment trend

**Advanced Analytics**
- Doctor ranking within each department (`RANK`)
- Patient lifetime value (CTE and `DENSE_RANK`)
- Daily collection with running total
- Medicine stock alert

## 💡 Sample Result

Financial summary on the initial sample data:

| Total Billed | Total Collected | Outstanding |
|---|---|---|
| ₹2,04,668.50 | ₹1,78,268.50 | ₹26,400.00 |

## ⚙️ Database Objects

| Type | Name | Purpose |
|---|---|---|
| View | `doctor_performance_summary` | Visits, revenue and admissions per doctor |
| View | `bill_payment_status` | Amount paid and balance due per bill |
| Procedure | `GetPatientMedicalHistory(patient_id)` | Visits, medicines and bills of a patient |
| Trigger | `trg_prescription_stock` | Reduces stock and blocks a prescription if stock is insufficient |

```sql
CALL GetPatientMedicalHistory(1);
```

## 🚀 How to Run

1. Clone the repository
   ```bash
   git clone https://github.com/<your-username>/<your-repo-name>.git
   ```
2. Open `hospital_care_analytics.sql` in MySQL Workbench.
3. Run the script section by section, in order (Step 1 to Step 8).

### ⚠️ Expected Errors

Some statements fail **on purpose** or because they repeat an earlier step. MySQL Workbench stops at the first error by default, so run the statements after it separately.

| Statement | Why it fails |
|---|---|
| Prescription of 5000 units (Step 7, Test 2) | The trigger blocks it due to insufficient stock |
| `DELETE FROM patients WHERE patient_id = 1` (Step 8.5) | Foreign keys protect related records |
| Repeated payment insert near the end of the script | `transaction_ref` must be unique |

## 👩‍💻 Author

**Uzma**
