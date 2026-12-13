CREATE DATABASE IF NOT EXISTS rental_management
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE rental_management;

DROP TABLE IF EXISTS rental_rooms;
DROP TABLE IF EXISTS payment_methods;

CREATE TABLE payment_methods (
    payment_method_id INT AUTO_INCREMENT PRIMARY KEY,
    payment_method_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE rental_rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    tenant_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(10) NOT NULL,
    start_date DATE NOT NULL,
    payment_method_id INT NOT NULL,
    note VARCHAR(200) NULL,
    CONSTRAINT fk_rental_rooms_payment_method
        FOREIGN KEY (payment_method_id)
        REFERENCES payment_methods (payment_method_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO payment_methods (payment_method_name) VALUES
    ('Theo tháng'),
    ('Theo quý'),
    ('Theo năm');

INSERT INTO rental_rooms (tenant_name, phone_number, start_date, payment_method_id, note) VALUES
    ('Nguyễn Văn An', '0912345678', DATE_ADD(CURDATE(), INTERVAL 1 DAY), 1, 'Phòng tầng 2, có ban công'),
    ('Trần Thị Bình', '0987654321', DATE_ADD(CURDATE(), INTERVAL 3 DAY), 2, 'Ở 2 người, đã đặt cọc 1 tháng'),
    ('Lê Hoàng Minh', '0905123456', DATE_ADD(CURDATE(), INTERVAL 7 DAY), 3, 'Thanh toán cả năm, miễn phí gửi xe');
