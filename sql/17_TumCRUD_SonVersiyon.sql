USE FeneriumDB;
GO

-- =====================================================================
-- 17) TUM CRUD STORED PROCEDURE'LARININ SON VERSIYONU
--    9 tablo x 4 SP = 36 procedure (Ekle / Listele / Guncelle / Sil)
--    Zenginlestirilmis kolonlarin tamami dahil edildi.
--    Tekrar tekrar calistirilabilir (CREATE OR ALTER).
-- =====================================================================
SET NOCOUNT ON;
GO

-- -------------------- 1) KATEGORILER --------------------
CREATE OR ALTER PROCEDURE sp_KategoriEkle
    @KategoriAdi NVARCHAR(50),
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Kategoriler (KategoriAdi, Aciklama) VALUES (@KategoriAdi, @Aciklama);
    SELECT SCOPE_IDENTITY() AS YeniKategoriID;
END
GO
CREATE OR ALTER PROCEDURE sp_KategoriListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT KategoriID, KategoriAdi, Aciklama FROM Kategoriler ORDER BY KategoriID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_KategoriGuncelle
    @KategoriID INT,
    @KategoriAdi NVARCHAR(50),
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Kategoriler SET KategoriAdi = @KategoriAdi, Aciklama = @Aciklama
    WHERE KategoriID = @KategoriID;
END
GO
CREATE OR ALTER PROCEDURE sp_KategoriSil
    @KategoriID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Kategoriler WHERE KategoriID = @KategoriID;
END
GO

-- -------------------- 2) TEDARIKCILER --------------------
CREATE OR ALTER PROCEDURE sp_TedarikciEkle
    @FirmaAdi NVARCHAR(100),
    @YetkiliKisi NVARCHAR(80) = NULL,
    @Telefon NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Tedarikciler (FirmaAdi, YetkiliKisi, Telefon)
    VALUES (@FirmaAdi, @YetkiliKisi, @Telefon);
    SELECT SCOPE_IDENTITY() AS YeniTedarikciID;
END
GO
CREATE OR ALTER PROCEDURE sp_TedarikciListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TedarikciID, FirmaAdi, YetkiliKisi, Telefon FROM Tedarikciler ORDER BY TedarikciID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_TedarikciGuncelle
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
CREATE OR ALTER PROCEDURE sp_TedarikciSil
    @TedarikciID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Tedarikciler WHERE TedarikciID = @TedarikciID;
END
GO

-- -------------------- 3) URUNLER --------------------
CREATE OR ALTER PROCEDURE sp_UrunEkle
    @KategoriID INT,
    @TedarikciID INT,
    @UrunAdi NVARCHAR(100),
    @Beden NVARCHAR(10) = NULL,
    @Fiyat DECIMAL(10,2),
    @StokAdet INT,
    @AktifMi BIT = 1,
    @UrunKodu NVARCHAR(30) = NULL,
    @Sezon NVARCHAR(20) = NULL,
    @Cinsiyet NVARCHAR(10) = NULL,
    @Renk NVARCHAR(30) = NULL,
    @IndirimOrani DECIMAL(5,2) = 0,
    @MinStokAdet INT = 5,
    @MagazaBolumu NVARCHAR(50) = NULL,
    @SatisFiyati DECIMAL(10,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @SatisFiyati IS NULL
        SET @SatisFiyati = ROUND(@Fiyat * (1 - ISNULL(@IndirimOrani, 0) / 100.0), 2);

    INSERT INTO Urunler
        (KategoriID, TedarikciID, UrunAdi, Beden, Fiyat, StokAdet, AktifMi,
         UrunKodu, Sezon, Cinsiyet, Renk, IndirimOrani, MinStokAdet, MagazaBolumu, SatisFiyati)
    VALUES
        (@KategoriID, @TedarikciID, @UrunAdi, @Beden, @Fiyat, @StokAdet, @AktifMi,
         @UrunKodu, @Sezon, @Cinsiyet, @Renk, @IndirimOrani, @MinStokAdet, @MagazaBolumu, @SatisFiyati);
    SELECT SCOPE_IDENTITY() AS YeniUrunID;
END
GO
CREATE OR ALTER PROCEDURE sp_UrunListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UrunID, u.UrunKodu, u.UrunAdi, u.KategoriID, k.KategoriAdi,
           u.TedarikciID, t.FirmaAdi AS Tedarikci, u.Beden, u.Renk, u.Sezon, u.Cinsiyet,
           u.Fiyat, u.IndirimOrani, u.SatisFiyati, u.StokAdet, u.MinStokAdet,
           u.MagazaBolumu, u.AktifMi
    FROM Urunler u
    INNER JOIN Kategoriler k ON k.KategoriID = u.KategoriID
    INNER JOIN Tedarikciler t ON t.TedarikciID = u.TedarikciID
    ORDER BY u.UrunID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_UrunGuncelle
    @UrunID INT,
    @KategoriID INT,
    @TedarikciID INT,
    @UrunAdi NVARCHAR(100),
    @Beden NVARCHAR(10) = NULL,
    @Fiyat DECIMAL(10,2),
    @StokAdet INT,
    @AktifMi BIT,
    @UrunKodu NVARCHAR(30) = NULL,
    @Sezon NVARCHAR(20) = NULL,
    @Cinsiyet NVARCHAR(10) = NULL,
    @Renk NVARCHAR(30) = NULL,
    @IndirimOrani DECIMAL(5,2) = 0,
    @MinStokAdet INT = 5,
    @MagazaBolumu NVARCHAR(50) = NULL,
    @SatisFiyati DECIMAL(10,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @SatisFiyati IS NULL
        SET @SatisFiyati = ROUND(@Fiyat * (1 - ISNULL(@IndirimOrani, 0) / 100.0), 2);

    UPDATE Urunler
    SET KategoriID = @KategoriID, TedarikciID = @TedarikciID, UrunAdi = @UrunAdi,
        Beden = @Beden, Fiyat = @Fiyat, StokAdet = @StokAdet, AktifMi = @AktifMi,
        UrunKodu = @UrunKodu, Sezon = @Sezon, Cinsiyet = @Cinsiyet, Renk = @Renk,
        IndirimOrani = @IndirimOrani, MinStokAdet = @MinStokAdet,
        MagazaBolumu = @MagazaBolumu, SatisFiyati = @SatisFiyati
    WHERE UrunID = @UrunID;
END
GO
CREATE OR ALTER PROCEDURE sp_UrunSil
    @UrunID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM SiparisDetay WHERE UrunID = @UrunID;
    DELETE FROM Urunler WHERE UrunID = @UrunID;
END
GO

-- -------------------- 4) MUSTERILER --------------------
CREATE OR ALTER PROCEDURE sp_MusteriEkle
    @AdSoyad NVARCHAR(80),
    @Telefon NVARCHAR(20) = NULL,
    @Email NVARCHAR(80) = NULL,
    @Sehir NVARCHAR(50) = NULL,
    @DogumTarihi DATE = NULL,
    @UyelikSeviyesi NVARCHAR(20) = 'Standart',
    @Instagram NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Musteriler
        (AdSoyad, Telefon, Email, Sehir, DogumTarihi, UyelikSeviyesi, Instagram, KayitTarihi)
    VALUES
        (@AdSoyad, @Telefon, @Email, @Sehir, @DogumTarihi, @UyelikSeviyesi, @Instagram, GETDATE());
    SELECT SCOPE_IDENTITY() AS YeniMusteriID;
END
GO
CREATE OR ALTER PROCEDURE sp_MusteriListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MusteriID, AdSoyad, Telefon, Email, Sehir, DogumTarihi,
           UyelikSeviyesi, Instagram, KayitTarihi
    FROM Musteriler ORDER BY MusteriID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_MusteriGuncelle
    @MusteriID INT,
    @AdSoyad NVARCHAR(80),
    @Telefon NVARCHAR(20) = NULL,
    @Email NVARCHAR(80) = NULL,
    @Sehir NVARCHAR(50) = NULL,
    @DogumTarihi DATE = NULL,
    @UyelikSeviyesi NVARCHAR(20) = 'Standart',
    @Instagram NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Musteriler
    SET AdSoyad = @AdSoyad, Telefon = @Telefon, Email = @Email, Sehir = @Sehir,
        DogumTarihi = @DogumTarihi, UyelikSeviyesi = @UyelikSeviyesi, Instagram = @Instagram
    WHERE MusteriID = @MusteriID;
END
GO
CREATE OR ALTER PROCEDURE sp_MusteriSil
    @MusteriID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Odemeler WHERE SiparisID IN (SELECT SiparisID FROM Siparisler WHERE MusteriID = @MusteriID);
    DELETE FROM SiparisDetay WHERE SiparisID IN (SELECT SiparisID FROM Siparisler WHERE MusteriID = @MusteriID);
    DELETE FROM Siparisler WHERE MusteriID = @MusteriID;
    DELETE FROM Musteriler WHERE MusteriID = @MusteriID;
END
GO

-- -------------------- 5) PERSONELLER --------------------
CREATE OR ALTER PROCEDURE sp_PersonelEkle
    @AdSoyad NVARCHAR(80),
    @Gorev NVARCHAR(50) = NULL,
    @Telefon NVARCHAR(20) = NULL,
    @IseGirisTarihi DATE = NULL,
    @Uzmanlik NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Personeller (AdSoyad, Gorev, Telefon, IseGirisTarihi, Uzmanlik)
    VALUES (@AdSoyad, @Gorev, @Telefon, @IseGirisTarihi, @Uzmanlik);
    SELECT SCOPE_IDENTITY() AS YeniPersonelID;
END
GO
CREATE OR ALTER PROCEDURE sp_PersonelListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PersonelID, AdSoyad, Gorev, Uzmanlik, Telefon, IseGirisTarihi
    FROM Personeller ORDER BY PersonelID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_PersonelGuncelle
    @PersonelID INT,
    @AdSoyad NVARCHAR(80),
    @Gorev NVARCHAR(50) = NULL,
    @Telefon NVARCHAR(20) = NULL,
    @IseGirisTarihi DATE = NULL,
    @Uzmanlik NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Personeller
    SET AdSoyad = @AdSoyad, Gorev = @Gorev, Telefon = @Telefon,
        IseGirisTarihi = @IseGirisTarihi, Uzmanlik = @Uzmanlik
    WHERE PersonelID = @PersonelID;
END
GO
CREATE OR ALTER PROCEDURE sp_PersonelSil
    @PersonelID INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Bagli siparisler baska personel devredilir (PersonelID NOT NULL oldugu icin NULL yapilamaz).
    IF EXISTS (SELECT 1 FROM Siparisler WHERE PersonelID = @PersonelID)
    BEGIN
        DECLARE @YeniPersonelID INT;
        SELECT TOP 1 @YeniPersonelID = PersonelID FROM Personeller
        WHERE PersonelID <> @PersonelID ORDER BY PersonelID;
        IF @YeniPersonelID IS NULL
        BEGIN
            RAISERROR('Bu personelin bagli siparisi var ve devredilecek baska personel yok.', 16, 1);
            RETURN;
        END
        UPDATE Siparisler SET PersonelID = @YeniPersonelID WHERE PersonelID = @PersonelID;
    END
    DELETE FROM Personeller WHERE PersonelID = @PersonelID;
END
GO

-- -------------------- 6) SIPARISLER --------------------
CREATE OR ALTER PROCEDURE sp_SiparisEkle
    @MusteriID INT,
    @PersonelID INT,
    @Durum NVARCHAR(20) = 'Hazirlaniyor',
    @KargoFirmasi NVARCHAR(50) = NULL,
    @KargoTakipNo NVARCHAR(50) = NULL,
    @SiparisNotu NVARCHAR(200) = NULL,
    @Kanal NVARCHAR(20) = 'Magaza'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Siparisler
        (MusteriID, PersonelID, SiparisTarihi, ToplamTutar, Durum,
         KargoFirmasi, KargoTakipNo, SiparisNotu, Kanal)
    VALUES
        (@MusteriID, @PersonelID, GETDATE(), 0, @Durum,
         @KargoFirmasi, @KargoTakipNo, @SiparisNotu, @Kanal);
    SELECT SCOPE_IDENTITY() AS YeniSiparisID;
END
GO
CREATE OR ALTER PROCEDURE sp_SiparisListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SiparisID, s.MusteriID, m.AdSoyad AS Musteri,
           s.PersonelID, p.AdSoyad AS Personel, s.SiparisTarihi,
           s.ToplamTutar, s.Durum, s.Kanal, s.KargoFirmasi, s.KargoTakipNo, s.SiparisNotu
    FROM Siparisler s
    INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
    INNER JOIN Personeller p ON p.PersonelID = s.PersonelID
    ORDER BY s.SiparisID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_SiparisGuncelle
    @SiparisID INT,
    @MusteriID INT,
    @PersonelID INT,
    @Durum NVARCHAR(20),
    @KargoFirmasi NVARCHAR(50) = NULL,
    @KargoTakipNo NVARCHAR(50) = NULL,
    @SiparisNotu NVARCHAR(200) = NULL,
    @Kanal NVARCHAR(20) = 'Magaza'
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Siparisler
    SET MusteriID = @MusteriID, PersonelID = @PersonelID, Durum = @Durum,
        KargoFirmasi = @KargoFirmasi, KargoTakipNo = @KargoTakipNo,
        SiparisNotu = @SiparisNotu, Kanal = @Kanal
    WHERE SiparisID = @SiparisID;
END
GO
CREATE OR ALTER PROCEDURE sp_SiparisSil
    @SiparisID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Odemeler WHERE SiparisID = @SiparisID;
    DELETE FROM SiparisDetay WHERE SiparisID = @SiparisID;
    DELETE FROM Siparisler WHERE SiparisID = @SiparisID;
END
GO

-- -------------------- 7) SIPARIS DETAY --------------------
CREATE OR ALTER PROCEDURE sp_SiparisDetayEkle
    @SiparisID INT,
    @UrunID INT,
    @Adet INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Adet <= 0 BEGIN RAISERROR('Adet sifirdan buyuk olmali.', 16, 1); RETURN; END
    IF NOT EXISTS (SELECT 1 FROM Siparisler WHERE SiparisID = @SiparisID) BEGIN RAISERROR('Siparis bulunamadi.', 16, 1); RETURN; END
    IF NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunID = @UrunID) BEGIN RAISERROR('Urun bulunamadi.', 16, 1); RETURN; END
    IF @Adet > (SELECT StokAdet FROM Urunler WHERE UrunID = @UrunID) BEGIN RAISERROR('Yetersiz stok.', 16, 1); RETURN; END

    DECLARE @Fiyat DECIMAL(10,2);
    SELECT @Fiyat = ISNULL(SatisFiyati, Fiyat) FROM Urunler WHERE UrunID = @UrunID;

    INSERT INTO SiparisDetay (SiparisID, UrunID, Adet, BirimFiyat)
    VALUES (@SiparisID, @UrunID, @Adet, @Fiyat);
    SELECT SCOPE_IDENTITY() AS YeniDetayID;
END
GO
CREATE OR ALTER PROCEDURE sp_SiparisDetayListele
    @SiparisID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DetayID, d.SiparisID, d.UrunID, u.UrunKodu, u.UrunAdi,
           d.Adet, d.BirimFiyat, (d.Adet * d.BirimFiyat) AS SatirToplam
    FROM SiparisDetay d
    INNER JOIN Urunler u ON u.UrunID = d.UrunID
    WHERE (@SiparisID IS NULL OR d.SiparisID = @SiparisID)
    ORDER BY d.DetayID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_SiparisDetayGuncelle
    @DetayID INT,
    @SiparisID INT,
    @UrunID INT,
    @Adet INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Adet <= 0 BEGIN RAISERROR('Adet sifirdan buyuk olmali.', 16, 1); RETURN; END

    DECLARE @EskiAdet INT = 0, @EskiUrunID INT = 0;
    SELECT @EskiAdet = Adet, @EskiUrunID = UrunID FROM SiparisDetay WHERE DetayID = @DetayID;

    DECLARE @Kullanilabilir INT;
    SELECT @Kullanilabilir = StokAdet FROM Urunler WHERE UrunID = @UrunID;
    IF @EskiUrunID = @UrunID SET @Kullanilabilir = ISNULL(@Kullanilabilir, 0) + ISNULL(@EskiAdet, 0);
    IF @Adet > ISNULL(@Kullanilabilir, 0) BEGIN RAISERROR('Yetersiz stok.', 16, 1); RETURN; END

    DECLARE @Fiyat DECIMAL(10,2);
    SELECT @Fiyat = ISNULL(SatisFiyati, Fiyat) FROM Urunler WHERE UrunID = @UrunID;

    UPDATE SiparisDetay
    SET SiparisID = @SiparisID, UrunID = @UrunID, Adet = @Adet, BirimFiyat = @Fiyat
    WHERE DetayID = @DetayID;
END
GO
CREATE OR ALTER PROCEDURE sp_SiparisDetaySil
    @DetayID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM SiparisDetay WHERE DetayID = @DetayID;
END
GO

-- -------------------- 8) ODEMELER --------------------
CREATE OR ALTER PROCEDURE sp_OdemeEkle
    @SiparisID INT,
    @OdemeYontemi NVARCHAR(30),
    @Tutar DECIMAL(10,2),
    @KartSon4 NVARCHAR(4) = NULL,
    @IslemNo NVARCHAR(40) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Odemeler (SiparisID, OdemeYontemi, Tutar, KartSon4, IslemNo)
    VALUES (@SiparisID, @OdemeYontemi, @Tutar, @KartSon4, @IslemNo);

    DECLARE @YeniID INT = SCOPE_IDENTITY();
    IF @IslemNo IS NULL
        UPDATE Odemeler
        SET IslemNo = N'ISL-' + RIGHT('00000' + CAST(OdemeID AS NVARCHAR(10)), 5)
        WHERE OdemeID = @YeniID;
    SELECT @YeniID AS YeniOdemeID;
END
GO
CREATE OR ALTER PROCEDURE sp_OdemeListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.OdemeID, o.SiparisID, m.AdSoyad AS Musteri, o.OdemeTarihi,
           o.OdemeYontemi, o.KartSon4, o.IslemNo, o.Tutar
    FROM Odemeler o
    INNER JOIN Siparisler s ON s.SiparisID = o.SiparisID
    INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
    ORDER BY o.OdemeID DESC;
END
GO
CREATE OR ALTER PROCEDURE sp_OdemeGuncelle
    @OdemeID INT,
    @SiparisID INT,
    @OdemeYontemi NVARCHAR(30),
    @Tutar DECIMAL(10,2),
    @KartSon4 NVARCHAR(4) = NULL,
    @IslemNo NVARCHAR(40) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Odemeler
    SET SiparisID = @SiparisID, OdemeYontemi = @OdemeYontemi, Tutar = @Tutar,
        KartSon4 = @KartSon4, IslemNo = @IslemNo
    WHERE OdemeID = @OdemeID;
END
GO
CREATE OR ALTER PROCEDURE sp_OdemeSil
    @OdemeID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Odemeler WHERE OdemeID = @OdemeID;
END
GO

-- -------------------- 9) IMZA GUNLERI --------------------
CREATE OR ALTER PROCEDURE sp_ImzaGunuEkle
    @KategoriID INT,
    @OyuncuAdi NVARCHAR(80),
    @EtkinlikTarihi DATE,
    @Aciklama NVARCHAR(200) = NULL,
    @Saat NVARCHAR(10) = NULL,
    @Konum NVARCHAR(100) = NULL,
    @Kapasite INT = NULL,
    @Ucret DECIMAL(10,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO ImzaGunleri
        (KategoriID, OyuncuAdi, EtkinlikTarihi, Aciklama, Saat, Konum, Kapasite, Ucret)
    VALUES
        (@KategoriID, @OyuncuAdi, @EtkinlikTarihi, @Aciklama, @Saat, @Konum, @Kapasite, @Ucret);
    SELECT SCOPE_IDENTITY() AS YeniImzaID;
END
GO
CREATE OR ALTER PROCEDURE sp_ImzaGunuListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.ImzaID, i.KategoriID, k.KategoriAdi, i.OyuncuAdi,
           i.EtkinlikTarihi, i.Saat, i.Konum, i.Kapasite, i.Ucret, i.Aciklama
    FROM ImzaGunleri i
    INNER JOIN Kategoriler k ON k.KategoriID = i.KategoriID
    ORDER BY i.EtkinlikTarihi;
END
GO
CREATE OR ALTER PROCEDURE sp_ImzaGunuGuncelle
    @ImzaID INT,
    @KategoriID INT,
    @OyuncuAdi NVARCHAR(80),
    @EtkinlikTarihi DATE,
    @Aciklama NVARCHAR(200) = NULL,
    @Saat NVARCHAR(10) = NULL,
    @Konum NVARCHAR(100) = NULL,
    @Kapasite INT = NULL,
    @Ucret DECIMAL(10,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ImzaGunleri
    SET KategoriID = @KategoriID, OyuncuAdi = @OyuncuAdi, EtkinlikTarihi = @EtkinlikTarihi,
        Aciklama = @Aciklama, Saat = @Saat, Konum = @Konum, Kapasite = @Kapasite, Ucret = @Ucret
    WHERE ImzaID = @ImzaID;
END
GO
CREATE OR ALTER PROCEDURE sp_ImzaGunuSil
    @ImzaID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM ImzaGunleri WHERE ImzaID = @ImzaID;
END
GO

PRINT N'17) 36 CRUD procedure guncellendi.';
GO
