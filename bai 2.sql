USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE TransferBed (
	IN p_patient_id INT,
    IN p_new_bed_id INT 
)
BEGIN 
	UPDATE Beds 
    SET patient_id  = NULL
    WHERE patient_id = p_patient_id;
    
    UPDATE Beds 
    SET patient_id = p_patient_id 
    WHERE bed_id = p_new_bed_id;
END //
DELIMITER ;

-- PHẦN A: PHÂN TÍCH
-- Việc bệnh nhân mất tích khỏi hệ thống đang vi phạm tính Atomicity.
-- Vì quá trình thực hiện chuyển giường phải đc thực hiện toàn bộ hoặc không làm gì cả.

-- PHẦN B: SỬA CHỮA
DROP PROCEDURE IF EXISTS TransferBed;
DELIMITER $$
CREATE PROCEDURE TransferBed (
	IN p_patient_id INT, 
    IN p_new_bed_id INT
)
BEGIN 
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
    END ;
    
    START TRANSACTION;
    -- Giải phóng giường cũ
    UPDATE Beds 
    SET patient_id = NULL
    WHERE patient_id = p_patient_id;
    
    -- Gán bênh nhân vào giường mới
    UPDATE Beds
    SET patient_id = p_patient_id 
    WHERE bed_id = p_new_bed_id;
    
    COMMIT;
END $$
DELIMITER ;


SELECT * FROM Beds;
CALL TransferBed(1, 201);


