USE FeneriumDB;
GO

-- ==========================================================
-- 15) FENERIUM MAGAZASI - MANTIKLI / GERCEKCI VERI SETI
-- Not: Mevcut verileri yeniden uretmek icin once bagimli tablolar temizlenir.
--     (Imza Gunleri korunur; en sonda tarih/isimler tekrar kontrol edilir.)
-- ==========================================================

SET NOCOUNT ON;

-- Once bagimli tablolar
DELETE FROM Odemeler;
DELETE FROM SiparisDetay;
DELETE FROM Siparisler;
DELETE FROM ImzaGunleri;
DELETE FROM Urunler;
DELETE FROM Musteriler;
DELETE FROM Personeller;
DELETE FROM Tedarikciler;
DELETE FROM Kategoriler;
DBCC CHECKIDENT ('Odemeler', RESEED, 0);
DBCC CHECKIDENT ('SiparisDetay', RESEED, 0);
DBCC CHECKIDENT ('Siparisler', RESEED, 0);
DBCC CHECKIDENT ('ImzaGunleri', RESEED, 0);
DBCC CHECKIDENT ('Urunler', RESEED, 0);
DBCC CHECKIDENT ('Musteriler', RESEED, 0);
DBCC CHECKIDENT ('Personeller', RESEED, 0);
DBCC CHECKIDENT ('Tedarikciler', RESEED, 0);
DBCC CHECKIDENT ('Kategoriler', RESEED, 0);
GO

-- 1) Kategoriler (Fenerium reyonlari)
INSERT INTO Kategoriler (KategoriAdi, Aciklama) VALUES
(N'Forma',           N'Erkek, kadin ve cocuk sezon formalari'),
(N'Antrenman',       N'Antrenman ve egzersiz urunleri'),
(N'Taraftar',        N'Atki, bere, sall, bayrak gibi taraftar urunleri'),
(N'Aksesuar',        N'Anahtarlik, bardak, telefon kilifi, defter'),
(N'Hediye',          N'Hediye setleri ve kisiye ozel urunler'),
(N'Imza Gunleri',    N'Futbolcu imza etkinlikleri');
GO

-- 2) Tedarikciler (gercek marka/uretici mantigi)
INSERT INTO Tedarikciler (FirmaAdi, YetkiliKisi, Telefon) VALUES
(N'Puma Turkiye',        N'Ali Yildiz',   N'0212 338 88 00'),
(N'Fenerium',           N'Magaza Mudu',  N'0216 555 10 10'),
(N'Taraftar Tekstil',    N'Ayse Demir',   N'0216 444 22 22'),
(N'Lisansli Urun A.S.',  N'Mehmet Oz',    N'0312 222 44 44');
GO

-- 3) Urunler (Fenerium'da satilan urun cesitleri + mantikli fiyatlar)
INSERT INTO Urunler
(KategoriID, TedarikciID, UrunAdi, Beden, Fiyat, StokAdet, AktifMi,
 UrunKodu, Sezon, Cinsiyet, Renk, IndirimOrani, MinStokAdet, MagazaBolumu, SatisFiyati)
VALUES
-- Formalar
(1, 1, N'Fenerbahce Ic Saha Formasi 25/26', N'M',  2799.90, 48, 1, N'FB-FORM-IC-M',   N'2025-2026', N'Erkek',  N'Sari-Lacivert', 0,    10, N'Forma Kati', 2799.90),
(1, 1, N'Fenerbahce Ic Saha Formasi 25/26', N'L',  2799.90, 52, 1, N'FB-FORM-IC-L',   N'2025-2026', N'Erkek',  N'Sari-Lacivert', 0,    10, N'Forma Kati', 2799.90),
(1, 1, N'Fenerbahce Deplasman Formasi 25/26', N'M', 2699.90, 34, 1, N'FB-FORM-DEP-M',  N'2025-2026', N'Erkek',  N'Beyaz',          0,     8, N'Forma Kati', 2699.90),
(1, 1, N'Fenerbahce Ucuncu Forma 25/26',    N'L',  2499.90, 22, 1, N'FB-FORM-UC-L',   N'2025-2026', N'Erkek',  N'Lacivert',       10,    6, N'Forma Kati', 2249.91),
(1, 1, N'Fenerbahce Kadin Formasi 25/26',   N'S',  2599.90, 18, 1, N'FB-FORM-KAD-S',  N'2025-2026', N'Kadin',  N'Sari',           0,     6, N'Forma Kati', 2599.90),
(1, 1, N'Fenerbahce Cocuk Formasi 25/26',   N'12', 2199.90, 30, 1, N'FB-FORM-COC-12', N'2025-2026', N'Cocuk',  N'Sari-Lacivert', 0,     8, N'Forma Kati', 2199.90),
(1, 1, N'Fenerbahce Kaleci Formasi',        N'XL', 2899.90, 12, 1, N'FB-FORM-KAL-XL', N'2025-2026', N'Erkek',  N'Siyah',          15,    4, N'Forma Kati', 2464.92),
-- Antrenman
(2, 1, N'Fenerbahce Antrenman Ti-sort',     N'L',  1699.90, 40, 1, N'FB-ANT-TS-L',    N'2025-2026', N'Erkek',  N'Lacivert',       0,    10, N'Antrenman Bolumu', 1699.90),
(2, 1, N'Fenerbahce Esofman Pantolon',      N'M',  1899.90, 26, 1, N'FB-ANT-EP-M',    N'2025-2026', N'Erkek',  N'Siyah',          0,     8, N'Antrenman Bolumu', 1899.90),
(2, 1, N'Fenerbahce Antrenman Atleti',      N'M',  1199.90, 55, 1, N'FB-ANT-AT-M',    N'2025-2026', N'Unisex', N'Beyaz',          0,    12, N'Antrenman Bolumu', 1199.90),
-- Taraftar
(3, 3, N'Fenerbahce Atki',                  NULL, 449.90, 120, 1, N'FB-TAR-ATKI-1',  NULL,         N'Unisex', N'Sari-Lacivert', 0,    20, N'Taraftar Kati', 449.90),
(3, 3, N'Fenerbahce Bere',                  NULL, 349.90, 90,  1, N'FB-TAR-BERE-1',  NULL,         N'Unisex', N'Lacivert',       0,    15, N'Taraftar Kati', 349.90),
(3, 3, N'Fenerbahce Sali',                  NULL, 599.90, 45,  1, N'FB-TAR-SAL-1',   N'2025-2026', N'Unisex', N'Sari',           0,    10, N'Taraftar Kati', 599.90),
(3, 3, N'Fenerbahce Bayrak',                NULL, 299.90, 70,  1, N'FB-TAR-BAY-1',   NULL,         N'Unisex', N'Sari-Lacivert', 0,    15, N'Taraftar Kati', 299.90),
(3, 3, N'Fenerbahce Dantel Atki',           NULL, 399.90, 60,  1, N'FB-TAR-DANT-1',  NULL,         N'Kadin',  N'Beyaz',          0,    10, N'Taraftar Kati', 399.90),
-- Aksesuar
(4, 4, N'Fenerbahce Anahtarlik',            NULL, 129.90, 200, 1, N'FB-AKS-ANA-1',   NULL,         N'Unisex', N'Lacivert',       0,    30, N'Hediye Reyonu', 129.90),
(4, 4, N'Fenerbahce Kupa Bardak',           NULL, 249.90, 100, 1, N'FB-AKS-BAR-1',   NULL,         N'Unisex', N'Sari',           0,    20, N'Hediye Reyonu', 249.90),
(4, 4, N'Fenerbahce Telefon Kilifi',        NULL, 349.90, 85,  1, N'FB-AKS-KIL-1',   NULL,         N'Unisex', N'Siyah',          5,    15, N'Hediye Reyonu', 332.41),
(4, 4, N'Fenerbahce Defter',                NULL, 149.90, 140, 1, N'FB-AKS-DEF-1',   NULL,         N'Unisex', N'Cok Renkli',     0,    25, N'Hediye Reyonu', 149.90),
(4, 4, N'Fenerbahce Kopri',                 NULL, 199.90, 110, 1, N'FB-AKS-KOP-1',   NULL,         N'Unisex', N'Lacivert',       0,    20, N'Hediye Reyonu', 199.90),
-- Hediye
(5, 2, N'Fenerbahce Hediye Seti',           NULL, 999.90, 35,  1, N'FB-HED-SET-1',   NULL,         N'Unisex', N'Cok Renkli',     10,    8, N'Hediye Reyonu', 899.91),
(5, 2, N'Fenerbahce Imzali Forma',          N'L',  3999.90, 5,  1, N'FB-HED-IMZ-1',   N'2025-2026', N'Erkek',  N'Sari-Lacivert', 0,     2, N'Imza Kosesi', 3999.90);
GO

-- 4) Musteriler (gercekci isimler ve sehirler)
INSERT INTO Musteriler (AdSoyad, Telefon, Email, Sehir, DogumTarihi, UyelikSeviyesi, Instagram, KayitTarihi)
VALUES
(N'Ahmet Yilmaz',  N'0532 411 22 33', N'ahmet.yilmaz@mail.com',  N'Istanbul', '1990-05-12', N'Altin',     N'@ahmetfb',    '2024-03-12'),
(N'Elif Demir',    N'0533 522 33 44', N'elif.demir@mail.com',    N'Ankara',   '1995-08-23', N'Gumus',     N'@eliffb',     '2024-06-04'),
(N'Mehmet Kaya',   N'0542 633 44 55', N'mehmet.kaya@mail.com',   N'Izmir',    '1988-03-07', N'Standart',  N'@mehmetfb',   '2024-09-19'),
(N'Deniz Celik',   N'0534 744 55 66', N'deniz.celik@mail.com',   N'Bursa',    '2001-11-02', N'Altin',     N'@denizfb',    '2025-01-08'),
(N'Cemre Aydin',   N'0535 855 66 77', N'cemre.aydin@mail.com',   N'Antalya',  '1998-07-14', N'Gumus',     N'@cemrefb',    '2025-02-25'),
(N'Burak Sahin',   N'0536 966 77 88', N'burak.sahin@mail.com',   N'Kocaeli',  '1992-12-30', N'Standart',  N'@burakfb',    '2025-05-17'),
(N'Zeynep Arslan', N'0537 177 88 99', N'zeynep.arslan@mail.com', N'Adana',    '1999-04-18', N'Altin',     N'@zeynefb',    '2025-08-03'),
(N'Can Ozturk',    N'0538 288 99 00', N'can.ozturk@mail.com',    N'Trabzon',  '1986-09-21', N'Gumus',     N'@canfb',      '2025-11-11'),
(N'Selin Koc',     N'0539 399 00 11', N'selin.koc@mail.com',     N'Eskisehir','2003-02-05', N'Standart',  N'@selinfb',    '2026-01-15'),
(N'Emre Dogan',    N'0540 400 11 22', N'emre.dogan@mail.com',    N'Samsun',   '1994-06-28', N'Altin',     N'@emrefb',     '2026-03-22');
GO

-- 5) Personeller (magaza calisanlari)
INSERT INTO Personeller (AdSoyad, Gorev, Telefon, IseGirisTarihi, Uzmanlik)
VALUES
(N'Burak Aslan',   N'Magaza Muduru',       N'0530 111 22 33', '2020-06-01', N'Magaza operasyonlari'),
(N'Zeynep Koc',    N'Kasa Sorumlusu',      N'0531 222 33 44', '2021-03-15', N'Odeme ve kasa'),
(N'Mert Yilmaz',   N'Satis Danismani',     N'0532 333 44 55', '2022-09-10', N'Forma ve urun danismanligi'),
(N'Selin Aksoy',   N'Satis Danismani',     N'0533 444 55 66', '2023-02-20', N'Taraftar urunleri'),
(N'Kerem Demir',   N'Depo Sorumlusu',      N'0534 555 66 77', '2022-11-05', N'Stok ve sevkiyat'),
(N'Elif Kurt',     N'Musteri Hizmetleri',  N'0535 666 77 88', '2024-01-08', N'Iade ve destek');
GO

-- 6) Imza Gunleri (istenen 4 futbolcu, yaklasan sezon 2027)
INSERT INTO ImzaGunleri (KategoriID, OyuncuAdi, EtkinlikTarihi, Aciklama, Saat, Konum, Kapasite, Ucret)
VALUES
((SELECT KategoriID FROM Kategoriler WHERE KategoriAdi=N'Imza Gunleri'), N'Mason Greenwod', '2027-01-10', N'Fenerium imza gunu - forma imzalatma', N'14:00', N'Fenerium Kadikoy Magazasi', 250, 0),
((SELECT KategoriID FROM Kategoriler WHERE KategoriAdi=N'Imza Gunleri'), N'Ngolo Kante',    '2027-01-20', N'Fenerium imza gunu - taraftar bulusmasi', N'15:00', N'Fenerium Kadikoy Magazasi', 250, 0),
((SELECT KategoriID FROM Kategoriler WHERE KategoriAdi=N'Imza Gunleri'), N'Marco Asansio',  '2027-02-20', N'Fenerium imza gunu - sezon etkinligi', N'14:30', N'Fenerium Kadikoy Magazasi', 200, 0),
((SELECT KategoriID FROM Kategoriler WHERE KategoriAdi=N'Imza Gunleri'), N'Archie Brown',   '2027-02-26', N'Fenerium imza gunu - genç taraftar gunu', N'16:00', N'Fenerium Kadikoy Magazasi', 200, 0);
GO
