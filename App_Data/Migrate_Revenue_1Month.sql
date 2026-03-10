-- =============================================
-- Script: Lùi NgayDat của đơn hàng đã hoàn thành về 1 tháng trước
-- Mục đích: Để test hiển thị doanh thu theo tháng trên Admin Dashboard
-- =============================================

-- Xem trước đơn hàng sẽ bị thay đổi
SELECT MaDH, NgayDat, TongTien, TrangThai,
       DATEADD(MONTH, -1, NgayDat) AS NgayDat_Moi
FROM DonHang
WHERE TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành');

-- Thực hiện lùi NgayDat về 1 tháng trước
UPDATE DonHang
SET NgayDat = DATEADD(MONTH, -1, NgayDat)
WHERE TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành');

-- Kiểm tra kết quả
SELECT MaDH, NgayDat, TongTien, TrangThai FROM DonHang
WHERE TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành');
