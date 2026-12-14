USE FeneriumDB;
GO

-- Fenerium magaza konseptine gore zenginlestirme
-- (Mevcut tablolara yeni kolonlar; veriler korunur)

-- Urunler: urun kodu, sezon, cinsiyet, beden, renk, indirim, min stok, magaza fiyati (fiyat zaten var)
IF COL_LENGTH('Urunler','UrunKodu') IS NULL ALTER TABLE Urunler ADD UrunKodu NVARCHAR(30) NULL;
GO
IF COL_LENGTH('Urunler','Sezon') IS NULL ALTER TABLE Urunler ADD Sezon NVARCHAR(20) NULL;
GO
IF COL_LENGTH('Urunler','Cinsiyet') IS NULL ALTER TABLE Urunler ADD Cinsiyet NVARCHAR(10) NULL;
GO
IF COL_LENGTH('Urunler','Renk') IS NULL ALTER TABLE Urunler ADD Renk NVARCHAR(30) NULL;
GO
IF COL_LENGTH('Urunler','IndirimOrani') IS NULL ALTER TABLE Urunler ADD IndirimOrani DECIMAL(5,2) NOT NULL DEFAULT 0;
GO
IF COL_LENGTH('Urunler','MinStokAdet') IS NULL ALTER TABLE Urunler ADD MinStokAdet INT NOT NULL DEFAULT 5;
GO
IF COL_LENGTH('Urunler','MagazaBolumu') IS NULL ALTER TABLE Urunler ADD MagazaBolumu NVARCHAR(50) NULL; -- Forma Katı, Aksesuar Katı vb.
GO
IF COL_LENGTH('Urunler','SatisFiyati') IS NULL ALTER TABLE Urunler ADD SatisFiyati DECIMAL(10,2) NULL;
GO

-- Musteriler: TC (opsiyonel),.twitter/Instagram, sehir, dogum tarihi, uyelik seviyesi
IF COL_LENGTH('Musteriler','Sehir') IS NULL ALTER TABLE Musteriler ADD Sehir NVARCHAR(50) NULL;
GO
IF COL_LENGTH('Musteriler','DogumTarihi') IS NULL ALTER TABLE Musteriler ADD DogumTarihi DATE NULL;
GO
IF COL_LENGTH('Musteriler','UyelikSeviyesi') IS NULL ALTER TABLE Musteriler ADD UyelikSeviyesi NVARCHAR(20) NOT NULL DEFAULT 'Standart';
GO
IF COL_LENGTH('Musteriler','Instagram') IS NULL ALTER TABLE Musteriler ADD Instagram NVARCHAR(50) NULL;
GO

-- Personeller: maas, ise giris, uzmanlik
IF COL_LENGTH('Personeller','IseGirisTarihi') IS NULL ALTER TABLE Personeller ADD IseGirisTarihi DATE NULL;
GO
IF COL_LENGTH('Personeller','Uzmanlik') IS NULL ALTER TABLE Personeller ADD Uzmanlik NVARCHAR(50) NULL;
GO

-- Siparisler: kargo firmasi, kargo takip, odeme durumu, indirim, not
IF COL_LENGTH('Siparisler','KargoFirmasi') IS NULL ALTER TABLE Siparisler ADD KargoFirmasi NVARCHAR(50) NULL;
GO
IF COL_LENGTH('Siparisler','KargoTakipNo') IS NULL ALTER TABLE Siparisler ADD KargoTakipNo NVARCHAR(50) NULL;
GO
IF COL_LENGTH('Siparisler','SiparisNotu') IS NULL ALTER TABLE Siparisler ADD SiparisNotu NVARCHAR(200) NULL;
GO
IF COL_LENGTH('Siparisler','Kanal') IS NULL ALTER TABLE Siparisler ADD Kanal NVARCHAR(20) NOT NULL DEFAULT 'Magaza'; -- Magaza / Online
GO

-- Odemeler: kart son 4 hane, islem no
IF COL_LENGTH('Odemeler','KartSon4') IS NULL ALTER TABLE Odemeler ADD KartSon4 NVARCHAR(4) NULL;
GO
IF COL_LENGTH('Odemeler','IslemNo') IS NULL ALTER TABLE Odemeler ADD IslemNo NVARCHAR(40) NULL;
GO

-- ImzaGunleri: saat, konum, kapasite, bilet/ucret
IF COL_LENGTH('ImzaGunleri','Saat') IS NULL ALTER TABLE ImzaGunleri ADD Saat NVARCHAR(10) NULL;
GO
IF COL_LENGTH('ImzaGunleri','Konum') IS NULL ALTER TABLE ImzaGunleri ADD Konum NVARCHAR(100) NULL;
GO
IF COL_LENGTH('ImzaGunleri','Kapasite') IS NULL ALTER TABLE ImzaGunleri ADD Kapasite INT NULL;
GO
IF COL_LENGTH('ImzaGunleri','Ucret') IS NULL ALTER TABLE ImzaGunleri ADD Ucret DECIMAL(10,2) NOT NULL DEFAULT 0;
GO
