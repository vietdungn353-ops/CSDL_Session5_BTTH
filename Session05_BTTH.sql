CREATE DATABASE  session05_sql;
USE session05_sql;

CREATE TABLE Orderd (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    total_amount DECIMAL(10,2),
    status VARCHAR(20),
    note TEXT
);

INSERT INTO Orderd (user_id, total_amount, status, note) VALUES 
(1, 4500000, 'DELIVERING', 'Giao hàng gấp'),
(NULL, 2500000, 'PENDING', 'Đơn ảo'),
(2, 4500000, 'CANCELLED', 'Gấp lắm'),
(3, 10000000, 'PENDING', 'Gấp'),
(NULL, 100000, 'PENDING', 'Đơn ảo rẻ');  

/*
	Bản vẽ Logic (Mổ xẻ Bẫy Toán Tử)
	Lý do làm hỏng điều kiện:
	- Trong SQL, toán tử AND có độ ưu tiên cao hơn OR. Nếu không cẩn thận, câu lệnh sẽ bị hiểu sai.
		- Sai lầm: WHERE amount BETWEEN ... AND status != 'CANCELLED' AND note LIKE '%gấp%' OR user_id IS NULL
		- Hệ quả: SQL sẽ gộp cụm AND trước, và sau cùng mới xử lý OR user_id IS NULL. 
		  Điều này khiến mọi đơn hàng ảo (user_id là NULL) đều lọt lưới bất kể giá trị tiền là bao nhiêu hay có bị hủy hay không.
	- Kỹ thuật "Khóa chặt bẫy":
		Sử dụng Dấu ngoặc đơn () để đóng gói cụm điều kiện OR lại. Việc này ép SQL phải kiểm tra tính đúng đắn của Khoảng giá và Trạng thái trước,
		sau đó mới xét đến nhóm điều kiện tùy biến của Admin.
*/

/* PHÂN TÍCH CÂU LỆNH:
   - Dùng BETWEEN: Để lọc chính xác khoảng giá 2tr - 5tr.
   - Dùng ( ) : Để nhóm bộ lọc Kép, đảm bảo không phá vỡ điều kiện tiền và trạng thái.
   - Dùng CASE WHEN: Để tạo cột ảo Alert_Level linh hoạt.
*/
SELECT 
    order_id, 
    user_id, 
    total_amount, 
    note,
    -- Yêu cầu 4: Tùy biến hiển thị mức độ cảnh báo
    CASE 
		WHEN user_id IS NULL THEN 'Nguy hiểm'
        WHEN total_amount > 4000000 THEN 'Nguy hiểm'
        ELSE 'Bình thường'
    END AS Alert_Level
FROM Orderd
WHERE 
    -- Yêu cầu 1: Khoảng giá trị
    total_amount BETWEEN 2000000 AND 5000000 
    
    -- Yêu cầu 2: Tuyệt đối không lấy đơn đã hủy
    AND status <> 'CANCELLED' 
    
    -- Yêu cầu 3: Bộ lọc Kép (Dùng ngoặc đơn để khóa bẫy logic)
    AND (note LIKE '%gấp%' OR user_id IS NULL)

-- Yêu cầu 5: Ưu tiên đơn đắt tiền nhất và phân trang
ORDER BY total_amount DESC
LIMIT 20 OFFSET 0;

/*
	Quy trình chống bẫy đầu vào (Phân trang)Công thức tính OFFSET:
	Trong SQL, để lấy dữ liệu cho Trang N với mỗi trang có S dòng, công thức tính là: OFFSET = (N - 1) x S.
	Với yêu cầu: Trang 3, giới hạn 20 dòng (S = 20): OFFSET = (3 - 1) x 20 = 4
*/

