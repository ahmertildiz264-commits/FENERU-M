-- Fenerium Magazasi Veritabani
-- VTYS Final Projesi
-- 8 tablo, hepsi birbiriyle iliskili

CREATE DATABASE FeneriumDB;
GO

USE FeneriumDB;
GO

-- 1) Kategoriler
CREATE TABLE Kategoriler (
    KategoriID INT IDENTITY(1,1) PRIMARY KEY,
    KategoriAdi NVARCHAR(50) NOT NULL,
    Aciklama NVARCHAR(200) NULL
);
GO

-- 2) Tedarikciler
CREATE TABLE Tedarikciler (
    TedarikciID INT IDENTITY(1,1) PRIMARY KEY,
    FirmaAdi NVARCHAR(100) NOT NULL,
    YetkiliKisi NVARCHAR(80) NULL,
    Telefon NVARCHAR(20) NULL
);
GO

-- 3) Urunler
CREATE TABLE Urunler (
    UrunID INT IDENTITY(1,1) PRIMARY KEY,
    KategoriID INT NOT NULL,
    TedarikciID INT NOT NULL,
    UrunAdi NVARCHAR(100) NOT NULL,
    Beden NVARCHAR(10) NULL,
    Fiyat DECIMAL(10,2) NOT NULL,
    StokAdet INT NOT NULL DEFAULT 0,
    AktifMi BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Urunler_Kategoriler FOREIGN KEY (KategoriID)
        REFERENCES Kategoriler(KategoriID),
    CONSTRAINT FK_Urunler_Tedarikciler FOREIGN KEY (TedarikciID)
        REFERENCES Tedarikciler(TedarikciID)
);
GO

-- 4) Musteriler
CREATE TABLE Musteriler (
    MusteriID INT IDENTITY(1,1) PRIMARY KEY,
    AdSoyad NVARCHAR(80) NOT NULL,
    Telefon NVARCHAR(20) NULL,
    Email NVARCHAR(80) NULL,
    KayitTarihi DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- 5) Personeller (siparisi alan calisan)
CREATE TABLE Personeller (
    PersonelID INT IDENTITY(1,1) PRIMARY KEY,
    AdSoyad NVARCHAR(80) NOT NULL,
    Gorev NVARCHAR(50) NULL,
    Telefon NVARCHAR(20) NULL
);
GO

-- 6) Siparisler
CREATE TABLE Siparisler (
    SiparisID INT IDENTITY(1,1) PRIMARY KEY,
    MusteriID INT NOT NULL,
    PersonelID INT NOT NULL,
    SiparisTarihi DATETIME NOT NULL DEFAULT GETDATE(),
    ToplamTutar DECIMAL(10,2) NOT NULL DEFAULT 0,
    Durum NVARCHAR(20) NOT NULL DEFAULT 'Hazirlaniyor',
    CONSTRAINT FK_Siparisler_Musteriler FOREIGN KEY (MusteriID)
        REFERENCES Musteriler(MusteriID),
    CONSTRAINT FK_Siparisler_Personeller FOREIGN KEY (PersonelID)
        REFERENCES Personeller(PersonelID)
);
GO

-- 7) SiparisDetay
CREATE TABLE SiparisDetay (
    DetayID INT IDENTITY(1,1) PRIMARY KEY,
    SiparisID INT NOT NULL,
    UrunID INT NOT NULL,
    Adet INT NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_SiparisDetay_Siparisler FOREIGN KEY (SiparisID)
        REFERENCES Siparisler(SiparisID),
    CONSTRAINT FK_SiparisDetay_Urunler FOREIGN KEY (UrunID)
        REFERENCES Urunler(UrunID)
);
GO

-- 8) Odemeler (siparise ait odeme kaydi)
CREATE TABLE Odemeler (
    OdemeID INT IDENTITY(1,1) PRIMARY KEY,
    SiparisID INT NOT NULL,
    OdemeTarihi DATETIME NOT NULL DEFAULT GETDATE(),
    OdemeYontemi NVARCHAR(30) NOT NULL, -- Nakit / Kredi Karti / Havale
    Tutar DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Odemeler_Siparisler FOREIGN KEY (SiparisID)
        REFERENCES Siparisler(SiparisID)
);
GO

-- 9) ImzaGunleri (futbolcu imza etkinlikleri)
CREATE TABLE ImzaGunleri (
    ImzaID INT IDENTITY(1,1) PRIMARY KEY,
    KategoriID INT NOT NULL,
    OyuncuAdi NVARCHAR(80) NOT NULL,
    EtkinlikTarihi DATE NOT NULL,
    Aciklama NVARCHAR(200) NULL,
    CONSTRAINT FK_ImzaGunleri_Kategoriler FOREIGN KEY (KategoriID)
        REFERENCES Kategoriler(KategoriID)
);
GO
