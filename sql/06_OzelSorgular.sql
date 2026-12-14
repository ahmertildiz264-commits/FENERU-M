USE FeneriumDB;
GO

-- Ozel Sorgu 1: En pahali urun
SELECT TOP 1 UrunID, UrunAdi, Fiyat
FROM Urunler
ORDER BY Fiyat DESC;
GO

-- Ozel Sorgu 2: En cok urun satin alan musteri (adet bazli)
SELECT TOP 1 m.MusteriID, m.AdSoyad, SUM(d.Adet) AS ToplamAdet
FROM Musteriler m
INNER JOIN Siparisler s ON s.MusteriID = m.MusteriID
INNER JOIN SiparisDetay d ON d.SiparisID = s.SiparisID
GROUP BY m.MusteriID, m.AdSoyad
ORDER BY ToplamAdet DESC;
GO

-- Ozel Sorgu 3: En cok harcama yapan musteri (tutar bazli)
SELECT TOP 1 * FROM vw_MusteriHarcama ORDER BY ToplamHarcama DESC;
GO

-- Ozel Sorgu 4: Stogu 10'dan az olan urunler
SELECT UrunID, UrunAdi, StokAdet FROM Urunler WHERE StokAdet < 10 ORDER BY StokAdet ASC;
GO

-- Ozel Sorgu 5: Kategoriye gore ciro
SELECT * FROM vw_KategoriSatisOzeti ORDER BY ToplamCiro DESC;
GO

-- Ozel Sorgu 6: Son 30 gunun siparisleri
SELECT * FROM vw_SiparisOzet
WHERE SiparisTarihi >= DATEADD(DAY, -30, GETDATE())
ORDER BY SiparisTarihi DESC;
GO

-- Ozel Sorgu 7: En cok satis yapan personel (siparis adedi)
SELECT TOP 1 p.PersonelID, p.AdSoyad, COUNT(s.SiparisID) AS SiparisSayisi
FROM Personeller p
INNER JOIN Siparisler s ON s.PersonelID = p.PersonelID
GROUP BY p.PersonelID, p.AdSoyad
ORDER BY SiparisSayisi DESC;
GO
