USE FeneriumDB;
GO

-- Trigger 1: Siparis detayi eklenince stok dussun ve siparis toplami guncellensin
CREATE TRIGGER trg_SiparisDetayEklendi
ON SiparisDetay
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE u
    SET u.StokAdet = u.StokAdet - i.Adet
    FROM Urunler u
    INNER JOIN inserted i ON i.UrunID = u.UrunID;

    UPDATE s
    SET s.ToplamTutar = (
        SELECT SUM(d.Adet * d.BirimFiyat)
        FROM SiparisDetay d
        WHERE d.SiparisID = s.SiparisID
    )
    FROM Siparisler s
    INNER JOIN inserted i ON i.SiparisID = s.SiparisID;
END
GO

-- Trigger 2: Siparis detayi silinirse stok geri eklensin ve toplam guncellensin
CREATE TRIGGER trg_SiparisDetaySilindi
ON SiparisDetay
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE u
    SET u.StokAdet = u.StokAdet + d.Adet
    FROM Urunler u
    INNER JOIN deleted d ON d.UrunID = u.UrunID;

    UPDATE s
    SET s.ToplamTutar = ISNULL((
        SELECT SUM(x.Adet * x.BirimFiyat)
        FROM SiparisDetay x
        WHERE x.SiparisID = s.SiparisID
    ), 0)
    FROM Siparisler s
    INNER JOIN deleted d ON d.SiparisID = s.SiparisID;
END
GO

-- Trigger 3: Detay guncellenirse stok ve toplam duzelt
CREATE TRIGGER trg_SiparisDetayGuncellendi
ON SiparisDetay
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE u
    SET u.StokAdet = u.StokAdet + d.Adet
    FROM Urunler u
    INNER JOIN deleted d ON d.UrunID = u.UrunID;

    UPDATE u
    SET u.StokAdet = u.StokAdet - i.Adet
    FROM Urunler u
    INNER JOIN inserted i ON i.UrunID = u.UrunID;

    UPDATE s
    SET s.ToplamTutar = ISNULL((
        SELECT SUM(x.Adet * x.BirimFiyat)
        FROM SiparisDetay x
        WHERE x.SiparisID = s.SiparisID
    ), 0)
    FROM Siparisler s
    WHERE s.SiparisID IN (SELECT SiparisID FROM inserted UNION SELECT SiparisID FROM deleted);
END
GO

-- Trigger 4: Odeme eklendiginde siparis durumunu 'Odeme Alindi' yap (ornek is kurali)
CREATE TRIGGER trg_OdemeEklendi
ON Odemeler
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE s
    SET s.Durum = 'Odeme Alindi'
    FROM Siparisler s
    INNER JOIN inserted i ON i.SiparisID = s.SiparisID;
END
GO
