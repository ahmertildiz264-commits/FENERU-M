USE FeneriumDB;
GO

-- Raporlar icin stored procedure'ler
-- (Not: View'lar zaten olusturuldu. Burada view'lar uzerinden SP ile veri cekiyoruz.
--  Boylece uygulama tarafinda sadece StoredProcedure tipi kullaniliyor.)

CREATE PROCEDURE sp_RaporUrunListesi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_UrunListesi ORDER BY UrunID DESC;
END
GO

CREATE PROCEDURE sp_RaporSiparisOzet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_SiparisOzet ORDER BY SiparisID DESC;
END
GO

CREATE PROCEDURE sp_RaporSiparisDetayli
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_SiparisDetayli ORDER BY DetayID DESC;
END
GO

CREATE PROCEDURE sp_RaporMusteriHarcama
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_MusteriHarcama ORDER BY ToplamHarcama DESC;
END
GO

CREATE PROCEDURE sp_RaporKategoriSatis
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_KategoriSatisOzeti ORDER BY ToplamCiro DESC;
END
GO

CREATE PROCEDURE sp_RaporEnPahaliUrun
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 UrunID, UrunAdi, Fiyat
    FROM Urunler
    ORDER BY Fiyat DESC;
END
GO

CREATE PROCEDURE sp_RaporEnCokSatanMusteri
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 m.MusteriID, m.AdSoyad, SUM(d.Adet) AS ToplamAdet
    FROM Musteriler m
    INNER JOIN Siparisler s ON s.MusteriID = m.MusteriID
    INNER JOIN SiparisDetay d ON d.SiparisID = s.SiparisID
    GROUP BY m.MusteriID, m.AdSoyad
    ORDER BY ToplamAdet DESC;
END
GO

CREATE PROCEDURE sp_RaporStokAzalan
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UrunID, UrunAdi, StokAdet
    FROM Urunler
    WHERE StokAdet < 10
    ORDER BY StokAdet ASC;
END
GO

CREATE PROCEDURE sp_RaporOdemeOzet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_OdemeOzet ORDER BY OdemeID DESC;
END
GO
CREATE PROCEDURE sp_RaporImzaGunleri
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_ImzaGunleri ORDER BY EtkinlikTarihi;
END
GO
