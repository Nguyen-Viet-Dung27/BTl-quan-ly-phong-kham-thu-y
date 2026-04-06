-- ============================================================
-- PetCare Veterinary Clinic Management System
-- Database Schema + Seed Data
-- MySQL 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS petcarelast CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE petcarelast;

-- ============================================================
-- TABLE: users
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50) UNIQUE NOT NULL,
    password      VARCHAR(255) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    full_name   VARCHAR(100) NOT NULL,
    phone       VARCHAR(20),
    role        ENUM('ADMIN','DOCTOR','CUSTOMER') NOT NULL DEFAULT 'CUSTOMER',
    avatar_url  VARCHAR(255) DEFAULT NULL,
    loyalty_points INT NOT NULL DEFAULT 0,
    is_active   TINYINT(1) NOT NULL DEFAULT 1,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: pets
-- ============================================================
CREATE TABLE IF NOT EXISTS pets (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    owner_id    INT NOT NULL,
    name        VARCHAR(100) NOT NULL,
    species     VARCHAR(50) NOT NULL,
    breed       VARCHAR(100),
    age         INT,
    weight      DECIMAL(5,2),
    photo_url   VARCHAR(255),
    notes       TEXT,
    is_active   TINYINT(1) NOT NULL DEFAULT 1,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: doctor_profiles
-- ============================================================
CREATE TABLE IF NOT EXISTS doctor_profiles (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    user_id             INT NOT NULL UNIQUE,
    specialization      VARCHAR(100),
    bio                 TEXT,
    experience_years    INT DEFAULT 0,
    consultation_fee    DECIMAL(10,2) DEFAULT 200000.00,
    rating              DECIMAL(3,2) DEFAULT 5.00,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: doctor_schedules
-- ============================================================
CREATE TABLE IF NOT EXISTS doctor_schedules (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id       INT NOT NULL,
    day_of_week     ENUM('MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY') NOT NULL,
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL,
    is_available    TINYINT(1) DEFAULT 1,
    FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: appointments
-- ============================================================
CREATE TABLE IF NOT EXISTS appointments (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    pet_id              INT NOT NULL,
    doctor_id           INT NOT NULL,
    customer_id         INT NOT NULL,
    appointment_date    DATETIME NOT NULL,
    time_slot           VARCHAR(20),
    status              ENUM('WAITING','IN_PROGRESS','COMPLETED','CANCELLED') NOT NULL DEFAULT 'WAITING',
    reason              TEXT,
    notes               TEXT,
    created_at          DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (pet_id) REFERENCES pets(id),
    FOREIGN KEY (doctor_id) REFERENCES users(id),
    FOREIGN KEY (customer_id) REFERENCES users(id)
);

-- ============================================================
-- TABLE: medical_records
-- ============================================================
CREATE TABLE IF NOT EXISTS medical_records (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL UNIQUE,
    diagnosis       TEXT,
    symptoms        TEXT,
    treatment       TEXT,
    follow_up_date  DATE,
    weight          DECIMAL(5,2),
    temperature     DECIMAL(4,1),
    notes           TEXT,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: medicines
-- ============================================================
CREATE TABLE IF NOT EXISTS medicines (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(200) NOT NULL,
    unit            VARCHAR(50) NOT NULL DEFAULT 'viên',
    price_per_unit  DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock_quantity  INT NOT NULL DEFAULT 0,
    description     TEXT,
    category        VARCHAR(100),
    is_active       TINYINT(1) DEFAULT 1,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: prescriptions
-- ============================================================
CREATE TABLE IF NOT EXISTS prescriptions (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    medical_record_id   INT NOT NULL,
    medicine_id         INT NOT NULL,
    quantity            INT NOT NULL DEFAULT 1,
    dosage              VARCHAR(255),
    notes               TEXT,
    FOREIGN KEY (medical_record_id) REFERENCES medical_records(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id)
);

-- ============================================================
-- TABLE: invoices
-- ============================================================
CREATE TABLE IF NOT EXISTS invoices (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL UNIQUE,
    customer_id     INT NOT NULL,
    subtotal        DECIMAL(12,2) DEFAULT 0.00,
    discount        DECIMAL(12,2) DEFAULT 0.00,
    tax             DECIMAL(12,2) DEFAULT 0.00,
    total           DECIMAL(12,2) DEFAULT 0.00,
    points_used     INT DEFAULT 0,
    status          ENUM('PENDING','PAID','CANCELLED') DEFAULT 'PENDING',
    payment_method  ENUM('CASH','BANK_TRANSFER','LOYALTY_POINTS','MIXED') DEFAULT 'CASH',
    paid_at         DATETIME,
    notes           TEXT,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id),
    FOREIGN KEY (customer_id) REFERENCES users(id)
);

-- ============================================================
-- TABLE: invoice_items
-- ============================================================
CREATE TABLE IF NOT EXISTS invoice_items (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id  INT NOT NULL,
    item_type   ENUM('CONSULTATION','MEDICINE','SERVICE','OTHER') DEFAULT 'CONSULTATION',
    description VARCHAR(255) NOT NULL,
    quantity    INT NOT NULL DEFAULT 1,
    unit_price  DECIMAL(10,2) NOT NULL,
    total       DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: notifications
-- ============================================================
CREATE TABLE IF NOT EXISTS notifications (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    title       VARCHAR(255) NOT NULL,
    message     TEXT NOT NULL,
    type        ENUM('APPOINTMENT','INVOICE','REMINDER','SYSTEM','AI_SUGGESTION') DEFAULT 'SYSTEM',
    is_read     TINYINT(1) DEFAULT 0,
    link_url    VARCHAR(255),
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: loyalty_transactions
-- ============================================================
CREATE TABLE IF NOT EXISTS loyalty_transactions (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    customer_id     INT NOT NULL,
    points          INT NOT NULL,
    type            ENUM('EARN','REDEEM') NOT NULL,
    description     VARCHAR(255),
    reference_id    INT,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: chat_messages
-- ============================================================
CREATE TABLE IF NOT EXISTS chat_messages (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    sender_id   INT NOT NULL,
    receiver_id INT NOT NULL,
    message     TEXT NOT NULL,
    is_read     TINYINT(1) DEFAULT 0,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES users(id),
    FOREIGN KEY (receiver_id) REFERENCES users(id)
);

-- ============================================================
-- SEED DATA
-- ============================================================

-- Admin: admin / Admin@123
INSERT INTO users (username, password, email, full_name, phone, role) VALUES
('admin', 'Admin@123', 'admin@petcare.vn', 'Quản Trị Viên', '0901234567', 'ADMIN');

-- Doctors: doctor1 / Admin@123, doctor2 / Admin@123
INSERT INTO users (username, password, email, full_name, phone, role) VALUES
('doctor1', 'Admin@123', 'nguyen.minh@petcare.vn', 'BS. Nguyễn Văn Minh', '0902345678', 'DOCTOR'),
('doctor2', 'Admin@123', 'tran.lan@petcare.vn', 'BS. Trần Thị Lan', '0903456789', 'DOCTOR'),
('doctor3', 'Admin@123', 'le.tuan@petcare.vn', 'BS. Lê Văn Tuấn', '0904567890', 'DOCTOR');

-- Customers: customer1 / Admin@123
INSERT INTO users (username, password, email, full_name, phone, role, loyalty_points) VALUES
('customer1', 'Admin@123', 'khach1@gmail.com', 'Trần Văn An', '0905678901', 'CUSTOMER', 150),
('customer2', 'Admin@123', 'khach2@gmail.com', 'Nguyễn Thị Bình', '0906789012', 'CUSTOMER', 80),
('customer3', 'Admin@123', 'khach3@gmail.com', 'Lê Thị Chi', '0907890123', 'CUSTOMER', 220);

-- NOTE: All seed passwords = 'Admin@123'
-- In production, consider encrypting passwords.

-- Doctor profiles
INSERT INTO doctor_profiles (user_id, specialization, bio, experience_years, consultation_fee, rating) VALUES
(2, 'Nội khoa thú y', 'Bác sĩ chuyên khoa nội với 10 năm kinh nghiệm điều trị chó, mèo và các thú cưng nhỏ.', 10, 250000.00, 4.8),
(3, 'Ngoại khoa & Phẫu thuật', 'Chuyên gia phẫu thuật với 8 năm kinh nghiệm, thực hiện hơn 500 ca mổ thành công.', 8, 350000.00, 4.9),
(4, 'Da liễu & Dinh dưỡng', 'Chuyên gia về các bệnh da liễu và tư vấn dinh dưỡng cho thú cưng.', 6, 200000.00, 4.7);

-- Doctor schedules (Mon-Sat)
INSERT INTO doctor_schedules (doctor_id, day_of_week, start_time, end_time) VALUES
(2, 'MONDAY', '08:00:00', '12:00:00'), (2, 'MONDAY', '13:30:00', '17:30:00'),
(2, 'WEDNESDAY', '08:00:00', '12:00:00'), (2, 'WEDNESDAY', '13:30:00', '17:30:00'),
(2, 'FRIDAY', '08:00:00', '12:00:00'), (2, 'SATURDAY', '08:00:00', '12:00:00'),
(3, 'TUESDAY', '08:00:00', '12:00:00'), (3, 'TUESDAY', '13:30:00', '17:30:00'),
(3, 'THURSDAY', '08:00:00', '12:00:00'), (3, 'THURSDAY', '13:30:00', '17:30:00'),
(3, 'SATURDAY', '13:30:00', '17:30:00'),
(4, 'MONDAY', '13:30:00', '17:30:00'), (4, 'WEDNESDAY', '08:00:00', '12:00:00'),
(4, 'FRIDAY', '08:00:00', '17:30:00');

-- Pets
INSERT INTO pets (owner_id, name, species, breed, age, weight, notes) VALUES
(5, 'Milo', 'Chó', 'Golden Retriever', 3, 25.50, 'Tiêm phòng dại lần cuối: 2024-01-15'),
(5, 'Kitty', 'Mèo', 'Scottish Fold', 2, 4.20, 'Tiêm phòng 3 mũi lần cuối: 2024-03-01'),
(6, 'Buddy', 'Chó', 'Corgi', 5, 12.80, 'Dị ứng với một số loại thức ăn'),
(6, 'Luna', 'Mèo', 'Mèo Nhật', 1, 3.50, NULL),
(7, 'Rex', 'Chó', 'Husky', 4, 28.00, 'Cần theo dõi khớp háng'),
(7, 'Coco', 'Chó', 'Poodle', 2, 5.20, NULL);

-- Medicines
INSERT INTO medicines (name, unit, price_per_unit, stock_quantity, category, description) VALUES
('Amoxicillin 250mg', 'viên', 5000.00, 500, 'Kháng sinh', 'Kháng sinh phổ rộng điều trị nhiễm khuẩn'),
('Metronidazole 250mg', 'viên', 4000.00, 300, 'Kháng sinh', 'Điều trị nhiễm khuẩn đường tiêu hóa'),
('Frontline Plus (chó < 10kg)', 'ống', 85000.00, 50, 'Phòng ký sinh', 'Trị ve, bọ chét cho chó dưới 10kg'),
('Frontline Plus (chó 10-20kg)', 'ống', 95000.00, 50, 'Phòng ký sinh', 'Trị ve, bọ chét cho chó 10-20kg'),
('Advantage II (mèo)', 'ống', 75000.00, 40, 'Phòng ký sinh', 'Trị bọ chét cho mèo'),
('Panamax (giảm đau/hạ sốt)', 'viên', 3000.00, 400, 'Giảm đau', 'Paracetamol thú y, giảm đau và hạ sốt'),
('Vitamin B Complex', 'viên', 2000.00, 200, 'Vitamin', 'Bổ sung vitamin nhóm B'),
('Omeprazole 20mg', 'viên', 6000.00, 150, 'Tiêu hóa', 'Điều trị loét dạ dày, trào ngược'),
('Dexamethasone 0.5mg', 'viên', 8000.00, 100, 'Chống viêm', 'Corticosteroid chống viêm'),
('NaCl 0.9% (truyền dịch)', 'chai', 45000.00, 80, 'Dịch truyền', 'Dung dịch muối sinh lý'),
('Vaccine Dại (Rabisin)', 'lọ', 150000.00, 30, 'Vaccine', 'Vaccine phòng bệnh dại'),
('Vaccine 7 bệnh (chó)', 'lọ', 180000.00, 25, 'Vaccine', 'Vaccine phòng 7 bệnh cho chó'),
('Vaccine 3 mũi (mèo)', 'lọ', 160000.00, 20, 'Vaccine', 'Vaccine tam liên cho mèo'),
('Probiotics cho thú cưng', 'gói', 12000.00, 100, 'Hỗ trợ tiêu hóa', 'Men tiêu hóa dạng bột'),
('Dầu cá Omega-3', 'viên', 3500.00, 120, 'Dinh dưỡng', 'Bổ sung omega-3 cho lông mượt');

-- Sample appointments (recent)
INSERT INTO appointments (pet_id, doctor_id, customer_id, appointment_date, time_slot, status, reason) VALUES
(1, 2, 5, DATE_ADD(NOW(), INTERVAL 1 DAY), '09:00', 'WAITING', 'Tiêm phòng định kỳ'),
(3, 3, 6, DATE_ADD(NOW(), INTERVAL 2 DAY), '14:00', 'WAITING', 'Kiểm tra sức khỏe tổng quát'),
(5, 2, 7, DATE_ADD(NOW(), INTERVAL 3 DAY), '10:00', 'WAITING', 'Khám đau khớp háng');

-- Completed appointment for demo invoice
INSERT INTO appointments (pet_id, doctor_id, customer_id, appointment_date, time_slot, status, reason) VALUES
(2, 3, 5, DATE_SUB(NOW(), INTERVAL 5 DAY), '09:00', 'COMPLETED', 'Mèo bỏ ăn, ói mửa');

-- Medical record for completed appointment
INSERT INTO medical_records (appointment_id, diagnosis, symptoms, treatment, follow_up_date, weight, temperature, notes) VALUES
(4, 'Viêm dạ dày cấp tính', 'Bỏ ăn 2 ngày, ói mửa nhiều lần, lờ đờ', 'Truyền dịch, thuốc chống nôn, kháng sinh', DATE_ADD(CURDATE(), INTERVAL 7 DAY), 4.10, 39.2, 'Theo dõi thêm 1 tuần, cho ăn thức ăn mềm dễ tiêu');

-- Invoice for completed appointment
INSERT INTO invoices (appointment_id, customer_id, subtotal, discount, tax, total, status, payment_method, paid_at) VALUES
(4, 5, 745000.00, 0.00, 0.00, 745000.00, 'PAID', 'CASH', DATE_SUB(NOW(), INTERVAL 5 DAY));

INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, total) VALUES
(1, 'CONSULTATION', 'Phí khám bệnh - BS. Trần Thị Lan', 1, 350000.00, 350000.00),
(1, 'SERVICE', 'Truyền dịch NaCl 0.9%', 2, 45000.00, 90000.00),
(1, 'MEDICINE', 'Metronidazole 250mg', 10, 4000.00, 40000.00),
(1, 'MEDICINE', 'Omeprazole 20mg', 7, 6000.00, 42000.00),
(1, 'MEDICINE', 'Probiotics cho thú cưng', 5, 12000.00, 60000.00),
(1, 'MEDICINE', 'Vitamin B Complex', 10, 2000.00, 20000.00);

-- Prescriptions
INSERT INTO prescriptions (medical_record_id, medicine_id, quantity, dosage, notes) VALUES
(1, 2, 10, '1 viên/ngày, sau ăn', '5 ngày'),
(1, 8, 7, '1 viên/ngày, trước ăn 30 phút', '7 ngày'),
(1, 14, 5, '1 gói/ngày, pha với nước', '5 ngày'),
(1, 7, 10, '1 viên/ngày', '10 ngày');

-- Notifications
INSERT INTO notifications (user_id, title, message, type, is_read) VALUES
(5, 'Lịch khám sắp tới', 'Milo có lịch khám ngày mai lúc 09:00 với BS. Nguyễn Văn Minh', 'REMINDER', 0),
(5, 'Hóa đơn đã thanh toán', 'Hóa đơn #1 cho Kitty đã được thanh toán thành công - 745,000đ', 'INVOICE', 1),
(5, 'Gợi ý tiêm phòng', 'Milo cần tiêm vaccine nhắc lại. Vui lòng đặt lịch sớm!', 'AI_SUGGESTION', 0);

-- Loyalty transactions
INSERT INTO loyalty_transactions (customer_id, points, type, description, reference_id) VALUES
(5, 75, 'EARN', 'Tích điểm từ hóa đơn #1 (745,000đ)', 1),
(5, 75, 'EARN', 'Bonus điểm chào mừng', NULL);

INSERT INTO medical_records (appointment_id, diagnosis, treatment, notes, created_at, updated_at)
SELECT id, 'Khám tổng quát', 'Chăm sóc cơ bản', 'hehehe', NOW(), NOW()
FROM appointments
WHERE status = 'COMPLETED'
  AND id NOT IN (SELECT appointment_id FROM medical_records);
