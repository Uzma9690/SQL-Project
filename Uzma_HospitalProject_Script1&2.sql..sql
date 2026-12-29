-- Step:1 CREATE THE DATABASE

CREATE DATABASE hospital_care_analytics;
USE hospital_care_analytics;
show tables;


-- STEP:2 CREATE TABLE (DDL)

-- 2.1- Create Department Table

CREATE TABLE departments (
  department_id INT PRIMARY KEY AUTO_INCREMENT,
  department_name VARCHAR(80) NOT NULL UNIQUE,
  block_name VARCHAR(20) NOT NULL,
  floor_no TINYINT NOT NULL,
  CONSTRAINT chk_floor_no CHECK (floor_no BETWEEN 0 AND 10)
);

-- 2.2- Doctoers

CREATE TABLE doctors (
  doctor_id INT PRIMARY KEY AUTO_INCREMENT,
  doctor_name VARCHAR(100) NOT NULL,
  department_id INT NOT NULL,
  designation VARCHAR(40) NOT NULL,
  phone VARCHAR(15) NOT NULL UNIQUE,
  email VARCHAR(120) UNIQUE,
  consultation_fee DECIMAL(10,2) NOT NULL,
  experience_years TINYINT NOT NULL,
  joining_date DATE NOT NULL,
  CONSTRAINT fk_doctor_department
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
  CONSTRAINT chk_doctor_fee CHECK (consultation_fee >= 0),
  CONSTRAINT chk_experience CHECK (experience_years >= 0)
);


-- 2.3- Patient 

CREATE TABLE patients (
  patient_id INT PRIMARY KEY AUTO_INCREMENT,
  patient_name VARCHAR(100) NOT NULL,
  gender CHAR(1) NOT NULL,
  date_of_birth DATE NOT NULL,
  phone VARCHAR(15) NOT NULL UNIQUE,
  city VARCHAR(50) NOT NULL,
  blood_group VARCHAR(3),
  registration_date DATE NOT NULL,
  CONSTRAINT chk_gender CHECK (gender IN ('M','F','O')),
  CONSTRAINT chk_blood_group CHECK
    (blood_group IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);


-- 2.4- Rooms

CREATE TABLE rooms (
  room_id INT PRIMARY KEY AUTO_INCREMENT,
  room_number VARCHAR(10) NOT NULL UNIQUE,
  room_type VARCHAR(30) NOT NULL,
  daily_charge DECIMAL(10,2) NOT NULL,
  is_available TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT chk_room_type CHECK
    (room_type IN ('General Ward','Semi-Private','Private','ICU')),
  CONSTRAINT chk_daily_charge CHECK (daily_charge > 0)
);

-- 2.5- Medicince

CREATE TABLE medicines (
  medicine_id INT PRIMARY KEY AUTO_INCREMENT,
  medicine_name VARCHAR(100) NOT NULL UNIQUE,
  category VARCHAR(40) NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  stock_quantity INT NOT NULL DEFAULT 0,
  expiry_date DATE NOT NULL,
  CONSTRAINT chk_medicine_price CHECK (unit_price >= 0),
  CONSTRAINT chk_stock CHECK (stock_quantity >= 0)
);

-- 2.6- Appointments

CREATE TABLE appointments (
  appointment_id INT PRIMARY KEY AUTO_INCREMENT,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  appointment_datetime DATETIME NOT NULL,
  visit_reason VARCHAR(150),
  appointment_status VARCHAR(20) NOT NULL,
  consultation_fee DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_appt_patient
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  CONSTRAINT fk_appt_doctor
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
  CONSTRAINT chk_appt_status CHECK
    (appointment_status IN ('Scheduled','Completed','Cancelled','No-Show')),
  CONSTRAINT chk_appt_fee CHECK (consultation_fee >= 0)
);

-- 2.7- Admissions

CREATE TABLE admissions (
  admission_id INT PRIMARY KEY AUTO_INCREMENT,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  room_id INT NOT NULL,
  admission_date DATE NOT NULL,
  discharge_date DATE,
  admission_reason VARCHAR(150) NOT NULL,
  admission_status VARCHAR(20) NOT NULL,
  CONSTRAINT fk_adm_patient
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  CONSTRAINT fk_adm_doctor
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
  CONSTRAINT fk_adm_room
    FOREIGN KEY (room_id) REFERENCES rooms(room_id),
  CONSTRAINT chk_adm_status CHECK
    (admission_status IN ('Admitted','Discharged')),
  CONSTRAINT chk_discharge_date CHECK
    (discharge_date IS NULL OR discharge_date >= admission_date)
);

-- 2.8- Precriptions

CREATE TABLE prescriptions (
  prescription_id INT PRIMARY KEY AUTO_INCREMENT,
  appointment_id INT NOT NULL,
  medicine_id INT NOT NULL,
  quantity INT NOT NULL,
  dosage VARCHAR(20) NOT NULL,
  duration_days INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_presc_appt
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
  CONSTRAINT fk_presc_medicine
    FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id),
  CONSTRAINT chk_presc_qty CHECK (quantity > 0),
  CONSTRAINT chk_presc_days CHECK (duration_days > 0),
  CONSTRAINT chk_presc_price CHECK (unit_price >= 0)
);


-- 2.9- Bills

CREATE TABLE bills (
  bill_id INT PRIMARY KEY AUTO_INCREMENT,
  patient_id INT NOT NULL,
  bill_type VARCHAR(3) NOT NULL,
  appointment_id INT UNIQUE,
  admission_id INT UNIQUE,
  bill_date DATE NOT NULL,
  consultation_charge DECIMAL(10,2) NOT NULL DEFAULT 0,
  medicine_charge DECIMAL(10,2) NOT NULL DEFAULT 0,
  room_charge DECIMAL(10,2) NOT NULL DEFAULT 0,
  procedure_charge DECIMAL(10,2) NOT NULL DEFAULT 0,
  total_amount DECIMAL(12,2) NOT NULL,
  bill_status VARCHAR(20) NOT NULL,
  CONSTRAINT fk_bill_patient
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  CONSTRAINT fk_bill_appt
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
  CONSTRAINT fk_bill_admission
    FOREIGN KEY (admission_id) REFERENCES admissions(admission_id),
  CONSTRAINT chk_bill_type CHECK (bill_type IN ('OPD','IPD')),
  CONSTRAINT chk_bill_total CHECK (total_amount >= 0),
  CONSTRAINT chk_bill_status CHECK
    (bill_status IN ('Unpaid','Partially Paid','Paid'))
);

-- 2.10- Payments

CREATE TABLE payments (
  payment_id INT PRIMARY KEY AUTO_INCREMENT,
  bill_id INT NOT NULL,
  payment_date DATETIME NOT NULL,
  payment_mode VARCHAR(20) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  transaction_ref VARCHAR(40) UNIQUE,
  CONSTRAINT fk_payment_bill
    FOREIGN KEY (bill_id) REFERENCES bills(bill_id),
  CONSTRAINT chk_payment_mode CHECK
    (payment_mode IN ('Cash','Card','UPI','Insurance','Net Banking')),
  CONSTRAINT chk_payment_amount CHECK (amount > 0)
);

-- STEP:3 INSERT SAMPLE DATA (DML)

-- 3.1- insert Departments

INSERT INTO departments (department_name, block_name, floor_no) VALUES
('Cardiology','A Block',2),
('Orthopaedics','B Block',1),
('Paediatrics','A Block',1),
('General Medicine','C Block',0),
('Dermatology','C Block',1);

-- 3.2- INSERT DOCTORS

INSERT INTO doctors
(doctor_name, department_id, designation, phone, email, consultation_fee, experience_years, joining_date) VALUES
('Dr. Rakesh Mehta',1,'Senior Consultant','9910000001','rakesh.mehta@citycare.example',800.00,18,'2015-06-01'),
('Dr. Priya Nair',1,'Consultant','9910000002','priya.nair@citycare.example',600.00,9,'2019-03-15'),
('Dr. Sameer Joshi',2,'Senior Consultant','9910000003','sameer.joshi@citycare.example',700.00,15,'2016-08-10'),
('Dr. Kavita Bisht',3,'Consultant','9910000004','kavita.bisht@citycare.example',500.00,11,'2018-01-20'),
('Dr. Anil Kapoor',4,'Consultant','9910000005','anil.kapoor@citycare.example',400.00,12,'2017-11-05'),
('Dr. Sneha Arora',4,'Resident','9910000006','sneha.arora@citycare.example',300.00,4,'2023-07-01'),
('Dr. Farhan Ali',5,'Consultant','9910000007','farhan.ali@citycare.example',550.00,8,'2020-02-12');

-- 3.3-  Insert Patients

INSERT INTO patients
(patient_name, gender, date_of_birth, phone, city, blood_group, registration_date) VALUES
('Rahul Negi','M','1968-03-14','9897000001','Dehradun','B+','2026-09-28'),
('Aditi Sharma','F','2019-07-22','9897000002','Dehradun','O+','2026-09-30'),
('Mohit Chauhan','M','1975-11-05','9897000003','Rishikesh','A+','2026-10-01'),
('Sunita Rawat','F','1962-01-30','9897000004','Haridwar','AB+','2026-10-02'),
('Imran Qureshi','M','1990-05-18','9897000005','Dehradun','O-','2026-10-02'),
('Pooja Thapa','F','1983-09-09','9897000006','Mussoorie','B-','2026-10-03'),
('Karan Malhotra','M','1998-12-25','9897000007','Dehradun','A-','2026-10-05'),
('Neelam Joshi','F','1971-04-12','9897000008','Rishikesh','B+','2026-10-06');

-- 3.4- INSERT ROOMS

INSERT INTO rooms (room_number, room_type, daily_charge, is_available) VALUES
('G-101','General Ward',1500.00,0),
('G-102','General Ward',1500.00,1),
('S-201','Semi-Private',3000.00,1),
('P-301','Private',5000.00,1),
('ICU-01','ICU',9000.00,1);

-- 3.5- Insert Medicines

INSERT INTO medicines
(medicine_name, category, unit_price, stock_quantity, expiry_date) VALUES
('Atorvastatin 10mg','Cardiac',12.00,500,'2028-03-31'),
('Paracetamol 500mg','Analgesic',2.50,1000,'2027-12-31'),
('Amoxicillin 500mg','Antibiotic',8.00,600,'2027-06-30'),
('Metformin 500mg','Antidiabetic',4.00,800,'2028-01-31'),
('Diclofenac 50mg','Analgesic',3.50,700,'2027-09-30'),
('Amlodipine 5mg','Cardiac',6.00,400,'2028-05-31'),
('Cetirizine 10mg','Antihistamine',3.00,900,'2027-11-30'),
('Calcium + Vitamin D3','Supplement',7.50,300,'2027-08-31');


-- 3.6- Insert Appointments

INSERT INTO appointments
(patient_id, doctor_id, appointment_datetime, visit_reason, appointment_status, consultation_fee) VALUES
(1,1,'2026-10-01 10:00:00','Chest pain','Completed',800.00),
(2,4,'2026-10-01 11:30:00','Fever','Completed',500.00),
(3,3,'2026-10-02 09:30:00','Knee pain','Completed',700.00),
(4,5,'2026-10-03 12:00:00','Diabetes follow-up','Completed',400.00),
(5,7,'2026-10-03 16:00:00','Skin allergy','Cancelled',550.00),
(6,2,'2026-10-04 10:30:00','High blood pressure','Completed',600.00),
(1,1,'2026-10-06 10:00:00','Cardiac follow-up','Completed',800.00),
(7,6,'2026-10-07 14:00:00','Cold and cough','No-Show',300.00),
(8,3,'2026-10-08 11:00:00','Lower back pain','Completed',700.00),
(3,3,'2026-10-09 09:30:00','Post-surgery review','Completed',700.00),
(2,4,'2026-10-10 12:30:00','Vaccination','Scheduled',500.00),
(5,5,'2026-10-10 15:00:00','Viral fever','Completed',400.00);


-- 3.7- Insert Admissions

INSERT INTO admissions
(patient_id, doctor_id, room_id, admission_date, discharge_date, admission_reason, admission_status) VALUES
(1,1,5,'2026-10-01','2026-10-04','Cardiac observation','Discharged'),
(3,3,4,'2026-10-02','2026-10-07','Knee replacement surgery','Discharged'),
(6,2,3,'2026-10-04','2026-10-06','Blood pressure monitoring','Discharged'),
(8,3,1,'2026-10-08',NULL,'Spinal disc treatment','Admitted');

-- 3.8- Insert Prescriptions

INSERT INTO prescriptions
(appointment_id, medicine_id, quantity, dosage, duration_days, unit_price) VALUES
(1,1,30,'1-0-0',30,12.00),(1,6,30,'0-0-1',30,6.00),
(2,2,10,'1-1-1',3,2.50),(2,3,15,'1-1-1',5,8.00),
(3,5,10,'1-0-1',5,3.50),(3,8,30,'1-0-0',30,7.50),
(4,4,60,'1-0-1',30,4.00),
(6,6,30,'1-0-0',30,6.00),
(7,1,30,'1-0-0',30,12.00),
(9,5,10,'1-0-1',5,3.50),(9,2,10,'1-0-1',5,2.50),
(10,8,30,'1-0-0',30,7.50),(10,5,6,'1-0-1',3,3.50),
(12,2,9,'1-1-1',3,2.50),(12,7,5,'0-0-1',5,3.00);

-- 3.9- INSERT BILLS

INSERT INTO bills
(patient_id, bill_type, appointment_id, admission_id, bill_date, consultation_charge,
 medicine_charge, room_charge, procedure_charge, total_amount, bill_status) VALUES
(1,'OPD',1,NULL,'2026-10-01',800.00,540.00,0,0,1340.00,'Paid'),
(2,'OPD',2,NULL,'2026-10-01',500.00,145.00,0,0,645.00,'Paid'),
(3,'OPD',3,NULL,'2026-10-02',700.00,260.00,0,0,960.00,'Paid'),
(4,'OPD',4,NULL,'2026-10-03',400.00,240.00,0,0,640.00,'Unpaid'),
(6,'OPD',6,NULL,'2026-10-04',600.00,180.00,0,0,780.00,'Paid'),
(1,'OPD',7,NULL,'2026-10-06',800.00,360.00,0,0,1160.00,'Paid'),
(8,'OPD',9,NULL,'2026-10-08',700.00,60.00,0,0,760.00,'Unpaid'),
(3,'OPD',10,NULL,'2026-10-09',700.00,246.00,0,0,946.00,'Paid'),
(5,'OPD',12,NULL,'2026-10-10',400.00,37.50,0,0,437.50,'Paid'),
(1,'IPD',NULL,1,'2026-10-04',0,0,27000.00,15000.00,42000.00,'Paid'),
(3,'IPD',NULL,2,'2026-10-07',0,0,25000.00,120000.00,145000.00,'Partially Paid'),
(6,'IPD',NULL,3,'2026-10-06',0,0,6000.00,4000.00,10000.00,'Paid');

-- 3.10- INSERT PAYMENTS

INSERT INTO payments
(bill_id, payment_date, payment_mode, amount, transaction_ref) VALUES
(1,'2026-10-01 10:40:00','UPI',1340.00,'UPI-26100101'),
(2,'2026-10-01 12:05:00','Cash',645.00,NULL),
(3,'2026-10-02 10:15:00','Card',960.00,'CRD-26100201'),
(5,'2026-10-04 11:10:00','UPI',780.00,'UPI-26100401'),
(10,'2026-10-04 17:30:00','Insurance',35000.00,'INS-26100401'),
(10,'2026-10-04 17:45:00','Card',7000.00,'CRD-26100402'),
(6,'2026-10-06 10:35:00','Cash',1160.00,NULL),
(12,'2026-10-06 16:20:00','Card',10000.00,'CRD-26100601'),
(11,'2026-10-07 18:00:00','Insurance',100000.00,'INS-26100701'),
(11,'2026-10-07 18:20:00','UPI',20000.00,'UPI-26100701'),
(8,'2026-10-09 10:10:00','UPI',946.00,'UPI-26100901'),
(9,'2026-10-10 15:40:00','Cash',437.50,NULL);

-- 3.11- VARIFY INSERTED RECORDS

SELECT COUNT(*) AS total_patients FROM patients;
SELECT COUNT(*) AS total_appointments FROM appointments;
SELECT COUNT(*) AS total_bills FROM bills;
SELECT * FROM bills ORDER BY bill_id;

SHOW databases;
SHOW TABLES;

-- STEP:4 Business Analytics Queries

-- PART-A CORE ANALYTICS
-- 4.1- Total Billed, Collected and Outstanding

SELECT
  (SELECT SUM(total_amount) FROM bills) AS total_billed,
  (SELECT SUM(amount) FROM payments) AS total_collected,
  (SELECT SUM(total_amount) FROM bills)
    - (SELECT SUM(amount) FROM payments) AS outstanding_amount;
    
-- 4.2- Appointments by Status

SELECT appointment_status, COUNT(*) AS total_appointments
FROM appointments
GROUP BY appointment_status
ORDER BY total_appointments DESC;

-- 4.3- Department-wise Visits and Consultation Revenue

SELECT dp.department_name,
       COUNT(a.appointment_id) AS completed_visits,
       COALESCE(SUM(a.consultation_fee), 0) AS consultation_revenue
FROM departments dp
LEFT JOIN doctors d ON dp.department_id = d.department_id
LEFT JOIN appointments a
       ON d.doctor_id = a.doctor_id
      AND a.appointment_status = 'Completed'
GROUP BY dp.department_id, dp.department_name
ORDER BY consultation_revenue DESC;

-- 4.4- Doctor Workload and Missed Appointments

SELECT d.doctor_name, d.designation,
       COUNT(a.appointment_id) AS total_appointments,
       SUM(CASE WHEN a.appointment_status = 'Completed' THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN a.appointment_status IN ('Cancelled','No-Show') THEN 1 ELSE 0 END) AS missed
FROM doctors d
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, d.doctor_name, d.designation
ORDER BY total_appointments DESC;

--  4.5- Top Medicines by Revenue

SELECT m.medicine_name, m.category,
       SUM(p.quantity) AS units_prescribed,
       SUM(p.quantity * p.unit_price) AS medicine_revenue
FROM medicines m
JOIN prescriptions p ON m.medicine_id = p.medicine_id
GROUP BY m.medicine_id, m.medicine_name, m.category
ORDER BY medicine_revenue DESC;

-- 4.6- Average Bill Value — OPD vs IPD

SELECT bill_type,
       COUNT(*) AS number_of_bills,
       ROUND(AVG(total_amount), 2) AS average_bill_value,
       MAX(total_amount) AS highest_bill
FROM bills
GROUP BY bill_type;

-- 4.7- Repeat Patients

SELECT p.patient_name, COUNT(a.appointment_id) AS visit_count
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.appointment_status = 'Completed'
GROUP BY p.patient_id, p.patient_name
HAVING COUNT(a.appointment_id) > 1
ORDER BY visit_count DESC;

-- 4.8- Unpaid and Partially Paid Bills

SELECT b.bill_id, p.patient_name, b.bill_type, b.total_amount,
       COALESCE(pay.amount_paid, 0) AS amount_paid,
       b.total_amount - COALESCE(pay.amount_paid, 0) AS balance_due,
       b.bill_status
FROM bills b
JOIN patients p ON b.patient_id = p.patient_id
LEFT JOIN (
    SELECT bill_id, SUM(amount) AS amount_paid
    FROM payments
    GROUP BY bill_id
) pay ON b.bill_id = pay.bill_id
WHERE b.bill_status <> 'Paid'
ORDER BY balance_due DESC;

-- 4.9- Collection by Payment Mode with Share %

SELECT payment_mode,
       COUNT(*) AS transactions,
       SUM(amount) AS amount_collected,
       ROUND(100 * SUM(amount) / (SELECT SUM(amount) FROM payments), 2) AS share_percent
FROM payments
GROUP BY payment_mode
ORDER BY amount_collected DESC;

-- Part B — Date and Time Analytics
-- 4.10- Length of Stay and Room Charges

SELECT ad.admission_id, p.patient_name, r.room_type,
       ad.admission_date, ad.discharge_date,
       DATEDIFF(ad.discharge_date, ad.admission_date) AS length_of_stay_days,
       DATEDIFF(ad.discharge_date, ad.admission_date) * r.daily_charge AS room_charges
FROM admissions ad
JOIN patients p ON ad.patient_id = p.patient_id
JOIN rooms r ON ad.room_id = r.room_id
WHERE ad.admission_status = 'Discharged'
ORDER BY length_of_stay_days DESC;

-- 4.11- Patients Currently Admitted

SELECT ad.admission_id, p.patient_name, r.room_number, d.doctor_name,
       ad.admission_date,
       DATEDIFF(CURDATE(), ad.admission_date) AS days_admitted_so_far
FROM admissions ad
JOIN patients p ON ad.patient_id = p.patient_id
JOIN rooms r ON ad.room_id = r.room_id
JOIN doctors d ON ad.doctor_id = d.doctor_id
WHERE ad.admission_status = 'Admitted';

-- 4.12- Patient Age-group Distribution

SELECT CASE
         WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 18 THEN 'Child (0-17)'
         WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 40 THEN 'Adult (18-39)'
         WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 60 THEN 'Middle Age (40-59)'
         ELSE 'Senior (60+)'
       END AS age_group,
       COUNT(*) AS patients
FROM patients
GROUP BY age_group
ORDER BY patients DESC;

-- 4.13- OPD Bills Above the OPD Average

SELECT bill_id, patient_id, bill_type, total_amount
FROM bills
WHERE bill_type = 'OPD'
  AND total_amount > (SELECT AVG(total_amount) FROM bills WHERE bill_type = 'OPD')
ORDER BY total_amount DESC;

-- 4.14- Daily Appointment Trend

SELECT DATE(appointment_datetime) AS visit_date,
       COUNT(*) AS appointments,
       SUM(CASE WHEN appointment_status = 'Completed' THEN 1 ELSE 0 END) AS completed
FROM appointments
GROUP BY DATE(appointment_datetime)
ORDER BY visit_date;

-- Part C — Advanced Analytics (CTE and Window Functions)

-- 4.15- Rank Doctors within Their Department

SELECT dp.department_name, d.doctor_name,
       SUM(a.consultation_fee) AS consultation_revenue,
       RANK() OVER (PARTITION BY dp.department_id
                    ORDER BY SUM(a.consultation_fee) DESC) AS rank_in_department
FROM doctors d
JOIN departments dp ON d.department_id = dp.department_id
JOIN appointments a ON d.doctor_id = a.doctor_id
WHERE a.appointment_status = 'Completed'
GROUP BY dp.department_id, dp.department_name, d.doctor_id, d.doctor_name
ORDER BY dp.department_name, rank_in_department;

-- 4.16- Patient Lifetime Value with a CTE

WITH patient_billing AS (
    SELECT patient_id, SUM(total_amount) AS total_billed
    FROM bills
    GROUP BY patient_id
),
patient_payments AS (
    SELECT b.patient_id, SUM(py.amount) AS total_paid
    FROM bills b
    JOIN payments py ON b.bill_id = py.bill_id
    GROUP BY b.patient_id
)
SELECT p.patient_name,
       pb.total_billed,
       COALESCE(pp.total_paid, 0) AS total_paid,
       pb.total_billed - COALESCE(pp.total_paid, 0) AS balance_due,
       DENSE_RANK() OVER (ORDER BY pb.total_billed DESC) AS value_rank
FROM patients p
JOIN patient_billing pb ON p.patient_id = pb.patient_id
LEFT JOIN patient_payments pp ON p.patient_id = pp.patient_id
ORDER BY value_rank;

-- 4.17- Daily Collection with Running Total

SELECT DATE(payment_date) AS collection_date,
       SUM(amount) AS daily_collection,
       SUM(SUM(amount)) OVER (ORDER BY DATE(payment_date)) AS running_total
FROM payments
GROUP BY DATE(payment_date)
ORDER BY collection_date;

-- 4.18- Medicine Stock Alert

SELECT medicine_name, category, stock_quantity, expiry_date,
       CASE WHEN stock_quantity < 500 THEN 'Reorder Now' ELSE 'Sufficient' END AS stock_alert
FROM medicines
ORDER BY stock_quantity;

-- Step 5 
-- 5.1- Create Views
DROP VIEW IF EXISTS doctor_performance_summary;

CREATE VIEW doctor_performance_summary AS
SELECT
  d.doctor_id,
  d.doctor_name,
  dp.department_name,
  COALESCE(ap.completed_visits, 0) AS completed_visits,
  COALESCE(ap.consultation_revenue, 0) AS consultation_revenue,
  COALESCE(ad.total_admissions, 0) AS total_admissions
FROM doctors d
JOIN departments dp ON d.department_id = dp.department_id
LEFT JOIN (
    SELECT doctor_id,
           COUNT(*) AS completed_visits,
           SUM(consultation_fee) AS consultation_revenue
    FROM appointments
    WHERE appointment_status = 'Completed'
    GROUP BY doctor_id
) ap ON d.doctor_id = ap.doctor_id
LEFT JOIN (
    SELECT doctor_id, COUNT(*) AS total_admissions
    FROM admissions
    GROUP BY doctor_id
) ad ON d.doctor_id = ad.doctor_id;

-- Test the view:

SELECT * FROM doctor_performance_summary
ORDER BY consultation_revenue DESC;

-- 5.2- Bill Payment Status

DROP VIEW IF EXISTS bill_payment_status;

CREATE VIEW bill_payment_status AS
SELECT
  b.bill_id,
  b.patient_id,
  p.patient_name,
  b.bill_type,
  b.bill_date,
  b.total_amount,
  COALESCE(SUM(py.amount), 0) AS amount_paid,
  b.total_amount - COALESCE(SUM(py.amount), 0) AS balance_due
FROM bills b
JOIN patients p ON b.patient_id = p.patient_id
LEFT JOIN payments py ON b.bill_id = py.bill_id
GROUP BY b.bill_id, b.patient_id, p.patient_name,
         b.bill_type, b.bill_date, b.total_amount;
         
-- Test the view:
SELECT * FROM bill_payment_status WHERE balance_due > 0;

-- Step 6 
-- Stored Procedure (Patient Medical History)

DROP PROCEDURE IF EXISTS GetPatientMedicalHistory;

DELIMITER //
CREATE PROCEDURE GetPatientMedicalHistory(IN p_patient_id INT)
BEGIN
  -- 1. Visit history
  SELECT a.appointment_id, a.appointment_datetime, d.doctor_name,
         dp.department_name, a.visit_reason, a.appointment_status
  FROM appointments a
  JOIN doctors d ON a.doctor_id = d.doctor_id
  JOIN departments dp ON d.department_id = dp.department_id
  WHERE a.patient_id = p_patient_id
  ORDER BY a.appointment_datetime DESC;

  -- 2. Medicines prescribed
  SELECT a.appointment_id, m.medicine_name, pr.dosage,
         pr.duration_days, pr.quantity
  FROM prescriptions pr
  JOIN appointments a ON pr.appointment_id = a.appointment_id
  JOIN medicines m ON pr.medicine_id = m.medicine_id
  WHERE a.patient_id = p_patient_id
  ORDER BY a.appointment_id;

  -- 3. Bills and balances
  SELECT bill_id, bill_type, bill_date, total_amount, amount_paid, balance_due
  FROM bill_payment_status
  WHERE patient_id = p_patient_id
  ORDER BY bill_date;
END //
DELIMITER ;

-- Test the procedure with at least two patients:

CALL GetPatientMedicalHistory(1);
CALL GetPatientMedicalHistory(3);

-- Step 7 
-- Trigger (Automatic Pharmacy Stock Control)

DROP TRIGGER IF EXISTS trg_prescription_stock;

DELIMITER //
CREATE TRIGGER trg_prescription_stock
BEFORE INSERT ON prescriptions
FOR EACH ROW
BEGIN
  DECLARE v_stock INT;

  SELECT stock_quantity INTO v_stock
  FROM medicines
  WHERE medicine_id = NEW.medicine_id;

  IF v_stock < NEW.quantity THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Insufficient medicine stock for this prescription';
  END IF;

  UPDATE medicines
  SET stock_quantity = stock_quantity - NEW.quantity
  WHERE medicine_id = NEW.medicine_id;
END //
DELIMITER ;
-- Test 1 — stock is reduced. Paracetamol starts at 1000 units and should drop to 990.
SELECT medicine_name, stock_quantity FROM medicines WHERE medicine_id = 2;

INSERT INTO prescriptions
(appointment_id, medicine_id, quantity, dosage, duration_days, unit_price)
VALUES (10, 2, 10, '1-0-1', 5, 2.50);

SELECT medicine_name, stock_quantity FROM medicines WHERE medicine_id = 2;

-- Test 2 — the insert is block. Only 300 units of Calcium + Vitamin D3 are in stock, so this insert must fail.

INSERT INTO prescriptions
(appointment_id, medicine_id, quantity, dosage, duration_days, unit_price)
VALUES (12, 8, 5000, '1-0-0', 30, 7.50);

select * from prescriptions;

-- Step 8 — Practice DML Operations

-- 8.1- Record a Payment and Close a Bill

INSERT INTO payments (bill_id, payment_date, payment_mode, amount, transaction_ref)
VALUES (4, '2026-10-12 11:00:00', 'UPI', 640.00, 'UPI-26101201');

UPDATE bills SET bill_status = 'Paid' WHERE bill_id = 4;

SELECT bill_id, total_amount, amount_paid, balance_due
FROM bill_payment_status WHERE bill_id = 4;

-- 8.2- Discharge a Patient and Free the Room

UPDATE admissions
SET discharge_date = '2026-10-12', admission_status = 'Discharged'
WHERE admission_id = 4;

UPDATE rooms SET is_available = 1 WHERE room_id = 1;

SELECT admission_id, admission_status, discharge_date
FROM admissions WHERE admission_id = 4;

-- 8.3- Revise a Doctor's Consultation Fee

UPDATE doctors SET consultation_fee = 650.00 WHERE doctor_id = 2;

SELECT doctor_name, consultation_fee FROM doctors WHERE doctor_id = 2;

-- 8.4- Delete a No-Show Appointment (Optional Practice)

--  Optional: delete only the No-Show appointment 8
DELETE FROM appointments
WHERE appointment_id = 8 AND appointment_status = 'No-Show';

-- 8.5- See a Foreign Key Protect the Data

-- This must FAIL: patient 1 has appointments, an admission and bills
DELETE FROM patients WHERE patient_id = 1;

DESCRIBE departments;
DESCRIBE doctors;
DESCRIBE patients;
DESCRIBE rooms;
DESCRIBE medicines;
DESCRIBE appointments;
DESCRIBE admissions;
DESCRIBE prescriptions;
DESCRIBE bills;
DESCRIBE payments;

USE hospital_care_analytics;

SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';
show tables;

show full tables;

INSERT INTO payments
(bill_id, payment_date, payment_mode, amount, transaction_ref)
VALUES
(4, '2026-10-12 11:00:00', 'UPI', 640.00, 'UPI-26101201');

SELECT 'departments' AS table_name, COUNT(*) AS total_rows FROM departments
UNION ALL
SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL
SELECT 'patients', COUNT(*) FROM patients
UNION ALL
SELECT 'medicines', COUNT(*) FROM medicines
UNION ALL
SELECT 'appointments', COUNT(*) FROM appointments
UNION ALL
SELECT 'admissions', COUNT(*) FROM admissions
UNION ALL
SELECT 'prescriptions', COUNT(*) FROM prescriptions
UNION ALL
SELECT 'bills', COUNT(*) FROM bills
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;

SHOW DATABASES;
































    
    






















