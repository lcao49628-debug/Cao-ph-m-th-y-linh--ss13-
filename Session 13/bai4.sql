USE RikkeiClinicDB;

-- Trigger  INSERT
DELIMITER //

CREATE TRIGGER PreventDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;

-- Lịch mới đưa vào khung giờ hoàn toàn trống →  Thành công.

INSERT INTO Appointments(appointment_id, doctor_id, appointment_date, status)
VALUES (201, 10, '2026-05-10 09:00:00', 'Pending');

--  Lịch mới đưa vào khung giờ đang có ca 'Pending' →  Bị chặn & Báo lỗi.
INSERT INTO Appointments(appointment_id, doctor_id, appointment_date, status)
VALUES (202, 10, '2026-05-10 09:00:00', 'Pending');

-- Lịch mới đưa vào khung giờ đang có ca 'Cancelled' →  Thành công.
INSERT INTO Appointments(appointment_id, doctor_id, appointment_date, status)
VALUES (203, 10, '2026-05-10 09:00:00', 'Pending');


-- Trigger UPDATE
DELIMITER //

CREATE TRIGGER PreventDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND status <> 'Cancelled'
          AND appointment_id <> OLD.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;

-- Cập nhật trạng thái một ca khám từ 'Pending' sang 'Completed' →  Thành công (Vượt qua ngoại lệ 2).
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 201;