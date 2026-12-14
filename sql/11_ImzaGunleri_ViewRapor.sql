USE FeneriumDB;
GO

-- View: Imza gunleri listesi
CREATE VIEW vw_ImzaGunleri
AS
SELECT i.ImzaID, k.KategoriAdi, i.OyuncuAdi, i.EtkinlikTarihi, i.Aciklama
FROM ImzaGunleri i
INNER JOIN Kategoriler k ON k.KategoriID = i.KategoriID;
GO

CREATE PROCEDURE sp_RaporImzaGunleri
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM vw_ImzaGunleri ORDER BY EtkinlikTarihi;
END
GO

