USE FeneriumDB;
GO

-- Fenerium konsepti: zenginlestirilmis alanlari view ve SP'lere yansit
-- (Bu script 12 ve 13'ten sonra calistirilir; tekrar calistirilabilir.)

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

CREATE OR ALTER PROCEDURE sp_MusteriListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MusteriID, AdSoyad, Telefon, Email, Sehir, DogumTarihi, UyelikSeviyesi, Instagram, KayitTarihi
    FROM Musteriler
    ORDER BY MusteriID DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_PersonelListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PersonelID, AdSoyad, Gorev, Uzmanlik, Telefon, IseGirisTarihi
    FROM Personeller
    ORDER BY PersonelID DESC;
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

-- View'lari zenginlestir
CREATE OR ALTER VIEW vw_UrunListesi
AS
SELECT u.UrunID, u.UrunKodu, k.KategoriAdi, t.FirmaAdi AS Tedarikci,
       u.UrunAdi, u.Beden, u.Renk, u.Sezon, u.Cinsiyet,
       u.Fiyat, u.IndirimOrani, u.SatisFiyati, u.StokAdet, u.MinStokAdet,
       u.MagazaBolumu, u.AktifMi
FROM Urunler u
INNER JOIN Kategoriler k ON k.KategoriID = u.KategoriID
INNER JOIN Tedarikciler t ON t.TedarikciID = u.TedarikciID;
GO

CREATE OR ALTER VIEW vw_SiparisOzet
AS
SELECT s.SiparisID, m.AdSoyad AS Musteri, p.AdSoyad AS Personel,
       s.SiparisTarihi, s.ToplamTutar, s.Durum, s.Kanal,
       s.KargoFirmasi, s.KargoTakipNo
FROM Siparisler s
INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
INNER JOIN Personeller p ON p.PersonelID = s.PersonelID;
GO

CREATE OR ALTER VIEW vw_OdemeOzet
AS
SELECT o.OdemeID, o.SiparisID, m.AdSoyad AS Musteri, o.OdemeTarihi,
       o.OdemeYontemi, o.KartSon4, o.IslemNo, o.Tutar
FROM Odemeler o
INNER JOIN Siparisler s ON s.SiparisID = o.SiparisID
INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID;
GO

CREATE OR ALTER VIEW vw_ImzaGunleri
AS
SELECT i.ImzaID, k.KategoriAdi, i.OyuncuAdi, i.EtkinlikTarihi,
       i.Saat, i.Konum, i.Kapasite, i.Ucret, i.Aciklama
FROM ImzaGunleri i
INNER JOIN Kategoriler k ON k.KategoriID = i.KategoriID;
GO

CREATE OR ALTER VIEW vw_MusteriDetay
AS
SELECT m.MusteriID, m.AdSoyad, m.Sehir, m.UyelikSeviyesi, m.Telefon, m.Email,
       m.Instagram, m.DogumTarihi, m.KayitTarihi,
       COUNT(s.SiparisID) AS SiparisSayisi,
       ISNULL(SUM(s.ToplamTutar), 0) AS ToplamHarcama
FROM Musteriler m
LEFT JOIN Siparisler s ON s.MusteriID = m.MusteriID
GROUP BY m.MusteriID, m.AdSoyad, m.Sehir, m.UyelikSeviyesi, m.Telefon, m.Email,
         m.Instagram, m.DogumTarihi, m.KayitTarihi;
GO

CREATE OR ALTER VIEW vw_PersonelDetay
AS
SELECT p.PersonelID, p.AdSoyad, p.Gorev, p.Uzmanlik, p.Telefon, p.IseGirisTarihi,
       COUNT(s.SiparisID) AS SiparisSayisi,
       ISNULL(SUM(s.ToplamTutar), 0) AS ToplamSatis
FROM Personeller p
LEFT JOIN Siparisler s ON s.PersonelID = p.PersonelID
GROUP BY p.PersonelID, p.AdSoyad, p.Gorev, p.Uzmanlik, p.Telefon, p.IseGirisTarihi;
GO

CREATE OR ALTER VIEW vw_MagazaOzet
AS
SELECT
    (SELECT COUNT(*) FROM Urunler) AS UrunSayisi,
    (SELECT SUM(StokAdet) FROM Urunler) AS ToplamStok,
    (SELECT SUM(StokAdet * SatisFiyati) FROM Urunler) AS StokDegeri,
    (SELECT COUNT(*) FROM Musteriler) AS MusteriSayisi,
    (SELECT COUNT(*) FROM Siparisler) AS SiparisSayisi,
    (SELECT ISNULL(SUM(ToplamTutar), 0) FROM Siparisler) AS ToplamCiro,
    (SELECT COUNT(*) FROM ImzaGunleri) AS ImzaGunuSayisi;
GO

-- Yeni rapor SP'leri
CREATE OR ALTER PROCEDURE sp_RaporMusteriDetay
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_MusteriDetay ORDER BY ToplamHarcama DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_RaporPersonelDetay
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_PersonelDetay ORDER BY ToplamSatis DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_RaporMagazaOzet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_MagazaOzet;
END
GO

-- Mevcut rapor SP'leri yeni view kolonlarini alsin
CREATE OR ALTER PROCEDURE sp_RaporUrunListesi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_UrunListesi ORDER BY UrunID DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_RaporSiparisOzet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_SiparisOzet ORDER BY SiparisID DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_RaporOdemeOzet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_OdemeOzet ORDER BY OdemeID DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_RaporImzaGunleri
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_ImzaGunleri ORDER BY EtkinlikTarihi;
END
GO
