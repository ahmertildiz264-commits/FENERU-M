USE FeneriumDB;
GO

-- Ornek veriler (test icin)

INSERT INTO Kategoriler (KategoriAdi, Aciklama) VALUES
('Forma', '2024-2025 sezon formalar'),
('Atkı-Bere', 'Kislik taraftar urunleri'),
('Aksesuar', 'Anahtarlik, bardak vb.');
GO

INSERT INTO Tedarikciler (FirmaAdi, YetkiliKisi, Telefon) VALUES
('Puma Turkiye', 'Ali Can', '0212 111 11 11'),
('Taraftar Tekstil', 'Ayse Nur', '0216 222 22 22');
GO

INSERT INTO Urunler (KategoriID, TedarikciID, UrunAdi, Beden, Fiyat, StokAdet) VALUES
(1, 1, 'Fenerbahce Cubuklu Forma', 'M', 2499.90, 50),
(1, 1, 'Fenerbahce Deplasman Forma', 'L', 2399.90, 35),
(1, 1, 'Fenerbahce Kaleci Formasi', 'XL', 2599.90, 15),
(2, 2, 'Fenerbahce Atki', NULL, 399.90, 100),
(2, 2, 'Fenerbahce Bere', NULL, 299.90, 80),
(3, 2, 'Fenerbahce Kupa Bardak', NULL, 249.90, 60),
(3, 2, 'Fenerbahce Anahtarlik', NULL, 99.90, 150);
GO

INSERT INTO Musteriler (AdSoyad, Telefon, Email) VALUES
('Ahmet Yilmaz', '0532 111 22 33', 'ahmet@mail.com'),
('Elif Demir', '0533 444 55 66', 'elif@mail.com'),
('Mehmet Kaya', '0542 777 88 99', 'mehmet@mail.com');
GO

INSERT INTO Personeller (AdSoyad, Gorev, Telefon) VALUES
('Burak Aslan', 'Satis Danismani', '0530 555 66 77'),
('Zeynep Koc', 'Kasa Sorumlusu', '0531 888 99 00');
GO

-- Bir siparis olusturup detay + odeme ekleyelim (triggerlar calisacak)
EXEC sp_SiparisEkle @MusteriID = 1, @PersonelID = 1, @Durum = 'Hazirlaniyor';
GO

EXEC sp_SiparisDetayEkle @SiparisID = 1, @UrunID = 1, @Adet = 2;
EXEC sp_SiparisDetayEkle @SiparisID = 1, @UrunID = 4, @Adet = 1;
GO

EXEC sp_OdemeEkle @SiparisID = 1, @OdemeYontemi = 'Kredi Karti', @Tutar = 5399.70;
GO

EXEC sp_SiparisEkle @MusteriID = 2, @PersonelID = 2, @Durum = 'Hazirlaniyor';
GO
EXEC sp_SiparisDetayEkle @SiparisID = 2, @UrunID = 3, @Adet = 1;
EXEC sp_OdemeEkle @SiparisID = 2, @OdemeYontemi = 'Nakit', @Tutar = 2599.90;
GO

-- Imza Gunleri kategorisi ve 4 futbolcu
INSERT INTO Kategoriler (KategoriAdi, Aciklama) VALUES ('Imza Gunleri', 'Futbolcu imza etkinlikleri');
GO

INSERT INTO ImzaGunleri (KategoriID, OyuncuAdi, EtkinlikTarihi, Aciklama) VALUES
((SELECT TOP 1 KategoriID FROM Kategoriler WHERE KategoriAdi = 'Imza Gunleri'), 'Mason Greenwod', '2027-01-10', 'Fenerium imza gunu'),
((SELECT TOP 1 KategoriID FROM Kategoriler WHERE KategoriAdi = 'Imza Gunleri'), N'Ngolo Kante',   '2027-01-20', 'Fenerium imza gunu'),
((SELECT TOP 1 KategoriID FROM Kategoriler WHERE KategoriAdi = 'Imza Gunleri'), 'Marco Asansio',  '2027-02-20', 'Fenerium imza gunu'),
((SELECT TOP 1 KategoriID FROM Kategoriler WHERE KategoriAdi = 'Imza Gunleri'), 'Archie Brown',   '2027-02-26', 'Fenerium imza gunu');
GO


