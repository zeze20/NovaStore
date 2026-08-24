-- ============================================================================
-- PROJE ADI    : NovaStore E-Ticaret Veri Yönetim Sistemi
-- DOSYA ADI    : EmreIlksoz_NovaStore_Proje.sql
-- YAZAR        : Emre İlksöz (Kıdemli Veri Tabanı Mimarı / DBA)
-- HEDEF SİSTEM : Microsoft SQL Server (T-SQL 2016+)
-- MİMARİ SEVİYE: Production-Ready (DDL, DML, DQL, View, Index, Backup)
-- ============================================================================

USE master;
GO

-- Varsa eski veri tabanını güvenli şekilde temizle
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'NovaStoreDB')
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

-- ============================================================================
-- BÖLÜM 1: VERİ TABANI VE TABLO TASARIMI (DDL - DATA DEFINITION LANGUAGE)
-- ============================================================================

CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- 1. Tablo: Categories (Kategoriler - Master Tablo)
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) NOT NULL,
    CategoryName VARCHAR(50) NOT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY CLUSTERED (CategoryID)
);
GO

-- 2. Tablo: Products (Ürünler - Bağımlı Tablo)
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) NOT NULL,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    Stock INT NOT NULL CONSTRAINT DF_Products_Stock DEFAULT (0),
    CategoryID INT NOT NULL,
    CONSTRAINT PK_Products PRIMARY KEY CLUSTERED (ProductID),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) 
        REFERENCES Categories(CategoryID) 
        ON UPDATE CASCADE 
        ON DELETE NO ACTION,
    CONSTRAINT CK_Products_Price CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock CHECK (Stock >= 0)
);
GO

-- 3. Tablo: Customers (Müşteriler - Master Tablo)
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) NOT NULL,
    FullName VARCHAR(50) NOT NULL,
    City VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Customers PRIMARY KEY CLUSTERED (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email)
);
GO

-- 4. Tablo: Orders (Siparişler - İlişkili Tablo)
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()),
    TotalAmount DECIMAL(10,2) NOT NULL CONSTRAINT DF_Orders_TotalAmount DEFAULT (0.00),
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE,
    CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0)
);
GO

-- 5. Tablo: OrderDetails (Sipariş Detayları - Junction / Köprü Tablo)
CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) NOT NULL,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    CONSTRAINT PK_OrderDetails PRIMARY KEY CLUSTERED (DetailID),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) 
        REFERENCES Orders(OrderID) 
        ON UPDATE CASCADE 
        ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductID) 
        ON UPDATE CASCADE 
        ON DELETE NO ACTION,
    CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity > 0)
);
GO

-- Non-Clustered Performans İndeksleri (Foreign Key Optimization)
CREATE NONCLUSTERED INDEX IX_Products_CategoryID ON Products(CategoryID);
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID ON Orders(CustomerID);
CREATE NONCLUSTERED INDEX IX_OrderDetails_OrderID ON OrderDetails(OrderID);
CREATE NONCLUSTERED INDEX IX_OrderDetails_ProductID ON OrderDetails(ProductID);
GO

-- ============================================================================
-- BÖLÜM 2: TEST VERİ GİRİŞİ (DML - INSERT İŞLEMLERİ)
-- ============================================================================

BEGIN TRANSACTION;
BEGIN TRY
    -- Görev 1: 5 Adet Kategori Eklenmesi
    INSERT INTO Categories (CategoryName) 
    VALUES 
        ('Elektronik'),
        ('Giyim'),
        ('Kitap'),
        ('Kozmetik'),
        ('Ev ve Yaşam');

    -- Görev 2: 12 Adet Ürün Eklenmesi (Her Kategoriye En Az 2 Ürün)
    INSERT INTO Products (ProductName, Price, Stock, CategoryID) 
    VALUES 
        ('Kablosuz Bluetooth Kulaklık', 1450.00, 15, 1),
        ('Akıllı Saat Pro', 3200.00, 8, 1),
        ('4K Ultra HD Gaming Monitör', 8900.00, 25, 1),
        ('Slim Fit Pamuklu Gömlek', 750.00, 45, 2),
        ('Su Geçirmez Outdoor Mont', 2400.00, 12, 2),
        ('Klasik Deri Ayakkabı', 1850.00, 18, 2),
        ('Veri Tabanı Sistemleri Kitabı', 320.00, 60, 3),
        ('Yapay Zeka ve Makine Öğrenmesi', 450.00, 10, 3),
        ('Nemlendirici Yüz Kremi', 280.00, 35, 4),
        ('Doğal Argan Saç Serumu', 390.00, 5, 4),
        ('Robot Süpürge X10', 11500.00, 6, 5),
        ('Ergonomik Çalışma Sandalyesi', 4200.00, 14, 5);

    -- Görev 3: 6 Adet Müşteri Eklenmesi
    INSERT INTO Customers (FullName, City, Email) 
    VALUES 
        ('Ahmet Yılmaz', 'İstanbul', 'ahmet.yilmaz@novastore.com'),
        ('Zeynep Kaya', 'Ankara', 'zeynep.kaya@novastore.com'),
        ('Mehmet Demir', 'İzmir', 'mehmet.demir@novastore.com'),
        ('Elif Çelik', 'Bursa', 'elif.celik@novastore.com'),
        ('Can Tekin', 'Antalya', 'can.tekin@novastore.com'),
        ('Selin Arslan', 'İstanbul', 'selin.arslan@novastore.com');

    -- Görev 4: Farklı Tarihlerde 9 Adet Sipariş Eklenmesi
    INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) 
    VALUES 
        (1, '2026-07-15 10:30:00', 4650.00), -- Ahmet Yılmaz (Sipariş 1)
        (2, '2026-07-20 14:15:00', 3200.00), -- Zeynep Kaya (Sipariş 2)
        (3, '2026-08-01 09:00:00', 8900.00), -- Mehmet Demir (Sipariş 3)
        (1, '2026-08-05 16:45:00', 2170.00), -- Ahmet Yılmaz (Sipariş 4)
        (4, '2026-08-10 11:20:00', 750.00),  -- Elif Çelik (Sipariş 5)
        (5, '2026-08-14 18:00:00', 11500.00),-- Can Tekin (Sipariş 6)
        (6, '2026-08-18 13:10:00', 670.00),  -- Selin Arslan (Sipariş 7)
        (2, '2026-08-21 15:30:00', 2400.00), -- Zeynep Kaya (Sipariş 8)
        (3, '2026-08-23 17:00:00', 4200.00); -- Mehmet Demir (Sipariş 9)

    -- Sipariş Detaylarının Eklenmesi (OrderDetails)
    INSERT INTO OrderDetails (OrderID, ProductID, Quantity) 
    VALUES 
        (1, 1, 1), -- Sipariş 1: Kulaklık (1450 TL)
        (1, 2, 1), -- Sipariş 1: Akıllı Saat (3200 TL)
        (2, 2, 1), -- Sipariş 2: Akıllı Saat (3200 TL)
        (3, 3, 1), -- Sipariş 3: Monitör (8900 TL)
        (4, 6, 1), -- Sipariş 4: Deri Ayakkabı (1850 TL)
        (4, 7, 1), -- Sipariş 4: Kitap (320 TL)
        (5, 4, 1), -- Sipariş 5: Gömlek (750 TL)
        (6, 11, 1),-- Sipariş 6: Robot Süpürge (11500 TL)
        (7, 9, 1), -- Sipariş 7: Nemlendirici (280 TL)
        (7, 10, 1),-- Sipariş 7: Saç Serumu (390 TL)
        (8, 5, 1), -- Sipariş 8: Outdoor Mont (2400 TL)
        (9, 12, 1);-- Sipariş 9: Çalışma Sandalyesi (4200 TL)

    COMMIT TRANSACTION;
    PRINT '>> [SUCCESS]: DML dummy verileri başarıyla transaksiyonel olarak eklendi.';
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
    DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
    DECLARE @ErrorState INT = ERROR_STATE();
    RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
END CATCH;
GO

-- ============================================================================
-- BÖLÜM 3: SORGULAMA VE ANALİZ RAPORLARI (DQL - DATA QUERY LANGUAGE)
-- ============================================================================

-- Görev 3.1: Temel Listeleme
-- Soru: Stok miktarı 20'den az olan ürünlerin adı ve stok miktarı (Azalan sırada)
SELECT 
    ProductName AS UrunAdi,
    Stock AS StokMiktari
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO

-- Görev 3.2: Veri Birleştirme (INNER JOIN)
-- Soru: Hangi müşteri, hangi tarihte sipariş vermiş? (Müşteri Adı, Şehir, Sipariş Tarihi, Toplam Tutar)
SELECT 
    c.FullName AS MusteriAdi,
    c.City AS Sehir,
    o.OrderDate AS SiparisTarihi,
    o.TotalAmount AS ToplamTutar
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
ORDER BY o.OrderDate DESC;
GO

-- Görev 3.3: Çoklu Birleştirme ve Detay Raporu (5 Tablolu Zincirleme JOIN)
-- Soru: "Ahmet Yılmaz" isimli müşterinin aldığı ürünler, fiyatları ve kategorileri
SELECT 
    c.FullName AS MusteriAdi,
    p.ProductName AS UrunAdi,
    p.Price AS UrunFiyati,
    cat.CategoryName AS KategoriAdi
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID
INNER JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';
GO

-- Görev 3.4: Gruplama ve Aggregate Fonksiyonlar (LEFT JOIN & COUNT)
-- Soru: Hangi kategoride toplam kaç adet ürün var?
SELECT 
    cat.CategoryName AS KategoriAdi,
    COUNT(p.ProductID) AS ToplamUrunSayisi
FROM Categories cat
LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName
ORDER BY ToplamUrunSayisi DESC;
GO

-- Görev 3.5: Ciro Analizi (SUM, GROUP BY, ORDER BY)
-- Soru: Her müşterinin şirkete kazandırdığı toplam ciro (En çok harcama yapandan aza)
SELECT 
    c.FullName AS MusteriAdi,
    c.City AS Sehir,
    ISNULL(SUM(o.TotalAmount), 0.00) AS ToplamCiro
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName, c.City
ORDER BY ToplamCiro DESC;
GO

-- Görev 3.6: Zaman Analizi (DATEDIFF & GETDATE)
-- Soru: Siparişlerin üzerinden bugünün tarihine göre kaç gün geçtiği
SELECT 
    o.OrderID AS SiparisNo,
    c.FullName AS MusteriAdi,
    o.OrderDate AS SiparisTarihi,
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS GecenGunSayisi
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY GecenGunSayisi ASC;
GO

-- ============================================================================
-- BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ (VIEW VE BACKUP)
-- ============================================================================

-- Görev 4.1: View (Görünüm) Oluşturma: vw_SiparisOzet
-- Şema bütünlüğünü korumak adına WITH SCHEMABINDING ile tanımlanmıştır.
IF OBJECT_ID('dbo.vw_SiparisOzet', 'V') IS NOT NULL
    DROP VIEW dbo.vw_SiparisOzet;
GO

CREATE VIEW dbo.vw_SiparisOzet
WITH SCHEMABINDING
AS
SELECT 
    c.FullName AS MusteriAdi,
    o.OrderDate AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity AS Adet
FROM dbo.Customers c
INNER JOIN dbo.Orders o ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN dbo.Products p ON od.ProductID = p.ProductID;
GO

-- View Test Sorgusu
SELECT 
    MusteriAdi,
    SiparisTarihi,
    UrunAdi,
    Adet
FROM dbo.vw_SiparisOzet
ORDER BY SiparisTarihi DESC;
GO

-- Görev 4.2: Veri Tabanı Tam Yedekleme (Full Backup) Scripti
-- NovaStoreDB'nin C:\Yedek klasörüne production parametreleriyle yedeğini alır.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB_Full.bak'
WITH FORMAT,
     INIT,
     NAME = 'NovaStoreDB-Full Database Backup',
     SKIP,
     NOREWIND,
     NOUNLOAD,
     STATS = 10;
GO
