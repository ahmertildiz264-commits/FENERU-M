USE FeneriumDB;
GO

-- =========================
-- IMZA GUNLERI CRUD
-- =========================
CREATE PROCEDURE sp_ImzaGunuEkle
    @KategoriID INT,
    @OyuncuAdi NVARCHAR(80),
    @EtkinlikTarihi DATE,
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO ImzaGunleri (KategoriID, OyuncuAdi, EtkinlikTarihi, Aciklama)
    VALUES (@KategoriID, @OyuncuAdi, @EtkinlikTarihi, @Aciklama);
END
GO

CREATE PROCEDURE sp_ImzaGunuListele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.ImzaID, i.KategoriID, k.KategoriAdi, i.OyuncuAdi, i.EtkinlikTarihi, i.Aciklama
    FROM ImzaGunleri i
    INNER JOIN Kategoriler k ON k.KategoriID = i.KategoriID
    ORDER BY i.EtkinlikTarihi;
END
GO

CREATE PROCEDURE sp_ImzaGunuGuncelle
    @ImzaID INT,
    @KategoriID INT,
    @OyuncuAdi NVARCHAR(80),
    @EtkinlikTarihi DATE,
    @Aciklama NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ImzaGunleri
    SET KategoriID = @KategoriID,
        OyuncuAdi = @OyuncuAdi,
        EtkinlikTarihi = @EtkinlikTarihi,
        Aciklama = @Aciklama
    WHERE ImzaID = @ImzaID;
END
GO

CREATE PROCEDURE sp_ImzaGunuSil
    @ImzaID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM ImzaGunleri WHERE ImzaID = @ImzaID;
END
GO

