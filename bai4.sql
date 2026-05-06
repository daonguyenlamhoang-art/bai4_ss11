-- PHẦN A: PHÂN TÍCH & ĐỀ XUẤT
/*
Định nghĩa Input / Output
Input
p_patient_id → INT → IN
p_phone → VARCHAR → IN
Output
p_total_due → DECIMAL → OUT
p_message → VARCHAR → OUT
Không cần INOUT → vì không cần cập nhật lại input
Đề xuất 2 giải pháp
Cách 1: IF...ELSE (rẽ nhánh)

Ý tưởng:

Nếu có ID → tìm theo ID
Nếu không có ID nhưng có Phone → tìm theo Phone
Nếu có cả 2 → ưu tiên ID
*/
IF p_patient_id IS NOT NULL THEN
   SELECT ...
ELSEIF p_phone IS NOT NULL THEN
   SELECT ...
END IF;

-- Cách 2: WHERE linh hoạt (1 query duy nhất)
WHERE (patient_id = p_patient_id OR phone = p_phone)
/*
Tiêu chí	IF...ELSE	WHERE linh hoạt
Dễ hiểu		 Rất rõ		 Khó đọc hơn
Debug		 Dễ			Khó
Performance	Tối ưu (1 điều kiện) Có thể quét nhiều hơn
Mở rộng		 Khó		 Linh hoạt
Kiểm soát logic		Chặt	 Dễ sai
*/
-- PHẦN B: THIẾT KẾ & TRIỂN KHAI
/*
Luồng xử lý
Kiểm tra:
Nếu cả ID và Phone đều NULL → báo lỗi
Nếu có ID:
Tra theo ID
Nếu không có ID nhưng có Phone:
Tra theo Phone
Nếu không tìm thấy:
trả 0
message: "Không tìm thấy"
Nếu tìm thấy:
trả total_due
message: "Thành công"

*/
DROP PROCEDURE IF EXISTS GetPatientDebt;
DELIMITER $$

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_patient_id INT;

    -- Case 1: cả 2 NULL
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_due = 0;
        SET p_message = 'Lỗi: Thiếu thông tin tra cứu';

    ELSE
        -- Ưu tiên tìm theo ID
        IF p_patient_id IS NOT NULL THEN
            SELECT patient_id INTO v_patient_id
            FROM Patients
            WHERE patient_id = p_patient_id
            LIMIT 1;

        -- Nếu không có ID thì tìm theo Phone
        ELSE
            SELECT patient_id INTO v_patient_id
            FROM Patients
            WHERE phone = p_phone
            LIMIT 1;
        END IF;

        -- Không tìm thấy
        IF v_patient_id IS NULL THEN
            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';

        -- Tìm thấy → lấy công nợ
        ELSE
            SELECT total_due INTO p_total_due
            FROM Patient_Invoices
            WHERE patient_id = v_patient_id;

            SET p_message = 'Tra cứu thành công';
        END IF;

    END IF;

END $$

DELIMITER ;