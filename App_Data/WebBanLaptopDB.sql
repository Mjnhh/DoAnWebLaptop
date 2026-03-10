SET NOCOUNT ON;
GO

USE master;
GO

IF DB_ID(N'WebBanLaptopDB') IS NOT NULL
BEGIN
    ALTER DATABASE WebBanLaptopDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE WebBanLaptopDB;
END
GO

CREATE DATABASE WebBanLaptopDB;
GO

USE WebBanLaptopDB;
GO

-- Drop tables (safe order)
IF OBJECT_ID(N'dbo.Notifications', N'U') IS NOT NULL DROP TABLE dbo.Notifications;
IF OBJECT_ID(N'dbo.CTDonHang', N'U') IS NOT NULL DROP TABLE dbo.CTDonHang;
IF OBJECT_ID(N'dbo.DonHang', N'U') IS NOT NULL DROP TABLE dbo.DonHang;
IF OBJECT_ID(N'dbo.Laptop', N'U') IS NOT NULL DROP TABLE dbo.Laptop;
IF OBJECT_ID(N'dbo.LoaiLaptop', N'U') IS NOT NULL DROP TABLE dbo.LoaiLaptop;
IF OBJECT_ID(N'dbo.KhachHang', N'U') IS NOT NULL DROP TABLE dbo.KhachHang;
IF OBJECT_ID(N'dbo.AdminUsers', N'U') IS NOT NULL DROP TABLE dbo.AdminUsers;
GO

CREATE TABLE dbo.LoaiLaptop
(
    MaLoai INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenLoai NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(500) NULL,
    TrangThai BIT NOT NULL CONSTRAINT DF_LoaiLaptop_TrangThai DEFAULT(1)
);
GO

CREATE TABLE dbo.Laptop
(
    MaLaptop INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaLoai INT NOT NULL,

    TenLaptop NVARCHAR(200) NOT NULL,
    Hang NVARCHAR(50) NOT NULL,
    CPU NVARCHAR(100) NULL,
    RAM NVARCHAR(50) NULL,
    SSD NVARCHAR(50) NULL,
    GPU NVARCHAR(100) NULL,
    ManHinh NVARCHAR(100) NULL,
    TrongLuongKg DECIMAL(4,2) NULL,
    BaoHanhThang INT NOT NULL CONSTRAINT DF_Laptop_BaoHanhThang DEFAULT(12),

    Gia DECIMAL(18,0) NOT NULL CONSTRAINT CK_Laptop_Gia CHECK (Gia > 0),
    SoLuongTon INT NOT NULL CONSTRAINT DF_Laptop_SoLuongTon DEFAULT(0) CONSTRAINT CK_Laptop_SoLuongTon CHECK (SoLuongTon >= 0),
    ImageUrl NVARCHAR(500) NULL,
    MoTa NVARCHAR(MAX) NULL,

    NgayTao DATETIME NOT NULL CONSTRAINT DF_Laptop_NgayTao DEFAULT(GETDATE()),
    TrangThai BIT NOT NULL CONSTRAINT DF_Laptop_TrangThai DEFAULT(1),

    CONSTRAINT FK_Laptop_LoaiLaptop FOREIGN KEY (MaLoai) REFERENCES dbo.LoaiLaptop(MaLoai)
);
GO

CREATE TABLE dbo.KhachHang
(
    MaKH INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenDN NVARCHAR(50) NOT NULL,
    MatKhau NVARCHAR(100) NOT NULL,

    HoTen NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NULL,
    DienThoai NVARCHAR(20) NULL,
    DiaChi NVARCHAR(200) NULL,

    NgayDangKy DATETIME NOT NULL CONSTRAINT DF_KhachHang_NgayDangKy DEFAULT(GETDATE()),
    TrangThai BIT NOT NULL CONSTRAINT DF_KhachHang_TrangThai DEFAULT(1),

    CONSTRAINT UQ_KhachHang_TenDN UNIQUE (TenDN)
);
GO

CREATE TABLE dbo.DonHang
(
    MaDH INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaKH INT NOT NULL,

    NgayDat DATETIME NOT NULL CONSTRAINT DF_DonHang_NgayDat DEFAULT(GETDATE()),
    NgayGiaoDuKien DATE NULL,

    NguoiNhan NVARCHAR(100) NOT NULL,
    DienThoaiNhan NVARCHAR(20) NOT NULL,
    DiaChiGiao NVARCHAR(200) NOT NULL,
    GhiChu NVARCHAR(500) NULL,

    TongTien DECIMAL(18,0) NOT NULL CONSTRAINT DF_DonHang_TongTien DEFAULT(0),
    TrangThai NVARCHAR(30) NOT NULL CONSTRAINT DF_DonHang_TrangThai DEFAULT(N'Mới'),
    PhuongThucTT NVARCHAR(50) NULL CONSTRAINT DF_DonHang_PhuongThucTT DEFAULT(N'COD'),
    MaGiaoDichVNPay NVARCHAR(100) NULL,

    CONSTRAINT FK_DonHang_KhachHang FOREIGN KEY (MaKH) REFERENCES dbo.KhachHang(MaKH)
);
GO

CREATE TABLE dbo.CTDonHang
(
    MaDH INT NOT NULL,
    MaLaptop INT NOT NULL,

    SoLuong INT NOT NULL,
    DonGia DECIMAL(18,0) NOT NULL,

    CONSTRAINT PK_CTDonHang PRIMARY KEY (MaDH, MaLaptop),
    CONSTRAINT FK_CTDonHang_DonHang FOREIGN KEY (MaDH) REFERENCES dbo.DonHang(MaDH),
    CONSTRAINT FK_CTDonHang_Laptop FOREIGN KEY (MaLaptop) REFERENCES dbo.Laptop(MaLaptop)
);
GO

CREATE TABLE dbo.AdminUsers
(
    AdminId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL,
    MatKhau NVARCHAR(100) NOT NULL,
    HoTen NVARCHAR(100) NULL,
    TrangThai BIT NOT NULL CONSTRAINT DF_AdminUsers_TrangThai DEFAULT(1),

    CONSTRAINT UQ_AdminUsers_Username UNIQUE (Username)
);
GO

CREATE TABLE dbo.Notifications
(
    NotifId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UserId INT NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    Message NVARCHAR(500) NULL,
    CreatedAt DATETIME NOT NULL CONSTRAINT DF_Notifications_CreatedAt DEFAULT(GETDATE()),
    IsRead BIT NOT NULL CONSTRAINT DF_Notifications_IsRead DEFAULT(0),

    CONSTRAINT FK_Notifications_KhachHang FOREIGN KEY (UserId) REFERENCES dbo.KhachHang(MaKH)
);
GO

-- Indexes for query performance
CREATE INDEX IX_Laptop_MaLoai ON dbo.Laptop(MaLoai);
CREATE INDEX IX_Laptop_TrangThai ON dbo.Laptop(TrangThai) INCLUDE (TenLaptop, Hang, Gia);
CREATE INDEX IX_DonHang_MaKH ON dbo.DonHang(MaKH);
CREATE INDEX IX_DonHang_TrangThai ON dbo.DonHang(TrangThai);
CREATE INDEX IX_CTDonHang_MaLaptop ON dbo.CTDonHang(MaLaptop);
CREATE INDEX IX_Notifications_UserId ON dbo.Notifications(UserId, IsRead);
GO

-- Seed categories
INSERT INTO dbo.LoaiLaptop (TenLoai, MoTa)
VALUES
(N'Văn phòng', N'Mỏng nhẹ, pin tốt, ổn định cho học tập & công việc.'),
(N'Gaming', N'Hiệu năng cao, GPU rời, tản nhiệt tốt.'),
(N'Đồ họa', N'Màn đẹp, cấu hình mạnh, ưu tiên RAM/SSD và GPU.'),
(N'Sinh viên', N'Giá tốt, bền bỉ, phù hợp nhu cầu cơ bản.');
GO

-- Seed products (>= 20)
INSERT INTO dbo.Laptop
(
    MaLoai, TenLaptop, Hang, CPU, RAM, SSD, GPU, ManHinh, TrongLuongKg, BaoHanhThang,
    Gia, SoLuongTon, ImageUrl, MoTa
)
VALUES
(1, N'Dell Inspiron 15 3530', N'Dell', N'Intel Core i5-1335U', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'15.6" FHD', 1.65, 12, 17990000, 20, N'dell-inspiron-15-3530.jpg', N'Laptop văn phòng bền bỉ, phù hợp học tập và làm việc.'),
(1, N'HP Pavilion 14', N'HP', N'Intel Core i5-1235U', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'14" FHD', 1.41, 12, 18990000, 15, N'hp-pavilion-14.jpg', N'Thiết kế gọn nhẹ, màn 14 inch tiện di chuyển.'),
(1, N'Lenovo ThinkPad E14 Gen 5', N'Lenovo', N'Intel Core i5-13420H', N'16GB', N'512GB SSD', N'Intel UHD', N'14" FHD', 1.52, 12, 20990000, 12, N'lenovo-thinkpad-e14-gen5.jpg', N'ThinkPad nổi tiếng bền, bàn phím tốt.'),
(1, N'ASUS Zenbook 14 OLED', N'ASUS', N'Intel Core i5-1340P', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'14" 2.8K OLED', 1.39, 12, 25990000, 10, N'asus-zenbook-14-oled.jpg', N'Màn OLED đẹp, mỏng nhẹ cao cấp.'),
(4, N'Acer Aspire 5', N'Acer', N'Intel Core i5-12450H', N'8GB', N'512GB SSD', N'Intel UHD', N'15.6" FHD', 1.76, 12, 14990000, 25, N'acer-aspire-5.jpg', N'Giá tốt cho sinh viên, nâng cấp dễ.'),
(4, N'ASUS VivoBook 15', N'ASUS', N'Intel Core i5-1235U', N'8GB', N'512GB SSD', N'Intel Iris Xe', N'15.6" FHD', 1.70, 12, 15990000, 18, N'asus-vivobook-15.jpg', N'Laptop phổ thông cân bằng hiệu năng.'),
(4, N'HP 15s', N'HP', N'Intel Core i3-1215U', N'8GB', N'256GB SSD', N'Intel UHD', N'15.6" FHD', 1.69, 12, 11990000, 30, N'hp-15s.jpg', N'Cơ bản cho học online, văn phòng nhẹ.'),
(4, N'Lenovo IdeaPad 3', N'Lenovo', N'Ryzen 5 5500U', N'8GB', N'512GB SSD', N'Radeon Graphics', N'15.6" FHD', 1.65, 12, 12990000, 20, N'lenovo-ideapad-3.jpg', N'Hiệu năng tốt trong tầm giá.'),

(2, N'ASUS TUF Gaming F15', N'ASUS', N'Intel Core i7-12700H', N'16GB', N'1TB SSD', N'RTX 4060 8GB', N'15.6" FHD 144Hz', 2.20, 24, 29990000, 10, N'asus-tuf-gaming-f15.jpg', N'Gaming ổn định, tản nhiệt tốt.'),
(2, N'Acer Nitro 5', N'Acer', N'Intel Core i5-12500H', N'16GB', N'512GB SSD', N'RTX 4050 6GB', N'15.6" FHD 144Hz', 2.30, 24, 23990000, 12, N'acer-nitro-5.jpg', N'Laptop gaming phổ thông cấu hình mạnh.'),
(2, N'Lenovo LOQ 15', N'Lenovo', N'Intel Core i7-13620H', N'16GB', N'512GB SSD', N'RTX 4060 8GB', N'15.6" FHD 144Hz', 2.40, 24, 28990000, 8, N'lenovo-loq-15.jpg', N'Khung máy cứng cáp, hiệu năng gaming cao.'),
(2, N'HP Victus 16', N'HP', N'Intel Core i5-13500H', N'16GB', N'512GB SSD', N'RTX 4050 6GB', N'16.1" FHD 144Hz', 2.46, 24, 25990000, 9, N'hp-victus-16.jpg', N'Gaming màn lớn, hiệu năng tốt.'),
(2, N'Dell G15', N'Dell', N'Intel Core i7-13650HX', N'16GB', N'1TB SSD', N'RTX 4060 8GB', N'15.6" FHD 165Hz', 2.65, 24, 31990000, 7, N'dell-g15.jpg', N'Hiệu năng cao, phù hợp game và đồ họa.'),

(3, N'ASUS ProArt Studiobook', N'ASUS', N'Intel Core i7-13700H', N'32GB', N'1TB SSD', N'RTX 4060 8GB', N'16" 3.2K OLED', 2.00, 24, 45990000, 4, N'asus-proart-studiobook.jpg', N'Chuyên đồ họa: màn chuẩn màu, cấu hình mạnh.'),
(3, N'Lenovo ThinkBook 16p', N'Lenovo', N'Ryzen 7 6800H', N'32GB', N'1TB SSD', N'RTX 3060', N'16" 2.5K', 1.99, 24, 38990000, 5, N'lenovo-thinkbook-16p.jpg', N'Hiệu năng mạnh cho content creator.'),
(3, N'Dell XPS 15', N'Dell', N'Intel Core i7-12700H', N'32GB', N'1TB SSD', N'RTX 3050 Ti', N'15.6" 3.5K OLED', 1.96, 24, 55990000, 3, N'dell-xps-15.jpg', N'Dòng cao cấp, màn đẹp, hoàn thiện tốt.'),
(3, N'HP Envy 16', N'HP', N'Intel Core i7-13700H', N'32GB', N'1TB SSD', N'RTX 4060 8GB', N'16" 2.8K', 2.30, 24, 49990000, 3, N'hp-envy-16.jpg', N'Phù hợp thiết kế, dựng video.'),

(1, N'Microsoft Surface Laptop 5', N'Microsoft', N'Intel Core i5-1235U', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'13.5" PixelSense', 1.29, 12, 33990000, 6, N'microsoft-surface-laptop-5.jpg', N'Mỏng nhẹ premium, bàn phím và trackpad tốt.'),
(1, N'LG Gram 14', N'LG', N'Intel Core i5-1340P', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'14" WUXGA', 0.99, 12, 32990000, 6, N'lg-gram-14.jpg', N'Cực nhẹ, pin tốt, rất tiện mang đi.'),
(4, N'ASUS VivoBook Go 14', N'ASUS', N'Ryzen 3 7320U', N'8GB', N'256GB SSD', N'Radeon Graphics', N'14" FHD', 1.38, 12, 10990000, 25, N'asus-vivobook-go-14.jpg', N'Phù hợp sinh viên, gọn nhẹ.'),
(2, N'MSI Katana 15', N'MSI', N'Intel Core i7-13620H', N'16GB', N'1TB SSD', N'RTX 4060 8GB', N'15.6" FHD 144Hz', 2.25, 24, 30990000, 6, N'msi-katana-15.jpg', N'Gaming mạnh mẽ, thiết kế hầm hố.'),
(2, N'Gigabyte G5', N'Gigabyte', N'Intel Core i5-12500H', N'16GB', N'512GB SSD', N'RTX 4050 6GB', N'15.6" FHD 144Hz', 2.10, 24, 22990000, 10, N'gigabyte-g5.jpg', N'Giá/hiệu năng tốt trong phân khúc gaming.'),
(1, N'Lenovo Yoga Slim 7', N'Lenovo', N'Intel Core i5-1340P', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'14" 2.8K', 1.34, 12, 27990000, 8, N'lenovo-yoga-slim-7.jpg', N'Ultrabook mỏng nhẹ, màn đẹp.'),
(3, N'Acer Swift X', N'Acer', N'Ryzen 7 5800U', N'16GB', N'1TB SSD', N'RTX 3050', N'14" FHD', 1.39, 12, 24990000, 9, N'acer-swift-x.jpg', N'Nhẹ nhưng có GPU rời cho đồ họa cơ bản.'),
(4, N'Dell Vostro 15', N'Dell', N'Intel Core i5-1235U', N'8GB', N'512GB SSD', N'Intel Iris Xe', N'15.6" FHD', 1.75, 12, 13990000, 18, N'dell-vostro-15.jpg', N'Phù hợp văn phòng và sinh viên.'),
(1, N'HP ProBook 440 G10', N'HP', N'Intel Core i5-1335U', N'16GB', N'512GB SSD', N'Intel Iris Xe', N'14" FHD', 1.38, 12, 22990000, 10, N'hp-probook-440-g10.jpg', N'Dòng business, bền bỉ, ổn định.'),
(3, N'Lenovo Legion Slim 5 (Creator)', N'Lenovo', N'Ryzen 7 7840HS', N'32GB', N'1TB SSD', N'RTX 4060 8GB', N'16" 2.5K 165Hz', 2.20, 24, 42990000, 4, N'lenovo-legion-slim-5-creator.jpg', N'Mạnh cho đồ họa/dựng phim và chơi game.');
GO

-- Seed customers (>= 3)
INSERT INTO dbo.KhachHang (TenDN, MatKhau, HoTen, Email, DienThoai, DiaChi)
VALUES
(N'khanh', N'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', N'Khánh Nguyễn', N'khanh@gmail.com', N'0901000001', N'Q.1, TP.HCM'),
(N'linh', N'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', N'Linh Trần', N'linh@gmail.com', N'0901000002', N'Q.3, TP.HCM'),
(N'nam', N'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', N'Nam Phạm', N'nam@gmail.com', N'0901000003', N'Thủ Đức, TP.HCM');
GO

-- Seed admin (>= 1)
INSERT INTO dbo.AdminUsers (Username, MatKhau, HoTen)
VALUES
(N'admin', N'240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', N'Administrator');
GO

PRINT N'✅ Done. Database WebBanLaptopDB is ready.';


