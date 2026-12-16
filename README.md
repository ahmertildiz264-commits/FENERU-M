# Fenerium Mağaza Otomasyonu (VTYS Final Projesi)

Fenerbahçe Fenerium mağazası için hazırlanmış basit bir masaüstü otomasyon projesi.  
Veritabanı tarafı **MSSQL** üzerinde, arayüz tarafı **C# .NET Framework (WinForms)** ile geliştirildi.

Projenin amacı; tabloları ilişkili bir veritabanı üzerinde tutmak, CRUD işlemlerini stored procedure ile yapmak ve bunu bir otomasyon ekranına bağlamaktır.

## Projede Neler Var?

- 9 adet ilişkili tablo
- Her tablo için 4 stored procedure (Ekle / Listele / Güncelle / Sil) = 36 CRUD SP
- View'lar (select sorguları view olarak hazırlandı)
- Trigger'lar (stok/toplam güncelleme + ödeme eklendiğinde sipariş durumu güncelleme)
- Index tanımları
- Özel rapor sorguları (en pahalı ürün, en çok alışveriş yapan müşteri vb.)
- C# WinForms otomasyonu (veritabanı işlemleri `CommandType.StoredProcedure` ile yapılıyor, form tarafında query yok)

## Veritabanı Tabloları ve İlişkiler (9 Tablo)

- **Kategoriler** (1) -> (N) **Urunler**
- **Tedarikciler** (1) -> (N) **Urunler**
- **Musteriler** (1) -> (N) **Siparisler**
- **Personeller** (1) -> (N) **Siparisler**
- **Siparisler** (1) -> (N) **SiparisDetay**
- **Urunler** (1) -> (N) **SiparisDetay**
- **Siparisler** (1) -> (N) **Odemeler**
- **Kategoriler** (1) -> (N) **ImzaGunleri** (futbolcu imza günleri)

Tüm tablolar FK üzerinden birbirine bağlıdır (ürün; kategori+tedarikçiye bağlı, sipariş; müşteri+personele bağlı, detay; sipariş+ürüne bağlı, ödeme; siparişe bağlı, imza günleri; kategoriye bağlı).

```
Kategoriler  1---N  Urunler  N---1  Tedarikciler
                      1
                      |
                      N
Musteriler 1---N  Siparisler  N---1 Personeller
                  1     1
                  |     |
                  N     N
           SiparisDetay  Odemeler

Kategoriler 1---N ImzaGunleri
```

> SSMS tarafında Database Diagrams kısmından da diyagram oluşturulup aynı ilişkiler görülebilir.

## Klasör Yapısı

```
.
├── Final_Proje/
│   ├── Final_Proje.sln
│   └── Final_Proje/
│       ├── App.config
│       ├── Db.cs
│       ├── MainForm.cs
│       ├── Program.cs
│       └── Final_Proje.csproj
└── README.md
```

## Kurulum (Adım Adım)

### 1) Veritabanı (MSSQL / SSMS)

`FeneriumDB` veritabanı SQL Server üzerinde oluşturulmuştur:

- 9 ilişkili tablo, 36 CRUD stored procedure, 10 view, 4 trigger ve index tanımları mevcuttur.
- Tablolar gerçekçi Fenerium verileriyle doldurulmuştur (22 ürün, 10 müşteri, 6 personel, 12 sipariş, 4 imza günü).
- Veritabanı kurulum scriptleri bu repoya dahil edilmemiştir; SQL tarafı SSMS üzerinden yönetilmektedir.

### 2) Otomasyonu çalıştırma (C# / Visual Studio)

1. `Final_Proje/Final_Proje.sln` dosyasını Visual Studio ile aç.
2. `App.config` içinde iki bağlantı cümlesi var; önce `localhost`, çalışmazsa `localhost\SQLEXPRESS` otomatik denenir:

```xml
connectionString="Data Source=localhost;Initial Catalog=FeneriumDB;Integrated Security=True;TrustServerCertificate=True"
```

- Windows Authentication kullanılır, şifre yok.
- Kendi makinenizde instance adı farklıysa sadece `Data Source` kısmını değiştirmeniz yeterli.

3. `Start` diyerek projeyi çalıştır.

## Uygulama Özellikleri

Uygulamada sekmeler halinde:
- **Kategoriler / Tedarikçiler / Ürünler / Müşteriler / Personeller / Siparişler / Sipariş Detay / Ödemeler / İmza Günleri**: Her biri için Listele, Ekle, Güncelle, Sil butonları var. (Hepsi stored procedure üzerinden çalışır.)
- **Raporlar / Sorgular**: View ve özel sorguların sonuçlarını gösterir.

Not: Sipariş detayı eklendiğinde/silindiğinde trigger sayesinde ürün stoğu ve sipariş toplam tutarı otomatik güncellenir. Ödeme eklendiğinde sipariş durumu "Odeme Alindi" olarak güncellenir.

### Fenerium Mağaza Dizaynı

Tablolar gerçek mağaza mantığına göre zenginleştirildi:

- Ürünlerde `UrunKodu`, `Sezon`, `Renk`, `Beden`, `Cinsiyet`, `IndirimOrani`, `SatisFiyati`, `MagazaBolumu` (Forma Katı / Taraftar Katı / Hediye Reyonu), `MinStokAdet`
- Müşterilerde `Sehir`, `UyelikSeviyesi`, `Instagram`, `DogumTarihi`
- Personellerde `Uzmanlik`, `IseGirisTarihi`
- Siparişlerde `Kanal` (Mağaza/Online), `KargoFirmasi`, `KargoTakipNo`, `SiparisNotu`
- Ödemelerde `KartSon4`, `IslemNo`
- İmza günlerinde `Saat`, `Konum`, `Kapasite`, `Ucret`

İmza günleri (10 Ocak - 20 Ocak - 20 Şubat - 26 Şubat, yaklaşan sezon 2027):
Mason Greenwod, Ngolo Kante, Marco Asansio, Archie Brown — Fenerium Kadıköy Mağazası.

Bu alanlar hem SSMS tablolarında hem de uygulama ekranlarındaki grid'lerde görünür. Ek raporlar: **Mağaza Özeti**, **Müşteri Detay**, **Personel Detay**.

### Gerçekçi Veri Seti

`15_FeneriumGercekciVeriSeti.sql` + `16_FeneriumSiparisVeriSeti.sql` çalıştırıldığında tablolar şu mantıkla dolar:

- **6 kategori:** Forma, Antrenman, Taraftar, Aksesuar, Hediye, İmza Günleri
- **4 tedarikçi:** Puma Türkiye, Fenerium, Taraftar Tekstil, Lisanslı Ürün A.Ş.
- **22 ürün:** sezon formaları, deplasman/üçüncü forma, kaleci forması, kadın/çocuk forma, antrenman ürünleri, atkı/bere/şal/bayrak, bardak/anahtarlık/kılıf/defter, hediye seti ve imzalı forma
- **10 müşteri:** farklı şehir, üyelik seviyesi, telefon/e-posta/Instagram ve kayıt tarihi
- **6 personel:** müdür, kasa, satış danışmanı, depo, müşteri hizmetleri ve uzmanlık alanları
- **12 sipariş:** mağaza/online kanalları, kargo bilgileri, sipariş notları ve durumlar (Hazırlanıyor / Ödeme Alındı / Kargoda / Tamamlandı)
- **Sipariş detayları ve ödemeler:** stok ve sipariş toplamları trigger'larla otomatik güncellenir; negatif stok oluşmaz

Özet rapor örneği: 22 ürün, 1366 toplam stok, 10 müşteri, 12 sipariş, 4 imza günü.

## Stored Procedure Listesi

Her tabloda 4 adet CRUD prosedürü bulunur:

| Tablo | Ekle | Listele | Güncelle | Sil |
|---|---|---|---|---|
| Kategoriler | `sp_KategoriEkle` | `sp_KategoriListele` | `sp_KategoriGuncelle` | `sp_KategoriSil` |
| Tedarikciler | `sp_TedarikciEkle` | `sp_TedarikciListele` | `sp_TedarikciGuncelle` | `sp_TedarikciSil` |
| Urunler | `sp_UrunEkle` | `sp_UrunListele` | `sp_UrunGuncelle` | `sp_UrunSil` |
| Musteriler | `sp_MusteriEkle` | `sp_MusteriListele` | `sp_MusteriGuncelle` | `sp_MusteriSil` |
| Personeller | `sp_PersonelEkle` | `sp_PersonelListele` | `sp_PersonelGuncelle` | `sp_PersonelSil` |
| Siparisler | `sp_SiparisEkle` | `sp_SiparisListele` | `sp_SiparisGuncelle` | `sp_SiparisSil` |
| SiparisDetay | `sp_SiparisDetayEkle` | `sp_SiparisDetayListele` | `sp_SiparisDetayGuncelle` | `sp_SiparisDetaySil` |
| Odemeler | `sp_OdemeEkle` | `sp_OdemeListele` | `sp_OdemeGuncelle` | `sp_OdemeSil` |
| ImzaGunleri | `sp_ImzaGunuEkle` | `sp_ImzaGunuListele` | `sp_ImzaGunuGuncelle` | `sp_ImzaGunuSil` |

Ek olarak raporlar için: `sp_RaporMagazaOzet`, `sp_RaporMusteriDetay`, `sp_RaporPersonelDetay`, `sp_RaporUrunListesi`, `sp_RaporSiparisOzet`, `sp_RaporSiparisDetayli`, `sp_RaporMusteriHarcama`, `sp_RaporKategoriSatis`, `sp_RaporOdemeOzet`, `sp_RaporImzaGunleri`, `sp_RaporEnPahaliUrun`, `sp_RaporEnCokSatanMusteri`, `sp_RaporStokAzalan`.

## View Listesi

- `vw_UrunListesi`
- `vw_SiparisOzet`
- `vw_SiparisDetayli`
- `vw_MusteriHarcama`
- `vw_KategoriSatisOzeti`
- `vw_OdemeOzet`
- `vw_ImzaGunleri`
- `vw_MusteriDetay`
- `vw_PersonelDetay`
- `vw_MagazaOzet`

## Trigger ve Index

- `trg_SiparisDetayEklendi` : detay eklenince stok düşer, sipariş toplamı güncellenir.
- `trg_SiparisDetaySilindi` : detay silinince stok geri eklenir, toplam güncellenir.
- `trg_SiparisDetayGuncellendi` : detay güncellenince stok/toplam düzeltilir.
- `trg_OdemeEklendi` : ödeme girilince sipariş durumu "Odeme Alindi" olur.

Indexler: `IX_Urunler_KategoriID`, `IX_Urunler_TedarikciID`, `IX_Siparisler_MusteriID`, `IX_Siparisler_PersonelID`, `IX_SiparisDetay_SiparisID`, `IX_SiparisDetay_UrunID`, `IX_Odemeler_SiparisID`, `IX_Urunler_UrunAdi`, `IX_ImzaGunleri_KategoriID`.

## Notlar (Teslim için)

- Uygulama tarafında SQL sorgusu yazılmadı, tüm işlemler stored procedure üzerinden çağrılıyor.
- Sunumdan önce SSMS'de Tables / Views / Stored Procedures / Database Diagrams klasörlerinin açık olması faydalı olur.
- GitHub için en az 3 commit ve farklı günlerde atılması gerekiyor (bu kısım repo geçmişine bağlı).

## Ekran Görüntüsü

> Uygulamayı çalıştırdıktan sonra buraya ekran görüntüsü eklenebilir.



