/* =========================================================================
   BÀI TẬP: PHÂN TÍCH THẢM HỌA "BLACK FRIDAY"
   -------------------------------------------------------------------------
   Mục tiêu: Xử lý dữ liệu rác (NULL) và bảo vệ logic truy vấn.
   ========================================================================= */

-- 1. KHÁM NGHIỆM TỬ THI (BOOLEAN LOGIC):
/* 
   Tại sao biểu thức NOT IN (1, 2, NULL) lại bị MySQL đánh giá là UNKNOWN?
   
   - Bản chất: Phép toán "id NOT IN (1, 2, NULL)" được phân rã thành:
     NOT (id = 1 OR id = 2 OR id = NULL).
     
   - Logic của NULL: Trong SQL, mọi phép so sánh với NULL đều trả về UNKNOWN[cite: 1].
     Dù id có bằng 1, 2 hay bất kỳ giá trị nào khác, kết quả của vế trong ngoặc 
     luôn là (TRUE OR UNKNOWN) = TRUE hoặc (FALSE OR UNKNOWN) = UNKNOWN[cite: 1].
     
   - Kết quả cuối cùng: Phủ định của TRUE là FALSE, phủ định của UNKNOWN vẫn là UNKNOWN[cite: 1].
     Vì mệnh đề WHERE chỉ giữ lại các dòng có kết quả là TRUE, nên khi tập hợp 
     có chứa NULL, toàn bộ truy vấn bên ngoài sẽ sụp đổ và trả về 0 dòng[cite: 1].
*/

-- 2. GIẢI PHÁP KIẾN TRÚC:
/*
   - Để "sống sót" qua các đợt rác dữ liệu NULL, ta cần vá mệnh đề 
     "WHERE course_id IS NOT NULL" vào trong Subquery nếu dùng NOT IN[cite: 1].
   - Tuy nhiên, giải pháp tối ưu nhất là chuyển sang dùng NOT EXISTS để 
     tránh hoàn toàn các rắc rối về logic ba trị của NULL[cite: 1].
*/

-- 3. THỰC THI (IMPLEMENTATION):

-- Phương án sử dụng NOT EXISTS (An toàn tuyệt đối và khuyến khích sử dụng)
SELECT 
    c.*
FROM 
    Courses c
WHERE NOT EXISTS (
    SELECT 1 
    FROM Enrollments e 
    WHERE e.course_id = c.id
);

-- Ghi chú: Kỹ thuật này giúp Marketing lấy đúng danh sách khóa học ế để chạy Sale 0 đồng,
-- ngay cả khi bảng Enrollments có dữ liệu rác bị NULL[cite: 1].