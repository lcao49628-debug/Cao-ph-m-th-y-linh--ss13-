USE RikkeiClinicDB;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Lỗi logic: Dùng NEW thay vì OLD khiến toàn bộ hệ thống bị "tê liệt"
    IF NEW.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
    END IF;
END //

DELIMITER ;

-- Câu lệnh UPDATE gây lỗi 
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

/*
Để kiểm tra xem một lịch khám đã hoàn thành trong quá khứ hay chưa, ta phải dùng OLD.status.

Vì OLD phản ánh trạng thái trước khi cập nhật, 
chỉ khi giá trị cũ đã là 'Completed' thì mới cần chặn mọi thay đổi.
*/

DROP TRIGGER IF EXISTS PreventStatusRevert;

-- Trigger mới
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Chỉ chặn khi trạng thái cũ đã là 'Completed'
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không được phép thay đổi trạng thái của lịch khám đã hoàn thành!';
    END IF;
END //

DELIMITER ;
