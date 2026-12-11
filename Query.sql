CREATE DATABASE IF NOT EXISTS ql_tkb_nhom09
 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ql_tkb_nhom09;

CREATE TABLE if NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) DEFAULT NULL,
    role ENUM('admin', 'staff', 'lecturer', 'student') NOT NULL,
    status ENUM('active', 'locked') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS semesters (
    semester_id INT AUTO_INCREMENT PRIMARY KEY,
    semester_name VARCHAR(100) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    registration_start DATE DEFAULT NULL,
    registration_end DATE DEFAULT NULL,
    status ENUM('upcoming', 'active', 'completed') NOT NULL DEFAULT 'active',
    CHECK (end_date >= start_date)
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS classes (
    class_id INT AUTO_INCREMENT PRIMARY KEY,
    class_code VARCHAR(30) NOT NULL UNIQUE,
    class_name VARCHAR(100) NOT NULL,
    major VARCHAR(100) NOT NULL,
    course VARCHAR(20) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    number_of_students INT NOT NULL DEFAULT 0,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    class_id INT NOT NULL,
    student_code VARCHAR(30) NOT NULL UNIQUE,
    date_of_birth DATE DEFAULT NULL,
    gender ENUM('Nam', 'Nữ', 'Khác') NOT NULL DEFAULT 'Nam',
    address VARCHAR(255) DEFAULT NULL,
    enrollment_year YEAR NOT NULL,
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_students_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS lecturers (
    lecturer_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    lecturer_code VARCHAR(30) NOT NULL UNIQUE,
    date_of_birth DATE DEFAULT NULL,
    gender ENUM('Nam', 'Nữ', 'Khác') NOT NULL DEFAULT 'Nam',
    address VARCHAR(255) DEFAULT NULL,
    academic_title VARCHAR(50) DEFAULT NULL,
    degree VARCHAR(50) DEFAULT NULL,
    specialization VARCHAR(150) DEFAULT NULL,
    CONSTRAINT fk_lecturers_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS subjects (
    subject_id INT AUTO_INCREMENT PRIMARY KEY,
    subject_code VARCHAR(30) NOT NULL UNIQUE,
    subject_name VARCHAR(150) NOT NULL,
    credits TINYINT UNSIGNED NOT NULL DEFAULT 3,
    theory_periods TINYINT UNSIGNED NOT NULL DEFAULT 30,
    practice_periods TINYINT UNSIGNED NOT NULL DEFAULT 15,
    description TEXT DEFAULT NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active'
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_code VARCHAR(30) NOT NULL UNIQUE,
    building VARCHAR(50) NOT NULL,
    floor TINYINT NOT NULL,
    room_type ENUM('Lý thuyết', 'Thực hành', 'Hội trường') NOT NULL DEFAULT 'Lý thuyết',
    capacity SMALLINT UNSIGNED NOT NULL DEFAULT 50,
    equipment VARCHAR(255) DEFAULT NULL,
    status ENUM('available', 'maintenance') NOT NULL DEFAULT 'available'
) ENGINE=InnoDB;

CREATE TABLE if NOT EXISTS schedules (
    schedule_id INT AUTO_INCREMENT PRIMARY KEY,
    class_id INT NOT NULL,
    subject_id INT NOT NULL,
    lecturer_id INT NOT NULL,
    room_id INT NOT NULL,
    semester_id INT NOT NULL,
    day_of_week TINYINT UNSIGNED NOT NULL,
    start_period TINYINT UNSIGNED NOT NULL,
    end_period TINYINT UNSIGNED NOT NULL,
    start_week TINYINT UNSIGNED NOT NULL,
    end_week TINYINT UNSIGNED NOT NULL,
    note VARCHAR(255) DEFAULT NULL,
    status ENUM('scheduled', 'cancelled') NOT NULL DEFAULT 'scheduled',
    CONSTRAINT fk_schedules_class FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_lecturer FOREIGN KEY (lecturer_id) REFERENCES lecturers(lecturer_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_room FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_schedules_semester FOREIGN KEY (semester_id) REFERENCES semesters(semester_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CHECK (day_of_week BETWEEN 2 AND 8),
    CHECK (start_period BETWEEN 1 AND 12),
    CHECK (end_period BETWEEN 1 AND 12),
    CHECK (end_period >= start_period),
    CHECK (end_week >= start_week)
) ENGINE=InnoDB;

INSERT INTO users (username, password, full_name, email, phone, role, status) VALUES
('admin', SHA2('123456', 256), 'Phạm Thị Thu', 'admin@nhom09.edu.vn', '0901000001', 'admin', 'active'),
('daotao01', SHA2('123456', 256), 'Nguyễn Minh Long', 'daotao@nhom09.edu.vn', '0901000002', 'staff', 'active'),
('gv01', SHA2('123456', 256), 'Hoàng Anh Đức', 'hoanganhduc@nhom09.edu.vn', '0901000003', 'lecturer', 'active'),
('gv02', SHA2('123456', 256), 'Nông Thị Hoài', 'nongthihoai@nhom09.edu.vn', '0901000004', 'lecturer', 'active'),
('sv01', SHA2('123456', 256), 'Ngô Đức Trọng', 'ngoductrong@nhom09.edu.vn', '0901000005', 'student', 'active');

INSERT INTO semesters (semester_name, academic_year, start_date, end_date, registration_start, registration_end, status) VALUES
('Học kỳ 1', '2026-2027', '2026-08-17', '2026-12-27', '2026-07-20', '2026-08-05', 'active'),
('Học kỳ 2', '2026-2027', '2027-01-11', '2027-05-23', '2026-12-20', '2027-01-05', 'upcoming');

INSERT INTO classes (class_code, class_name, major, course, academic_year, number_of_students, status) VALUES
('DCCTKT68A', 'Tin học kinh tế K68A', 'Tin học kinh tế', 'K68', '2023-2027', 55, 'active'),
('DCCTPM68B', 'Công nghệ phần mềm K68B', 'Công nghệ phần mềm', 'K68', '2023-2027', 60, 'active');

INSERT INTO students (user_id, class_id, student_code, date_of_birth, gender, address, enrollment_year) VALUES
(5, 1, '2421050145', '2005-05-14', 'Nam', 'Hà Nội', 2024);

INSERT INTO lecturers (user_id, lecturer_code, date_of_birth, gender, address, academic_title, degree, specialization) VALUES
(3, 'GV001', '1988-09-10', 'Nam', 'Hà Nội', 'Không', 'Thạc sĩ', 'Phát triển ứng dụng Web'),
(4, 'GV002', '1990-03-22', 'Nữ', 'Hà Nội', 'Không', 'Tiến sĩ', 'Hệ quản trị cơ sở dữ liệu');

INSERT INTO subjects (subject_code, subject_name, credits, theory_periods, practice_periods, description, status) VALUES
('7080116', 'Phát triển ứng dụng Web', 3, 30, 15, 'HTML, CSS, Bootstrap 5, JavaScript, PHP, MySQL', 'active'),
('7080110', 'Hệ quản trị cơ sở dữ liệu', 3, 30, 15, 'Thiết kế và quản trị CSDL quan hệ MySQL', 'active'),
('7080122', 'Phân tích thiết kế hệ thống', 3, 30, 15, 'Phân tích yêu cầu, UML và thiết kế phần mềm', 'active');

INSERT INTO rooms (room_code, building, floor, room_type, capacity, equipment, status) VALUES
('C402', 'Nhà C', 4, 'Lý thuyết', 70, 'Máy chiếu, Micro, Điều hòa', 'available'),
('PM301', 'Nhà B', 3, 'Thực hành', 45, '45 Máy tính, Máy chiếu, Mạng LAN', 'available'),
('A205', 'Nhà A', 2, 'Lý thuyết', 60, 'Máy chiếu, Bảng từ', 'available');

INSERT INTO schedules (class_id, subject_id, lecturer_id, room_id, semester_id, day_of_week, start_period, end_period, start_week, end_week, note, status) VALUES
(1, 1, 1, 1, 1, 2, 1, 3, 1, 15, 'Học lý thuyết Web', 'scheduled'),
(1, 1, 1, 2, 1, 4, 7, 9, 3, 15, 'Thực hành phòng máy', 'scheduled'),
(1, 2, 2, 3, 1, 3, 4, 6, 1, 15, 'Mang theo laptop', 'scheduled'),
(2, 3, 2, 1, 1, 5, 1, 3, 1, 15, 'Lớp K68B', 'scheduled');
ql_tkb_nhom09ql_tkb_nhom09