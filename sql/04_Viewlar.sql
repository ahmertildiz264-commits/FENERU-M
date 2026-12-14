USE FeneriumDB;
GO

-- View 1: Urunleri kategori ve tedarikci ile goster
CREATE VIEW vw_UrunListesi
AS
SELECT u.UrunID, k.KategoriAdi, t.FirmaAdi AS Tedarikci, u.UrunAdi, u.Beden, u.Fiyat, u.StokAdet, u.AktifMi
FROM Urunler u
INNER JOIN Kategoriler k ON k.KategoriID = u.KategoriID
INNER JOIN Tedarikciler t ON t.TedarikciID = u.TedarikciID;
GO

-- View 2: Siparis ozet (musteri + personel + toplam)
CREATE VIEW vw_SiparisOzet
AS
SELECT s.SiparisID, m.AdSoyad AS Musteri, p.AdSoyad AS Personel, s.SiparisTarihi, s.ToplamTutar, s.Durum
FROM Siparisler s
INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
INNER JOIN Personeller p ON p.PersonelID = s.PersonelID;
GO

-- View 3: Siparis detaylarini okunur halde goster
CREATE VIEW vw_SiparisDetayli
AS
SELECT d.DetayID, d.SiparisID, m.AdSoyad AS Musteri, u.UrunAdi, d.Adet, d.BirimFiyat,
       (d.Adet * d.BirimFiyat) AS SatirToplam
FROM SiparisDetay d
INNER JOIN Siparisler s ON s.SiparisID = d.SiparisID
INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID
INNER JOIN Urunler u ON u.UrunID = d.UrunID;
GO

-- View 4: Musteri bazli toplam harcama
CREATE VIEW vw_MusteriHarcama
AS
SELECT m.MusteriID, m.AdSoyad, COUNT(s.SiparisID) AS SiparisSayisi,
       ISNULL(SUM(s.ToplamTutar), 0) AS ToplamHarcama
FROM Musteriler m
LEFT JOIN Siparisler s ON s.MusteriID = m.MusteriID
GROUP BY m.MusteriID, m.AdSoyad;
GO

-- View 5: Kategori bazli satis ozeti
CREATE VIEW vw_KategoriSatisOzeti
AS
SELECT k.KategoriAdi,
       SUM(d.Adet) AS ToplamSatilanAdet,
       SUM(d.Adet * d.BirimFiyat) AS ToplamCiro
FROM Kategoriler k
INNER JOIN Urunler u ON u.KategoriID = k.KategoriID
INNER JOIN SiparisDetay d ON d.UrunID = u.UrunID
GROUP BY k.KategoriAdi;
GO

-- View 6: Odeme ozeti (siparis + musteri + odeme)
CREATE VIEW vw_OdemeOzet
AS
SELECT o.OdemeID, o.SiparisID, m.AdSoyad AS Musteri, o.OdemeTarihi, o.OdemeYontemi, o.Tutar
FROM Odemeler o
INNER JOIN Siparisler s ON s.SiparisID = o.SiparisID
INNER JOIN Musteriler m ON m.MusteriID = s.MusteriID;
GO
-- View 7: Imza gunleri listesi
CREATE VIEW vw_ImzaGunleri
AS
SELECT i.ImzaID, k.KategoriAdi, i.OyuncuAdi, i.EtkinlikTarihi, i.Aciklama
FROM ImzaGunleri i
INNER JOIN Kategoriler k ON k.KategoriID = i.KategoriID;
GO
