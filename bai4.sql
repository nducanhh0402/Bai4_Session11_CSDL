-- PHẦN A: PHÂN TÍCH & ĐỀ XUẤT GIẢI PHÁP
-- 1. Định nghĩa I/O (Input/Output)
-- Để đảm bảo tính linh hoạt, chúng ta cần xác định các tham số sau:
-- Tham số vào (IN):
-- p_PatientID (INT): Mã định danh bệnh nhân.
-- p_Phone (VARCHAR): Số điện thoại liên lạc.
-- Tham số ra (OUT):
-- p_TotalDebt (DECIMAL): Số tiền nợ (mặc định là 0 nếu không tìm thấy hoặc lỗi).
-- p_Message (NVARCHAR): Chuỗi thông báo mô tả trạng thái trả về.
-- 2. Đề xuất 2 Giải pháp xử lý logic
-- Giải pháp 1: Sử dụng cấu trúc rẽ nhánh (IF...ELSE IF)
-- Kiểm tra tính hợp lệ trước. Sau đó dùng IF để ưu tiên tìm theo ID trước, nếu ID trống mới tìm theo Phone.
-- Giải pháp 2: Mệnh đề truy vấn linh hoạt (Flexible WHERE Clause)
-- Sử dụng một câu lệnh SELECT duy nhất với logic OR và xử lý NULL. Ví dụ: WHERE (PatientID = p_PatientID OR p_PatientID IS NULL) AND (Phone = p_Phone OR p_Phone IS NULL).
-- 3. So sánh & Lựa chọn
-- Giải pháp 1: Rẽ nhánh (IF...ELSE)
-- Tốt hơn (Do Query Optimizer dễ dàng chọn Index cho từng trường hợp).
-- Cao hơn một chút về mặt viết Code.
-- Ưu tiên rõ ràng thứ tự tìm kiếm.
-- Giải pháp 2: Truy vấn linh hoạt (Flexible WHERE)
-- Trung bình (Dễ bị lỗi "Parameter Sniffing" hoặc không tối ưu được Index).
-- Thấp, code ngắn gọn, dễ bảo trì.
-- Tìm kiếm đồng thời, nếu khớp cả 2 thì trả về bản ghi chính xác nhất.
-- PHẦN B: THIẾT KẾ & TRIỂN KHAI
-- 1. Thiết kế luồng xử lý
-- Bắt đầu: Nhận tham số p_PatientID và p_Phone.
-- Kiểm tra chặn (Validation): Nếu cả hai đều NULL, gán p_TotalDebt = 0, thông báo lỗi và thoát.
-- Truy vấn theo ID: Nếu p_PatientID có giá trị, thực hiện tìm kiếm.
-- Truy vấn theo Phone: Nếu tìm theo ID không có kết quả (hoặc ID trống) và p_Phone có giá trị, thực hiện tìm kiếm theo Phone.
-- Xử lý kết quả:
-- Nếu tìm thấy: Trả về số tiền và thông báo "Thành công".
-- Nếu không thấy: Trả về 0 và thông báo "Không tìm thấy".
DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_PatientID INT,
    IN p_Phone VARCHAR(15),
    OUT p_TotalDebt DECIMAL(18, 2),
    OUT p_Message NVARCHAR(255)
)
BEGIN
    SET p_TotalDebt = 0;
    IF p_PatientID IS NULL AND p_Phone IS NULL THEN
        SET p_Message = 'Lỗi: Vui lòng nhập Mã bệnh nhân hoặc Số điện thoại';
    ELSE
        SELECT Debt INTO p_TotalDebt
        FROM Patients
        WHERE (p_PatientID IS NOT NULL AND PatientID = p_PatientID)
           OR (p_PatientID IS NULL AND p_Phone IS NOT NULL AND Phone = p_Phone)
        LIMIT 1;
        IF p_TotalDebt IS NOT NULL THEN
            SET p_Message = 'Tra cứu thành công';
        ELSE
            SET p_TotalDebt = 0;
            SET p_Message = 'Thông báo: Không tìm thấy bệnh nhân';
        END IF;
    END IF;
END //

DELIMITER ;
-- 3. Nghiệm thu & Kiểm thử
-- 1. Chỉ truyền ID
CALL GetPatientDebt(101, NULL, @Debt, @Msg);
SELECT @Debt AS TotalDebt, @Msg AS Status;

-- 2. Chỉ truyền Phone
CALL GetPatientDebt(NULL, '0901234567', @Debt, @Msg);
SELECT @Debt AS TotalDebt, @Msg AS Status;

-- 3. Truyền NULL cả hai (Kịch bản chặn lười biếng)
CALL GetPatientDebt(NULL, NULL, @Debt, @Msg);
SELECT @Debt AS TotalDebt, @Msg AS Status;

-- 4. Truyền dữ liệu không tồn tại
CALL GetPatientDebt(9999, '0000000000', @Debt, @Msg);
SELECT @Debt AS TotalDebt, @Msg AS Status;








