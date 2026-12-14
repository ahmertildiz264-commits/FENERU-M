USE FeneriumDB;
GO

-- 9) Imza Gunleri (Fenerium imza etkinlikleri)
CREATE TABLE ImzaGunleri (
    ImzaID INT IDENTITY(1,1) PRIMARY KEY,
    KategoriID INT NOT NULL,
    OyuncuAdi NVARCHAR(80) NOT NULL,
    EtkinlikTarihi DATE NOT NULL,
    Aciklama NVARCHAR(200) NULL,
    CONSTRAINT FK_ImzaGunleri_Kategoriler FOREIGN KEY (KategoriID)
        REFERENCES Kategoriler(KategoriID)
);
GO

CREATE NONCLUSTERED INDEX IX_ImzaGunleri_KategoriID ON ImzaGunleri(KategoriID);
GO

