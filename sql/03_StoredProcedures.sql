USE FeneriumDB;
GO

-- =========================
-- KATEGORILER CRUD
-- =========================
CREATE PROCEDURE sp_KategoriEkle
    @KategoriAdi NVARCHAR(50),
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Kategoriler (KategoriAdi, Aciklama)
    VALUES (@KategoriAdi, @Aciklama);
END
GO

CREATE PROCEDURE sp_KategoriListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT KategoriID, KategoriAdi, Aciklama FROM Kategoriler ORDER BY KategoriID DESC;
END
GO

CREATE PROCEDURE sp_KategoriGuncelle
    @KategoriID INT,
    @KategoriAdi NVARCHAR(50),
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Kategoriler SET KategoriAdi = @KategoriAdi, Aciklama = @Aciklama WHERE KategoriID = @KategoriID;
END
GO

CREATE PROCEDURE sp_KategoriSil
    @KategoriID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Kategoriler WHERE KategoriID = @KategoriID;
END
GO

-- =========================
-- TEDARIKCILER CRUD
-- =========================
CREATE PROCEDURE sp_TedarikciEkle
    @FirmaAdi NVARCHAR(100),
    @YetkiliKisi NVARCHAR(80) = NULL,
    @Telefon NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Tedarikciler (FirmaAdi, YetkiliKisi, Telefon)
    VALUES (@FirmaAdi, @YetkiliKisi, @Telefon);
END
GO

CREATE PROCEDURE sp_TedarikciListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TedarikciID, FirmaAdi, YetkiliKisi, Telefon FROM Tedarikciler ORDER BY TedarikciID DESC;
END
GO

CREATE PROCEDURE sp_TedarikciGuncelle
    @TedarikciID INT,
    @FirmaAdi NVARCHAR(100),
    @YetkiliKisi NVARCHAR(80) = NULL,
    @Telefon NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Tedarikciler
    SET FirmaAdi = @FirmaAdi, YetkiliKisi = @YetkiliKisi, Telefon = @Telefon
    WHERE TedarikciID = @TedarikciID;
END
GO

CREATE PROCEDURE sp_TedarikciSil
    @TedarikciID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Tedarikciler WHERE TedarikciID = @TedarikciID;
END
GO

-- =========================
-- URUNLER CRUD
-- =========================
CREATE PROCEDURE sp_UrunEkle
    @KategoriID INT,
    @TedarikciID INT,
    @UrunAdi NVARCHAR(100),
    @Beden NVARCHAR(10) = NULL,
    @Fiyat DECIMAL(10,2),
    @StokAdet INT,
    @AktifMi BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Beden, Fiyat, StokAdet, AktifMi)
    VALUES (@KategoriID, @TedarikciID, @UrunAdi, @Beden, @Fiyat, @StokAdet, @AktifMi);
END
GO

CREATE PROCEDURE sp_UrunListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UrunID, u.KategoriID, k.KategoriAdi, u.TedarikciID, t.FirmaAdi AS Tedarikci,
           u.UrunAdi, u.Beden, u.Fiyat, u.StokAdet, u.AktifMi
    FROM Urunler u
    INNER JOIN Kategoriler k ON k.KategoriID = u.KategoriID
    INNER JOIN Tedarikciler t ON t.TedarikciID = u.TedarikciID
    ORDER BY u.UrunID DESC;
END
GO

CREATE PROCEDURE sp_UrunGuncelle
    @UrunID INT,
    @KategoriID INT,
    @TedarikciID INT,
    @UrunAdi NVARCHAR(100),
    @Beden NVARCHAR(10) = NULL,
    @Fiyat DECIMAL(10,2),
    @StokAdet INT,
    @AktifMi BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Urunler
    SET KategoriID = @KategoriID,
        TedarikciID = @TedarikciID,
        UrunAdi = @UrunAdi,
        Beden = @Beden,
        Fiyat = @Fiyat,
        StokAdet = @StokAdet,
        AktifMi = @AktifMi
    WHERE UrunID = @UrunID;
END
GO

CREATE PROCEDURE sp_UrunSil
    @UrunID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Urunler WHERE UrunID = @UrunID;
END
GO

-- =========================
-- MUSTERILER CRUD
-- =========================
CREATE PROCEDURE sp_MusteriEkle
    @AdSoyad NVARCHAR(80),
    @Telefon NVARCHAR(20) = NULL,
    @Email NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Musteriler (AdSoyad, Telefon, Email)
    VALUES (@AdSoyad, @Telefon, @Email);
END
GO

CREATE PROCEDURE sp_MusteriListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MusteriID, AdSoyad, Telefon, Email, KayitTarihi FROM Musteriler ORDER BY MusteriID DESC;
END
GO

CREATE PROCEDURE sp_MusteriGuncelle
    @MusteriID INT,
    @AdSoyad NVARCHAR(80),
    @Telefon NVARCHAR(20) = NULL,
    @Email NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Musteriler SET AdSoyad = @AdSoyad, Telefon = @Telefon, Email = @Email WHERE MusteriID = @MusteriID;
END
GO

CREATE PROCEDURE sp_MusteriSil
    @MusteriID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Musteriler WHERE MusteriID = @MusteriID;
END
GO

-- =========================
-- PERSONELLER CRUD
-- =========================
CREATE PROCEDURE sp_PersonelEkle
    @AdSoyad NVARCHAR(80),
    @Gorev NVARCHAR(50) = NULL,
    @Telefon NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Personeller (AdSoyad, Gorev, Telefon)
    VALUES (@AdSoyad, @Gorev, @Telefon);
END
GO

CREATE PROCEDURE sp_PersonelListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PersonelID, AdSoyad, Gorev, Telefon FROM Personeller ORDER BY PersonelID DESC;
END
GO

CREATE PROCEDURE sp_PersonelGuncelle
    @PersonelID INT,
    @AdSoyad NVARCHAR(80),
    @Gorev NVARCHAR(50) = NULL,
    @Telefon NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Personeller SET AdSoyad = @AdSoyad, Gorev = @Gorev, Telefon = @Telefon WHERE PersonelID = @PersonelID;
END
GO

CREATE PROCEDURE sp_PersonelSil
    @PersonelID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Personeller WHERE PersonelID = @PersonelID;
END
GO

-- =========================
-- SIPARISLER CRUD
-- =========================
CREATE PROCEDURE sp_SiparisEkle
    @MusteriID INT,
    @PersonelID INT,
    @Durum NVARCHAR(20) = 'Hazirlaniyor'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Siparisler (MusteriID, PersonelID, Durum, ToplamTutar)
    VALUES (@MusteriID, @PersonelID, @Durum, 0);

    SELECT SCOPE_IDENTITY() AS YeniSiparisID;
END
GO

CREATE PROCEDURE sp_SiparisListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SiparisID, s.MusteriID, m.AdSoyad AS Musteri,
           s.PersonelID, p.AdSoyad AS Personel,
           s.SiparisTarihi, s.ToplamTutar, s.Durum
    FROM Siparisler s
    INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
    INNER JOIN Personeller p ON p.PersonelID = s.PersonelID
    ORDER BY s.SiparisID DESC;
END
GO

CREATE PROCEDURE sp_SiparisGuncelle
    @SiparisID INT,
    @MusteriID INT,
    @PersonelID INT,
    @Durum NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Siparisler
    SET MusteriID = @MusteriID, PersonelID = @PersonelID, Durum = @Durum
    WHERE SiparisID = @SiparisID;
END
GO

CREATE PROCEDURE sp_SiparisSil
    @SiparisID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Odemeler WHERE SiparisID = @SiparisID;
    DELETE FROM SiparisDetay WHERE SiparisID = @SiparisID;
    DELETE FROM Siparisler WHERE SiparisID = @SiparisID;
END
GO

-- =========================
-- SIPARIS DETAY CRUD
-- =========================
CREATE PROCEDURE sp_SiparisDetayEkle
    @SiparisID INT,
    @UrunID INT,
    @Adet INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Fiyat DECIMAL(10,2);
    SELECT @Fiyat = Fiyat FROM Urunler WHERE UrunID = @UrunID;

    INSERT INTO SiparisDetay (SiparisID, UrunID, Adet, BirimFiyat)
    VALUES (@SiparisID, @UrunID, @Adet, @Fiyat);
END
GO

CREATE PROCEDURE sp_SiparisDetayListele
    @SiparisID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DetayID, d.SiparisID, d.UrunID, u.UrunAdi, d.Adet, d.BirimFiyat,
           (d.Adet * d.BirimFiyat) AS SatirToplam
    FROM SiparisDetay d
    INNER JOIN Urunler u ON u.UrunID = d.UrunID
    WHERE (@SiparisID IS NULL OR d.SiparisID = @SiparisID)
    ORDER BY d.DetayID DESC;
END
GO

CREATE PROCEDURE sp_SiparisDetayGuncelle
    @DetayID INT,
    @SiparisID INT,
    @UrunID INT,
    @Adet INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Fiyat DECIMAL(10,2);
    SELECT @Fiyat = Fiyat FROM Urunler WHERE UrunID = @UrunID;

    UPDATE SiparisDetay
    SET SiparisID = @SiparisID, UrunID = @UrunID, Adet = @Adet, BirimFiyat = @Fiyat
    WHERE DetayID = @DetayID;
END
GO

CREATE PROCEDURE sp_SiparisDetaySil
    @DetayID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM SiparisDetay WHERE DetayID = @DetayID;
END
GO

-- =========================
-- ODEMELER CRUD
-- =========================
CREATE PROCEDURE sp_OdemeEkle
    @SiparisID INT,
    @OdemeYontemi NVARCHAR(30),
    @Tutar DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Odemeler (SiparisID, OdemeYontemi, Tutar)
    VALUES (@SiparisID, @OdemeYontemi, @Tutar);
END
GO

CREATE PROCEDURE sp_OdemeListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.OdemeID, o.SiparisID, m.AdSoyad AS Musteri, o.OdemeTarihi, o.OdemeYontemi, o.Tutar
    FROM Odemeler o
    INNER JOIN Siparisler s ON s.SiparisID = o.SiparisID
    INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
    ORDER BY o.OdemeID DESC;
END
GO

CREATE PROCEDURE sp_OdemeGuncelle
    @OdemeID INT,
    @SiparisID INT,
    @OdemeYontemi NVARCHAR(30),
    @Tutar DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Odemeler
    SET SiparisID = @SiparisID, OdemeYontemi = @OdemeYontemi, Tutar = @Tutar
    WHERE OdemeID = @OdemeID;
END
GO

CREATE PROCEDURE sp_OdemeSil
    @OdemeID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Odemeler WHERE OdemeID = @OdemeID;
END
GO
USE FeneriumDB;
GO

-- =========================
-- IMZA GUNLERI CRUD
-- =========================
CREATE PROCEDURE sp_ImzaGunuEkle
    @KategoriID INT,
    @OyuncuAdi NVARCHAR(80),
    @EtkinlikTarihi DATE,
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO ImzaGunleri (KategoriID, OyuncuAdi, EtkinlikTarihi, Aciklama)
    VALUES (@KategoriID, @OyuncuAdi, @EtkinlikTarihi, @Aciklama);
END
GO

CREATE PROCEDURE sp_ImzaGunuListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.ImzaID, i.KategoriID, k.KategoriAdi, i.OyuncuAdi, i.EtkinlikTarihi, i.Aciklama
    FROM ImzaGunleri i
    INNER JOIN Kategoriler k ON k.KategoriID = i.KategoriID
    ORDER BY i.EtkinlikTarihi;
END
GO

CREATE PROCEDURE sp_ImzaGunuGuncelle
    @ImzaID INT,
    @KategoriID INT,
    @OyuncuAdi NVARCHAR(80),
    @EtkinlikTarihi DATE,
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ImzaGunleri
    SET KategoriID = @KategoriID,
        OyuncuAdi = @OyuncuAdi,
        EtkinlikTarihi = @EtkinlikTarihi,
        Aciklama = @Aciklama
    WHERE ImzaID = @ImzaID;
END
GO

CREATE PROCEDURE sp_ImzaGunuSil
    @ImzaID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM ImzaGunleri WHERE ImzaID = @ImzaID;
END
GO
