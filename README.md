Fenerium Mağaza Otomasyonu (VTYS Dönem Projesi)

Fenerium mağazalarının ürün, stok, müşteri, sipariş ve imza günü süreçlerini takip etmek amacıyla geliştirdiğim masaüstü otomasyon projesidir. Veritabanı tarafında MSSQL, arayüz ve uygulama tarafında ise C# .NET Framework (WinForms) kullanılmıştır.
Projenin temel amacı; ilişkisel bir veritabanı mimarisi kurmak, uygulama tarafında doğrudan SQL sorgusu (inline query) yazmadan tüm işlemleri Stored Procedure yapısıyla yönetmek ve tetikleyiciler (Trigger) ile veri bütünlüğünü sağlamaktır.

Veritabanı Mimarisi ve İlişkiler

Sistem birbirine Foreign Key (FK) ile bağlı 11 ana tablo üzerine kuruludur:
• Kategoriler (1) → (N) Urunler
• Tedarikciler (1) → (N) Urunler
• Musteriler (1) → (N) Siparisler
• Personeller (1) → (N) Siparisler
• Siparisler (1) → (N) SiparisDetay
• Urunler (1) → (N) SiparisDetay
• Siparisler (1) → (N) Odemeler
• Kategoriler (1) → (N) ImzaGunleri
• Kategoriler (1) → (N) Kampanyalar
• Urunler (1) → (N) UrunYorumlari
• Musteriler (1) → (N) UrunYorumlari
Kodu Göster
Diyagram SVG'sini indir

Mağaza Yapısına Özel Alanlar

Tablolar oluşturulurken gerçek bir mağaza işleyişi baz alınarak detaylandırılmıştır:
• Ürünler: Ürün kodu, sezon, renk, beden, cinsiyet, indirim oranı, satış fiyatı, mağaza bölümü (Forma Katı, Taraftar Katı, Hediye Reyonu) ve kritik stok seviyesi (MinStokAdet).
• Müşteriler: Şehir, üyelik seviyesi, Instagram hesabı ve doğum tarihi.
• Personeller: Uzmanlık alanı ve işe giriş tarihi.
• Siparişler ve Ödemeler: Satış kanalı (Mağaza / Online), kargo firması, takip numarası, sipariş notu, kartın son 4 hanesi ve işlem numarası.
• İmza Günleri: Etkinlik saati, konum, kapasite ve katılım ücreti bilgileri (Kadıköy mağazasında planlanan Mason Greenwood, N'Golo Kanté, Marco Asensio ve Archie Brown etkinlikleri örnek veri olarak tanımlanmıştır).
• Kampanyalar: Kategoriye bağlı kampanya adı, indirim oranı, başlangıç/bitiş tarihi ve aktiflik durumu.
• Ürün Yorumları: Ürüne ve müşteriye bağlı puan (1-5), yorum metni, tarih ve onay durumu.

Öne Çıkan Teknik Özellikler

• 44 CRUD Stored Procedure: 11 tablonun tamamı için Ekle, Listele, Güncelle ve Sil prosedürleri ayrı ayrı yazılmıştır.
• 15 Rapor Prosedürü: En çok alışveriş yapan müşteriler, kritik stoğa düşen ürünler, kategori bazlı satışlar, kampanya/yorum listeleri ve mağaza genel özeti gibi analizler prosedürler üzerinden çekilir.
• 12 View: Sık kullanılan birleştirilmiş (JOIN) sorgular için görünüm tabloları oluşturulmuştur.
• 4 Trigger (Tetikleyici):
	• Sipariş detayı eklendiğinde, güncellendiğinde veya silindiğinde ilgili ürünün stoğu ve siparişin toplam tutarı otomatik hesaplanır (negatif stok oluşumu engellenir).
	• Ödeme kaydı girildiğinde siparişin durumu otomatik olarak "Ödeme Alındı" şeklinde güncellenir.
• Index Yapıları: İlişkili sütunlar ve ürün adı aramaları için performans indexleri tanımlanmıştır.

Proje Klasör Yapısı

Kodu Göster
Diyagram SVG'sini indir

Kurulum ve Çalıştırma


1. Veritabanı Kurulumu

Proje FeneriumDB isimli veritabanı üzerinde çalışmaktadır. Veritabanı oluşturma ve örnek veri (6 kategori, 4 tedarikçi, 22 ürün, 10 müşteri, 6 personel, 12 sipariş, 4 imza günü) scriptleri SSMS (SQL Server Management Studio) üzerinden çalıştırılarak veritabanı hazır hale getirilir.

2. Uygulamayı Başlatma

1. Final_Proje/Final_Proje.sln dosyasını Visual Studio ile açın.
2. App.config dosyasında bağlantı ayarları Windows Authentication kullanacak şekilde yapılandırılmıştır. Uygulama ilk olarak localhost, bağlanamazsa otomatik olarak localhost\SQLEXPRESS sunucusunu dener:xml
connectionString="Data Source=localhost;Initial Catalog=FeneriumDB;Integrated Security=True;TrustServerCertificate=True"
Kodu dikkatli kullanın.
(Farklı bir SQL Server instance adı kullanıyorsanız Data Source alanını kendi sunucu adınızla güncelleyebilirsiniz.)
3. Start butonuna basarak projeyi derleyip çalıştırabilirsiniz.

Veritabanı Nesneleri Özeti


Stored Procedure Listesi


Tablo	Ekle	Listele	Güncelle	Sil
Kategoriler
	sp_KategoriEkle	sp_KategoriListele	sp_KategoriGuncelle	sp_KategoriSil
Tedarikciler
	sp_TedarikciEkle	sp_TedarikciListele	sp_TedarikciGuncelle	sp_TedarikciSil
Urunler
	sp_UrunEkle	sp_UrunListele	sp_UrunGuncelle	sp_UrunSil
Musteriler
	sp_MusteriEkle	sp_MusteriListele	sp_MusteriGuncelle	sp_MusteriSil
Personeller
	sp_PersonelEkle	sp_PersonelListele	sp_PersonelGuncelle	sp_PersonelSil
Siparisler
	sp_SiparisEkle	sp_SiparisListele	sp_SiparisGuncelle	sp_SiparisSil
SiparisDetay
	sp_SiparisDetayEkle	sp_SiparisDetayListele	sp_SiparisDetayGuncelle	sp_SiparisDetaySil
Odemeler
	sp_OdemeEkle	sp_OdemeListele	sp_OdemeGuncelle	sp_OdemeSil
ImzaGunleri
	sp_ImzaGunuEkle	sp_ImzaGunuListele	sp_ImzaGunuGuncelle	sp_ImzaGunuSil
Kampanyalar
	sp_KampanyaEkle	sp_KampanyaListele	sp_KampanyaGuncelle	sp_KampanyaSil
UrunYorumlari
	sp_UrunYorumuEkle	sp_UrunYorumuListele	sp_UrunYorumuGuncelle	sp_UrunYorumuSil

Rapor Prosedürleri: sp_RaporMagazaOzet, sp_RaporMusteriDetay, sp_RaporPersonelDetay, sp_RaporUrunListesi, sp_RaporSiparisOzet, sp_RaporSiparisDetayli, sp_RaporMusteriHarcama, sp_RaporKategoriSatis, sp_RaporOdemeOzet, sp_RaporImzaGunleri, sp_RaporKampanyaListesi, sp_RaporUrunYorumListesi, sp_RaporEnPahaliUrun, sp_RaporEnCokSatanMusteri, sp_RaporStokAzalan.

View, Trigger ve Indexler

• View'lar: vw_UrunListesi, vw_SiparisOzet, vw_SiparisDetayli, vw_MusteriHarcama, vw_KategoriSatisOzeti, vw_OdemeOzet, vw_ImzaGunleri, vw_MusteriDetay, vw_PersonelDetay, vw_MagazaOzet, vw_KampanyaListesi, vw_UrunYorumListesi.
• Trigger'lar: trg_SiparisDetayEklendi, trg_SiparisDetaySilindi, trg_SiparisDetayGuncellendi, trg_OdemeEklendi.
• Indexler: IX_Urunler_KategoriID, IX_Urunler_TedarikciID, IX_Siparisler_MusteriID, IX_Siparisler_PersonelID, IX_SiparisDetay_SiparisID, IX_SiparisDetay_UrunID, IX_Odemeler_SiparisID, IX_Urunler_UrunAdi, IX_ImzaGunleri_KategoriID, IX_Kampanyalar_KategoriID, IX_Kampanyalar_Tarih, IX_UrunYorumlari_UrunID, IX_UrunYorumlari_MusteriID.

Uygulama Ekran Görüntüsü

(Uygulama çalıştırıldıktan sonra arayüz ekran görüntüleri bu alana eklenecektir.)