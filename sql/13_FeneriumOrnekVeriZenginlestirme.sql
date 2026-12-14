USE FeneriumDB;
GO

-- Mevcut verileri Fenerium konseptine gore doldur (tekrar calistirilabilir)

UPDATE Urunler SET
    UrunKodu = CASE UrunID WHEN 1 THEN 'FB-FORMA-001' WHEN 2 THEN 'FB-FORMA-002' WHEN 3 THEN 'FB-FORMA-003'
                           WHEN 4 THEN 'FB-ATKI-001' WHEN 5 THEN 'FB-BERE-001' WHEN 6 THEN 'FB-BARDAK-001'
                           WHEN 7 THEN 'FB-ANAHTAR-001' ELSE UrunKodu END,
    Sezon = CASE WHEN KategoriID = 1 THEN '2025-2026' ELSE NULL END,
    Cinsiyet = CASE WHEN KategoriID = 1 THEN 'Unisex' ELSE NULL END,
    Renk = CASE UrunID WHEN 1 THEN 'Sari-Lacivert' WHEN 2 THEN 'Beyaz' WHEN 3 THEN 'Siyah' ELSE 'Cok Renkli' END,
    IndirimOrani = CASE UrunID WHEN 3 THEN 10 WHEN 7 THEN 5 ELSE 0 END,
    MinStokAdet = 5,
    MagazaBolumu = CASE WHEN KategoriID = 1 THEN 'Forma Katı' WHEN KategoriID = 2 THEN 'Taraftar Katı' ELSE 'Hediye Reyonu' END,
    SatisFiyati = CASE UrunID WHEN 3 THEN Fiyat * 0.90 WHEN 7 THEN Fiyat * 0.95 ELSE Fiyat END
WHERE UrunID BETWEEN 1 AND 7;
GO

UPDATE Musteriler SET
    Sehir = CASE MusteriID WHEN 1 THEN 'Istanbul' WHEN 2 THEN 'Ankara' WHEN 3 THEN 'Izmir' ELSE Sehir END,
    DogumTarihi = CASE MusteriID WHEN 1 THEN '1990-05-12' WHEN 2 THEN '1995-08-23' WHEN 3 THEN '1988-03-07' ELSE DogumTarihi END,
    UyelikSeviyesi = CASE MusteriID WHEN 1 THEN 'Altin' WHEN 2 THEN 'Gumus' ELSE 'Standart' END,
    Instagram = CASE MusteriID WHEN 1 THEN '@ahmetfb' WHEN 2 THEN '@eliffb' WHEN 3 THEN '@mehmetfb' ELSE Instagram END
WHERE MusteriID BETWEEN 1 AND 3;
GO

UPDATE Personeller SET
    IseGirisTarihi = CASE PersonelID WHEN 1 THEN '2022-06-01' WHEN 2 THEN '2023-03-15' ELSE IseGirisTarihi END,
    Uzmanlik = CASE PersonelID WHEN 1 THEN 'Forma ve Urun Danismanligi' WHEN 2 THEN 'Kasa ve Odeme' ELSE Uzmanlik END
WHERE PersonelID BETWEEN 1 AND 2;
GO

UPDATE Siparisler SET
    KargoFirmasi = CASE SiparisID WHEN 1 THEN 'Yurtici Kargo' WHEN 2 THEN 'Aras Kargo' ELSE KargoFirmasi END,
    KargoTakipNo = CASE SiparisID WHEN 1 THEN 'YK-100245' WHEN 2 THEN 'AR-200378' ELSE KargoTakipNo END,
    SiparisNotu = CASE SiparisID WHEN 1 THEN 'Hediye paketi istendi' ELSE SiparisNotu END,
    Kanal = CASE WHEN SiparisID % 2 = 0 THEN 'Online' ELSE 'Magaza' END
WHERE SiparisID BETWEEN 1 AND 2;
GO

UPDATE Odemeler SET
    KartSon4 = CASE WHEN OdemeYontemi = 'Kredi Karti' THEN '4242' ELSE NULL END,
    IslemNo = 'ISL-' + RIGHT('00000' + CAST(OdemeID AS NVARCHAR(10)), 5);
GO

UPDATE ImzaGunleri SET
    Saat = '14:00',
    Konum = 'Fenerium Kadikoy Magazasi',
    Kapasite = 200,
    Ucret = 0;
GO

-- Daha fazla Fenerium urunu (cesitlilik)
INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Beden, Fiyat, StokAdet, UrunKodu, Sezon, Renk, MagazaBolumu, SatisFiyati)
SELECT 1, 1, 'Fenerbahce 1907 Forma', 'L', 2299.90, 25, 'FB-FORMA-004', '2025-2026', 'Sari', 'Forma Katı', 2299.90
WHERE NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunKodu = 'FB-FORMA-004');

INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Beden, Fiyat, StokAdet, UrunKodu, Sezon, Renk, MagazaBolumu, SatisFiyati)
SELECT 1, 1, 'Fenerbahce Antrenman Formasi', 'M', 1899.90, 40, 'FB-ANTR-001', '2025-2026', 'Lacivert', 'Forma Katı', 1899.90
WHERE NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunKodu = 'FB-ANTR-001');

INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Fiyat, StokAdet, UrunKodu, Renk, MagazaBolumu, SatisFiyati)
SELECT 2, 2, 'Fenerbahce Takim Atkisi', 449.90, 75, 'FB-ATKI-002', 'Sari-Lacivert', 'Taraftar Katı', 449.90
WHERE NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunKodu = 'FB-ATKI-002');

INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Fiyat, StokAdet, UrunKodu, Renk, MagazaBolumu, SatisFiyati)
SELECT 3, 2, 'Fenerbahce Telefon Kilifi', 349.90, 90, 'FB-KILIF-001', 'Lacivert', 'Hediye Reyonu', 349.90
WHERE NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunKodu = 'FB-KILIF-001');

INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Fiyat, StokAdet, UrunKodu, Renk, MagazaBolumu, SatisFiyati)
SELECT 3, 2, 'Fenerbahce Defter', 149.90, 120, 'FB-DEFTER-001', 'Cok Renkli', 'Hediye Reyonu', 149.90
WHERE NOT EXISTS (SELECT 1 FROM Urunler WHERE UrunKodu = 'FB-DEFTER-001');
GO

-- Daha fazla musteri
INSERT INTO Musteriler (AdSoyad, Telefon, Email, Sehir, UyelikSeviyesi)
SELECT 'Deniz Celik', '0534 111 00 11', 'deniz@mail.com', 'Bursa', 'Altin'
WHERE NOT EXISTS (SELECT 1 FROM Musteriler WHERE Email = 'deniz@mail.com');

INSERT INTO Musteriler (AdSoyad, Telefon, Email, Sehir, UyelikSeviyesi)
SELECT 'Cemre Aydin', '0535 222 33 44', 'cemre@mail.com', 'Antalya', 'Gumus'
WHERE NOT EXISTS (SELECT 1 FROM Musteriler WHERE Email = 'cemre@mail.com');
GO

-- Daha fazla siparis + detay + odeme (trigger'lar calisacak)
-- Musteri 3, Personel 1
DECLARE @SiparisID INT;
IF NOT EXISTS (SELECT 1 FROM Siparisler WHERE MusteriID = 3 AND SiparisTarihi >= '2026-01-01' AND KargoFirmasi = 'Yurtici Kargo')
BEGIN
    INSERT INTO Siparisler (MusteriID, PersonelID, Durum, KargoFirmasi, KargoTakipNo, Kanal)
    VALUES (3, 1, 'Tamamlandi', 'Yurtici Kargo', 'YK-300999', 'Online');
    SET @SiparisID = SCOPE_IDENTITY();

    INSERT INTO SiparisDetay (SiparisID, UrunID, Adet, BirimFiyat)
    VALUES (@SiparisID, (SELECT TOP 1 UrunID FROM Urunler WHERE UrunKodu='FB-FORMA-004'), 1, 2299.90);

    INSERT INTO Odemeler (SiparisID, OdemeYontemi, Tutar, KartSon4, IslemNo)
    VALUES (@SiparisID, 'Kredi Karti', 2299.90, '1111', 'ISL-30001');
END
GO
