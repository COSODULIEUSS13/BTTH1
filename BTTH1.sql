/* BÀI THỰC HÀNH: TẠO TRIGGER KIỂM TRA TÍNH HỢP LỆ CỦA NGÀY SINH
   Mục tiêu: Sử dụng Trigger để đảm bảo ngày sinh luôn nhỏ hơn ngày hiện tại.
*/

-- 1. Chuẩn bị bảng dữ liệu
CREATE DATABASE IF NOT EXISTS SchoolManagement;
USE SchoolManagement;

CREATE TABLE IF NOT EXISTS student (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    birthday DATE NOT NULL,
    phone VARCHAR(20)
);


-- ==========================================================
-- 2, 3 & 4: TẠO TRIGGER VÀ XỬ LÝ LỖI
-- ==========================================================
DELIMITER //

CREATE TRIGGER tg_check_birthday_before_insert
BEFORE INSERT ON student
FOR EACH ROW
BEGIN
    -- Nếu ngày sinh (NEW.birthday) lớn hơn hoặc bằng ngày hiện tại
    IF NEW.birthday >= CURRENT_DATE THEN
        -- Ném lỗi và ngăn chặn hành động chèn dữ liệu
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi hệ thống: Ngày sinh không hợp lệ, phải nhỏ hơn ngày hôm nay!';
    END IF;
END //

DELIMITER ;


-- ==========================================================
-- 5. KIỂM TRA DỮ LIỆU
-- ==========================================================

-- TRƯỜNG HỢP 1: Chèn lỗi (Ngày sinh là ngày hôm nay: 2026-05-15)
-- Kết quả kỳ vọng: MySQL báo lỗi và không chèn được.
INSERT INTO student (name, birthday, phone) 
VALUES ('Trần Văn B', CURRENT_DATE, '0987654321');


-- TRƯỜNG HỢP 2: Chèn thành công (Ngày sinh hợp lệ)
-- Kết quả kỳ vọng: Dữ liệu được thêm vào bảng bình thường.
INSERT INTO student (name, birthday, phone) 
VALUES ('Lê Thị C', '2000-01-01', '0123456789');


-- Kiểm tra lại danh sách để xác nhận kết quả
SELECT * FROM student;

/* PHÂN TÍCH KỸ THUẬT CHO ĐẠT:
   
   1. BEFORE INSERT: Trigger này chạy "trước" khi lệnh INSERT hoàn tất. 
      Nó giống như việc soát vé ở cửa rạp phim, không có vé (hoặc vé sai) là không được vào.
      
   2. Biến NEW: Đây là một từ khóa cực kỳ quan trọng. 
      'NEW' đại diện cho dòng dữ liệu "đang chờ" được chèn vào bảng. 
      Bạn dùng 'NEW.birthday' để lấy ra cái ngày sinh mà người dùng vừa gõ.
      
   3. SIGNAL SQLSTATE '45000': 
      '45000' là một mã lỗi chung (user-defined exception) trong SQL. 
      Khi lệnh này được kích hoạt, nó sẽ hủy bỏ toàn bộ tiến trình INSERT đang diễn ra.
      
   4. CURRENT_DATE: Hàm này lấy ngày hiện tại của hệ thống. 
      Việc so sánh NEW.birthday >= CURRENT_DATE đảm bảo không có "người đến từ tương lai" 
      nào đăng ký vào hệ thống của bạn được.
*/