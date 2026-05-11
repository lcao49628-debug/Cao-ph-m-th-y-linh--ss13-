USE RikkeiClinicDB;

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(15,2) NOT NULL,
    new_price DECIMAL(15,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference DECIMAL(15,2) NOT NULL,
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

DELIMITER //

CREATE TRIGGER TrackPriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chặn giá mới <= 0
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- Nếu giá không đổi thì bỏ qua
    IF NEW.price = OLD.price THEN
        LEAVE TrackPriceChanges;
    END IF;

    -- Nếu tăng giá
    IF NEW.price > OLD.price THEN
        INSERT INTO Price_Changes_Log(medicine_id, old_price, new_price, change_type, difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
    END IF;

    -- Nếu giảm giá
    IF NEW.price < OLD.price THEN
        INSERT INTO Price_Changes_Log(medicine_id, old_price, new_price, change_type, difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
    END IF;
END //

DELIMITER ;



-- Tăng giá hợp lệ
UPDATE Medicines SET price = 150000 WHERE medicine_id = 1;

-- Giảm giá hợp lệ
UPDATE Medicines SET price = 80000 WHERE medicine_id = 1;

-- Cập nhật tồn kho
UPDATE Medicines SET stock = stock + 10 WHERE medicine_id = 1;

-- Nhập giá âm
UPDATE Medicines SET price = -5000 WHERE medicine_id = 1;

/*
Cấu trúc bảng Price_Changes_Log (nhật ký biến động giá):
	log_id (PK, AUTO_INCREMENT)
	medicine_id (FK tham chiếu Medicines)
	old_price (giá cũ)
	new_price (giá mới)
	change_type (VARCHAR: 'TĂNG GIÁ' hoặc 'GIẢM GIÁ')
	difference (số tiền chênh lệch)
	change_time (TIMESTAMP, mặc định NOW())
    
Thời điểm kích hoạt Trigger:
BEFORE UPDATE trên bảng Medicines.

Luồng logic xử lý (OLD/NEW):
	Nếu NEW.price <= 0 → chặn ngay, báo lỗi.
	Nếu NEW.price = OLD.price → không làm gì, không sinh log.
	Nếu NEW.price > OLD.price → ghi log với trạng thái 'TĂNG GIÁ', chênh lệch = NEW.price - OLD.price.
	Nếu NEW.price < OLD.price → ghi log với trạng thái 'GIẢM GIÁ', chênh lệch = OLD.price - NEW.price.
*/