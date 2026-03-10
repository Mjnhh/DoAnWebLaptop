-- =====================================================
-- SOMEE MIGRATION SCRIPT - WebBanLaptopDB
-- Chạy script này trên Somee SQL Server (không xóa dữ liệu)
-- =====================================================

USE WebBanLaptopDB;
GO

-- 1. Thêm cột PhuongThucTT vào DonHang (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.DonHang') AND name = 'PhuongThucTT')
BEGIN
    ALTER TABLE dbo.DonHang ADD PhuongThucTT NVARCHAR(50) NULL DEFAULT(N'COD');
    PRINT 'Added PhuongThucTT to DonHang';
END
GO

-- 2. Thêm cột MaGiaoDichVNPay vào DonHang (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.DonHang') AND name = 'MaGiaoDichVNPay')
BEGIN
    ALTER TABLE dbo.DonHang ADD MaGiaoDichVNPay NVARCHAR(100) NULL;
    PRINT 'Added MaGiaoDichVNPay to DonHang';
END
GO

-- 3. Tạo bảng Notifications (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID('dbo.Notifications') AND type = 'U')
BEGIN
    CREATE TABLE dbo.Notifications
    (
        NotifId   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        UserId    INT NOT NULL,
        Title     NVARCHAR(200) NOT NULL,
        Message   NVARCHAR(500) NULL,
        CreatedAt DATETIME NOT NULL DEFAULT(GETDATE()),
        IsRead    BIT NOT NULL DEFAULT(0),
        CONSTRAINT FK_Notifications_KhachHang FOREIGN KEY (UserId) REFERENCES dbo.KhachHang(MaKH)
    );
    PRINT 'Created Notifications table';
END
GO

-- 4. Thêm CHECK constraint Gia > 0 (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Laptop_Gia')
BEGIN
    ALTER TABLE dbo.Laptop ADD CONSTRAINT CK_Laptop_Gia CHECK (Gia > 0);
    PRINT 'Added CK_Laptop_Gia';
END
GO

-- 5. Thêm CHECK constraint SoLuongTon >= 0 (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Laptop_SoLuongTon')
BEGIN
    ALTER TABLE dbo.Laptop ADD CONSTRAINT CK_Laptop_SoLuongTon CHECK (SoLuongTon >= 0);
    PRINT 'Added CK_Laptop_SoLuongTon';
END
GO

-- 6. Tạo indexes (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Laptop_MaLoai' AND object_id = OBJECT_ID('dbo.Laptop'))
    CREATE INDEX IX_Laptop_MaLoai ON dbo.Laptop(MaLoai);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Laptop_TrangThai' AND object_id = OBJECT_ID('dbo.Laptop'))
    CREATE INDEX IX_Laptop_TrangThai ON dbo.Laptop(TrangThai) INCLUDE (TenLaptop, Hang, Gia);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DonHang_MaKH' AND object_id = OBJECT_ID('dbo.DonHang'))
    CREATE INDEX IX_DonHang_MaKH ON dbo.DonHang(MaKH);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DonHang_TrangThai' AND object_id = OBJECT_ID('dbo.DonHang'))
    CREATE INDEX IX_DonHang_TrangThai ON dbo.DonHang(TrangThai);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CTDonHang_MaLaptop' AND object_id = OBJECT_ID('dbo.CTDonHang'))
    CREATE INDEX IX_CTDonHang_MaLaptop ON dbo.CTDonHang(MaLaptop);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Notifications_UserId' AND object_id = OBJECT_ID('dbo.Notifications'))
    CREATE INDEX IX_Notifications_UserId ON dbo.Notifications(UserId, IsRead);
GO

-- 7. Cập nhật mật khẩu admin sang SHA256 (admin123)
--    SHA256("admin123") = 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9
UPDATE dbo.AdminUsers
SET MatKhau = N'240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9'
WHERE Username = N'admin'
  AND LEN(MatKhau) <> 64;  -- chỉ update nếu chưa là hash 64 ký tự
GO

-- 8. Cập nhật mật khẩu khách hàng mẫu sang SHA256("123")
--    SHA256("123") = a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3
UPDATE dbo.KhachHang
SET MatKhau = N'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3'
WHERE LEN(MatKhau) <> 64;
GO

PRINT N'Migration completed successfully.';
