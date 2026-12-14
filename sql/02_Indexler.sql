USE FeneriumDB;
GO

-- Indexing (performans icin)
CREATE NONCLUSTERED INDEX IX_Urunler_KategoriID ON Urunler(KategoriID);
GO
CREATE NONCLUSTERED INDEX IX_Urunler_TedarikciID ON Urunler(TedarikciID);
GO
CREATE NONCLUSTERED INDEX IX_Siparisler_MusteriID ON Siparisler(MusteriID);
GO
CREATE NONCLUSTERED INDEX IX_Siparisler_PersonelID ON Siparisler(PersonelID);
GO
CREATE NONCLUSTERED INDEX IX_SiparisDetay_SiparisID ON SiparisDetay(SiparisID);
GO
CREATE NONCLUSTERED INDEX IX_SiparisDetay_UrunID ON SiparisDetay(UrunID);
GO
CREATE NONCLUSTERED INDEX IX_Odemeler_SiparisID ON Odemeler(SiparisID);
GO
CREATE NONCLUSTERED INDEX IX_Urunler_UrunAdi ON Urunler(UrunAdi);
GO
-- ImzaGunleri index
CREATE NONCLUSTERED INDEX IX_ImzaGunleri_KategoriID ON ImzaGunleri(KategoriID);
GO
