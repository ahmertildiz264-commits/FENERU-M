USE FeneriumDB;
GO

-- ==========================================================
-- 16) GERCEKCI SIPARIS / DETAY / ODEME VERILERI
-- 15 numarali script'ten sonra calistirilir.
-- SiparisDetay trigger'lari stok ve ToplamTutar'i otomatik gunceller.
-- ==========================================================

SET NOCOUNT ON;

-- Siparisler
INSERT INTO Siparisler (MusteriID, PersonelID, SiparisTarihi, Durum, KargoFirmasi, KargoTakipNo, SiparisNotu, Kanal, ToplamTutar)
VALUES
(1, 3, '2026-01-05 10:30', N'Tamamlandi',    N'Yurtici Kargo', N'YK-100245', N'Hediye paketi istendi', N'Magaza',  0),
(2, 4, '2026-01-12 14:15', N'Kargoda',       N'Aras Kargo',    N'AR-200378', N'Kadin formasi, hediye', N'Online',  0),
(3, 3, '2026-01-20 11:00', N'Tamamlandi',    N'Yurtici Kargo', N'YK-100512', NULL,                    N'Magaza',  0),
(4, 5, '2026-02-03 16:45', N'Tamamlandi',    N'Hepsijet',      N'HJ-300912', N'Cocuk formasi',        N'Online',  0),
(5, 4, '2026-02-14 13:20', N'Tamamlandi',    N'Yurtici Kargo', N'YK-101004', N'Taraftar seti',       N'Magaza',  0),
(6, 3, '2026-03-02 09:50', N'Hazirlaniyor',  NULL,            NULL,        N'Antrenman urunleri',   N'Online',  0),
(7, 5, '2026-03-18 15:10', N'Tamamlandi',    N'Aras Kargo',    N'AR-201145', NULL,                    N'Magaza',  0),
(8, 6, '2026-04-06 12:05', N'Kargoda',       N'Hepsijet',      N'HJ-302221', N'Kaleci formasi',      N'Online',  0),
(9, 4, '2026-04-21 17:40', N'Tamamlandi',    N'Yurtici Kargo', N'YK-101778', NULL,                    N'Magaza',  0),
(10,3, '2026-05-10 10:00', N'Kargoda',       N'Aras Kargo',    N'AR-201990', N'Imzali forma',        N'Online',  0),
(1, 6, '2026-05-28 18:25', N'Tamamlandi',    N'Yurtici Kargo', N'YK-102310', NULL,                    N'Magaza',  0),
(4, 5, '2026-06-11 11:35', N'Odeme Alindi',  N'Hepsijet',      N'HJ-303120', N'Deplasman formasi',   N'Online',  0);
GO

-- Siparis detaylari (BirimFiyat = SatisFiyati)
INSERT INTO SiparisDetay (SiparisID, UrunID, Adet, BirimFiyat) VALUES
(1, 2, 1, 2799.90), (1, 11, 2, 449.90),
(2, 5, 1, 2599.90), (2, 15, 1, 399.90),
(3, 4, 1, 2249.91), (3, 16, 2, 129.90),
(4, 6, 1, 2199.90), (4, 18, 1, 332.41),
(5, 11, 3, 449.90), (5, 12, 2, 349.90), (5, 17, 2, 249.90),
(6, 8, 1, 1699.90), (6, 9, 1, 1899.90), (6, 10, 2, 1199.90),
(7, 13, 2, 599.90), (7, 14, 2, 299.90), (7, 21, 1, 899.91),
(8, 7, 1, 2464.92), (8, 20, 2, 199.90),
(9, 19, 2, 149.90), (9, 20, 1, 199.90), (9, 16, 3, 129.90),
(10,22, 1, 3999.90), (10,21, 1, 899.91),
(11,2, 1, 2799.90), (11,12, 1, 349.90),
(12,3, 1, 2699.90), (12,18, 1, 332.41), (12,15, 1, 399.90);
GO

-- Odeme kayitlari (trigger durumu 'Odeme Alindi' yapar; sonra asil duruma donduruyoruz)
INSERT INTO Odemeler (SiparisID, OdemeYontemi, Tutar, KartSon4, IslemNo)
SELECT SiparisID,
       CASE WHEN SiparisID % 2 = 0 THEN N'Kredi Karti' ELSE N'Havale' END,
       ToplamTutar,
       CASE WHEN SiparisID % 2 = 0 THEN RIGHT('000' + CAST(SiparisID AS NVARCHAR(3)), 4) ELSE NULL END,
       N'ISL-' + RIGHT('00000' + CAST(SiparisID AS NVARCHAR(5)), 5)
FROM Siparisler
WHERE SiparisID <> 6; -- hazirlaniyor siparisine odeme yok
GO

-- Asil siparis durumlarini geri yaz (odeme trigger'i hepsini 'Odeme Alindi' yapmistir)
UPDATE Siparisler SET Durum = N'Tamamlandi'   WHERE SiparisID IN (1,3,4,5,7,9,11);
UPDATE Siparisler SET Durum = N'Kargoda'      WHERE SiparisID IN (2,8,10);
UPDATE Siparisler SET Durum = N'Odeme Alindi' WHERE SiparisID = 12;
UPDATE Siparisler SET Durum = N'Hazirlaniyor' WHERE SiparisID = 6;
GO

-- Kontrol
SELECT s.SiparisID, s.SiparisTarihi, s.Durum, s.Kanal, s.ToplamTutar,
       (SELECT COUNT(*) FROM SiparisDetay d WHERE d.SiparisID=s.SiparisID) AS DetaySayisi,
       (SELECT COUNT(*) FROM Odemeler o WHERE o.SiparisID=s.SiparisID) AS OdemeSayisi
FROM Siparisler s
ORDER BY s.SiparisID;
GO
