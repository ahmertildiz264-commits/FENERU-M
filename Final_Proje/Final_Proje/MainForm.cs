using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.Windows.Forms;

namespace Final_Proje
{
    /// <summary>
    /// Final Proje - Fenerium Magaza Otomasyonu
    /// Form tamamen kod ile kurulur (Designer kullanilmaz). Tum islemler stored procedure ile yapilir.
    /// </summary>
    public class MainForm : Form
    {
        private static readonly Color Sari = Color.FromArgb(255, 249, 226);
        private static readonly Color Lacivert = Color.FromArgb(12, 35, 84);

        private readonly Db _db = new Db();
        private readonly List<CrudPage> _sayfalar = new List<CrudPage>();
        private readonly string[] _raporSp =
        {
            "sp_RaporMagazaOzet",
            "sp_RaporUrunListesi",
            "sp_RaporSiparisOzet",
            "sp_RaporSiparisDetayli",
            "sp_RaporMusteriDetay",
            "sp_RaporPersonelDetay",
            "sp_RaporMusteriHarcama",
            "sp_RaporKategoriSatis",
            "sp_RaporOdemeOzet",
            "sp_RaporImzaGunleri",
            "sp_RaporKampanyaListesi",
            "sp_RaporUrunYorumListesi",
            "sp_RaporEnPahaliUrun",
            "sp_RaporEnCokSatanMusteri",
            "sp_RaporStokAzalan"
        };

        private ComboBox _raporCombo;
        private DataGridView _raporGrid;
        private SplitContainer _raporSplit;

        public MainForm()
        {
            Text = "Final Proje - Fenerium Mağaza Otomasyonu";
            Width = 1280;
            Height = 800;
            StartPosition = FormStartPosition.CenterScreen;
            MinimumSize = new Size(1050, 650);
            BackColor = Sari;
            Font = new Font("Segoe UI", 9F);

            TabControl tabs = new TabControl { Dock = DockStyle.Fill, BackColor = Sari };
            Controls.Add(tabs);

            SayfaEkle(tabs, "Kategoriler", "sp_KategoriListele", "sp_KategoriEkle", "sp_KategoriGuncelle", "sp_KategoriSil", "KategoriID",
                new Field("KategoriID", "Kategori ID", FieldKind.Text, readOnly: true),
                new Field("KategoriAdi", "Kategori Adı", required: true),
                new Field("Aciklama", "Açıklama"));

            SayfaEkle(tabs, "Tedarikçiler", "sp_TedarikciListele", "sp_TedarikciEkle", "sp_TedarikciGuncelle", "sp_TedarikciSil", "TedarikciID",
                new Field("TedarikciID", "Tedarikçi ID", FieldKind.Text, readOnly: true),
                new Field("FirmaAdi", "Firma Adı", required: true),
                new Field("YetkiliKisi", "Yetkili Kişi"),
                new Field("Telefon", "Telefon"));

            SayfaEkle(tabs, "Ürünler", "sp_UrunListele", "sp_UrunEkle", "sp_UrunGuncelle", "sp_UrunSil", "UrunID",
                new Field("UrunID", "Ürün ID", FieldKind.Text, readOnly: true),
                new Field("UrunKodu", "Ürün Kodu"),
                new Field("UrunAdi", "Ürün Adı", required: true),
                Combo("KategoriID", "Kategori", "sp_KategoriListele", "KategoriAdi", "KategoriID", true),
                Combo("TedarikciID", "Tedarikçi", "sp_TedarikciListele", "FirmaAdi", "TedarikciID", true),
                new Field("Beden", "Beden"),
                new Field("Renk", "Renk"),
                new Field("Sezon", "Sezon"),
                Liste("Cinsiyet", "Cinsiyet", new[] { "Erkek", "Kadin", "Cocuk", "Unisex" }),
                new Field("Fiyat", "Fiyat (₺)", FieldKind.Decimal, true),
                new Field("IndirimOrani", "İndirim (%)", FieldKind.Decimal),
                new Field("SatisFiyati", "Satış Fiyatı (₺)", FieldKind.Decimal),
                new Field("StokAdet", "Stok Adet", FieldKind.Number, true),
                new Field("MinStokAdet", "Min. Stok", FieldKind.Number),
                new Field("MagazaBolumu", "Mağaza Bölümü"),
                new Field("AktifMi", "Aktif", FieldKind.Check));

            SayfaEkle(tabs, "Müşteriler", "sp_MusteriListele", "sp_MusteriEkle", "sp_MusteriGuncelle", "sp_MusteriSil", "MusteriID",
                new Field("MusteriID", "Müşteri ID", FieldKind.Text, readOnly: true),
                new Field("AdSoyad", "Ad Soyad", required: true),
                new Field("Telefon", "Telefon"),
                new Field("Email", "E-posta"),
                new Field("Sehir", "Şehir"),
                new Field("DogumTarihi", "Doğum Tarihi (gg.aa.yyyy)", FieldKind.Date),
                Liste("UyelikSeviyesi", "Üyelik Seviyesi", new[] { "Standart", "Gumus", "Altin", "Platin" }),
                new Field("Instagram", "Instagram"));

            SayfaEkle(tabs, "Personeller", "sp_PersonelListele", "sp_PersonelEkle", "sp_PersonelGuncelle", "sp_PersonelSil", "PersonelID",
                new Field("PersonelID", "Personel ID", FieldKind.Text, readOnly: true),
                new Field("AdSoyad", "Ad Soyad", required: true),
                new Field("Gorev", "Görev"),
                new Field("Uzmanlik", "Uzmanlık"),
                new Field("Telefon", "Telefon"),
                new Field("IseGirisTarihi", "İşe Giriş (gg.aa.yyyy)", FieldKind.Date));

            SayfaEkle(tabs, "Siparişler", "sp_SiparisListele", "sp_SiparisEkle", "sp_SiparisGuncelle", "sp_SiparisSil", "SiparisID",
                new Field("SiparisID", "Sipariş ID", FieldKind.Text, readOnly: true),
                Combo("MusteriID", "Müşteri", "sp_MusteriListele", "AdSoyad", "MusteriID", true),
                Combo("PersonelID", "Personel", "sp_PersonelListele", "AdSoyad", "PersonelID", true),
                Liste("Durum", "Durum", new[] { "Hazirlaniyor", "Odeme Alindi", "Kargoda", "Tamamlandi", "Iptal" }, true),
                Liste("Kanal", "Kanal", new[] { "Magaza", "Online" }),
                new Field("KargoFirmasi", "Kargo Firması"),
                new Field("KargoTakipNo", "Kargo Takip No"),
                new Field("SiparisNotu", "Sipariş Notu"));

            CrudPage detay = SayfaEkle(tabs, "Sipariş Detay", "sp_SiparisDetayListele", "sp_SiparisDetayEkle", "sp_SiparisDetayGuncelle", "sp_SiparisDetaySil", "DetayID",
                new Field("DetayID", "Detay ID", FieldKind.Text, readOnly: true),
                new Field("SiparisID", "Sipariş ID", FieldKind.Number, true),
                Combo("UrunID", "Ürün", "sp_UrunListele", "UrunAdi", "UrunID", true),
                new Field("Adet", "Adet", FieldKind.Number, true));
            detay.AddExtraButton("Siparişe Göre", () =>
            {
                int id;
                if (int.TryParse(detay.AlanOku("SiparisID"), out id)) detay.ListeyiFiltrele(id);
                else MessageBox.Show("Önce Sipariş ID gir.", "Uyarı");
            });
            detay.AddExtraButton("Tüm Detaylar", () => detay.ListeyiTemizle());

            SayfaEkle(tabs, "Ödemeler", "sp_OdemeListele", "sp_OdemeEkle", "sp_OdemeGuncelle", "sp_OdemeSil", "OdemeID",
                new Field("OdemeID", "Ödeme ID", FieldKind.Text, readOnly: true),
                new Field("SiparisID", "Sipariş ID", FieldKind.Number, true),
                Liste("OdemeYontemi", "Ödeme Yöntemi", new[] { "Nakit", "Kredi Karti", "Havale" }, true),
                new Field("Tutar", "Tutar (₺)", FieldKind.Decimal, true),
                new Field("KartSon4", "Kart Son 4"),
                new Field("IslemNo", "İşlem No"));

            SayfaEkle(tabs, "İmza Günleri", "sp_ImzaGunuListele", "sp_ImzaGunuEkle", "sp_ImzaGunuGuncelle", "sp_ImzaGunuSil", "ImzaID",
                new Field("ImzaID", "İmza ID", FieldKind.Text, readOnly: true),
                Combo("KategoriID", "Kategori", "sp_KategoriListele", "KategoriAdi", "KategoriID", true),
                new Field("OyuncuAdi", "Oyuncu Adı", required: true),
                new Field("EtkinlikTarihi", "Etkinlik Tarihi (gg.aa.yyyy)", FieldKind.Date, true),
                new Field("Saat", "Saat"),
                new Field("Konum", "Konum"),
                new Field("Kapasite", "Kapasite", FieldKind.Number),
                new Field("Ucret", "Ücret (₺)", FieldKind.Decimal),
                new Field("Aciklama", "Açıklama"));

            SayfaEkle(tabs, "Kampanyalar", "sp_KampanyaListele", "sp_KampanyaEkle", "sp_KampanyaGuncelle", "sp_KampanyaSil", "KampanyaID",
                new Field("KampanyaID", "Kampanya ID", FieldKind.Text, readOnly: true),
                Combo("KategoriID", "Kategori", "sp_KategoriListele", "KategoriAdi", "KategoriID", true),
                new Field("KampanyaAdi", "Kampanya Adı", required: true),
                new Field("Aciklama", "Açıklama"),
                new Field("IndirimOrani", "İndirim (%)", FieldKind.Decimal, true),
                new Field("BaslangicTarihi", "Başlangıç (gg.aa.yyyy)", FieldKind.Date, true),
                new Field("BitisTarihi", "Bitiş (gg.aa.yyyy)", FieldKind.Date, true),
                new Field("AktifMi", "Aktif", FieldKind.Check));

            SayfaEkle(tabs, "Ürün Yorumları", "sp_UrunYorumuListele", "sp_UrunYorumuEkle", "sp_UrunYorumuGuncelle", "sp_UrunYorumuSil", "YorumID",
                new Field("YorumID", "Yorum ID", FieldKind.Text, readOnly: true),
                Combo("UrunID", "Ürün", "sp_UrunListele", "UrunAdi", "UrunID", true),
                Combo("MusteriID", "Müşteri", "sp_MusteriListele", "AdSoyad", "MusteriID", true),
                new Field("Puan", "Puan (1-5)", FieldKind.Number, true),
                new Field("YorumMetni", "Yorum"),
                new Field("YorumTarihi", "Yorum Tarihi (gg.aa.yyyy)", FieldKind.Date),
                new Field("Onaylandi", "Onaylı", FieldKind.Check));

            tabs.TabPages.Add(RaporSayfasi());

            foreach (TabPage sayfa in tabs.TabPages)
            {
                sayfa.BackColor = Sari;
                sayfa.ForeColor = Lacivert;
                sayfa.Padding = new Padding(3);
            }

            Load += (s, e) => HepsiniYukle();
            Shown += (s, e) => SplitlariAyarla(); // SplitterDistance icin gercek boyut burada belli olur
        }

        private CrudPage SayfaEkle(TabControl tabs, string baslik, string listSp, string ekleSp,
            string guncelleSp, string silSp, string idKolon, params Field[] alanlar)
        {
            CrudPage sayfa = new CrudPage(_db, baslik, listSp, ekleSp, guncelleSp, silSp, idKolon, CombolarıYenile, alanlar);
            _sayfalar.Add(sayfa);
            tabs.TabPages.Add(sayfa.Page);
            return sayfa;
        }

        private void CombolarıYenile()
        {
            foreach (CrudPage sayfa in _sayfalar)
                sayfa.CombolarıYenile();
        }

        private void HepsiniYukle()
        {
            try
            {
                CombolarıYenile();
                foreach (CrudPage sayfa in _sayfalar)
                    sayfa.ListeyiYenile();
                RaporGetir();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Veritabanına bağlanılamadı.\n\n" + ex.Message,
                    "Bağlantı Hatası", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void SplitlariAyarla()
        {
            foreach (CrudPage sayfa in _sayfalar)
                sayfa.SplitAyarla();

            if (_raporSplit == null || _raporSplit.Height <= 0) return;
            int h = _raporSplit.Height;
            _raporSplit.Panel1MinSize = 0;
            _raporSplit.Panel2MinSize = 0;
            int uzaklik = Math.Min(52, Math.Max(30, h - 100));
            _raporSplit.SplitterDistance = uzaklik;
            _raporSplit.Panel1MinSize = Math.Min(52, uzaklik);
            _raporSplit.Panel2MinSize = Math.Min(100, h - uzaklik);
        }

        private TabPage RaporSayfasi()
        {
            TabPage page = new TabPage("Raporlar / Sorgular");
            SplitContainer split = new SplitContainer
            {
                Dock = DockStyle.Fill,
                Orientation = Orientation.Horizontal,
                IsSplitterFixed = true,
                BackColor = Sari
            };
            _raporSplit = split;

            Panel ust = new Panel { Dock = DockStyle.Fill, BackColor = Sari, Padding = new Padding(8) };
            ust.Controls.Add(new Label { Text = "Rapor seç:", Left = 5, Top = 15, Width = 75, ForeColor = Lacivert });
            _raporCombo = new ComboBox
            {
                Left = 85, Top = 11, Width = 470, DropDownStyle = ComboBoxStyle.DropDownList
            };
            _raporCombo.Items.AddRange(new object[]
            {
                "Mağaza Özeti", "Ürün Listesi", "Sipariş Özeti", "Sipariş Detaylı",
                "Müşteri Detay", "Personel Detay", "Müşteri Harcama Özeti",
                "Kategori Satış Özeti", "Ödeme Özeti", "İmza Günleri",
                "Kampanya Listesi", "Ürün Yorum Listesi",
                "En Pahalı Ürün", "En Çok Ürün Alan Müşteri", "Stok Azalan Ürünler"
            });
            _raporCombo.SelectedIndex = 0;
            ust.Controls.Add(_raporCombo);
            Button getir = Ui.Button("Getir", (s, e) => RaporGetir());
            getir.Left = 570; getir.Top = 9;
            ust.Controls.Add(getir);
            split.Panel1.Controls.Add(ust);

            _raporGrid = Ui.Grid();
            _raporGrid.Dock = DockStyle.Fill;
            split.Panel2.Controls.Add(_raporGrid);

            page.Controls.Add(split);
            return page;
        }

        private void RaporGetir()
        {
            try
            {
                int index = _raporCombo.SelectedIndex;
                if (index < 0 || index >= _raporSp.Length) return;
                _raporGrid.DataSource = _db.GetTable(_raporSp[index]);
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Rapor Hatası", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private static Field Combo(string key, string label, string sp, string display, string value, bool zorunlu = false)
        {
            return new Field(key, label, FieldKind.Combo, zorunlu, false, sp, display, value);
        }

        private static Field Liste(string key, string label, string[] items, bool zorunlu = false)
        {
            return new Field(key, label, FieldKind.Combo, zorunlu, false, null, null, null, items);
        }

        private enum FieldKind { Text, Number, Decimal, Date, Check, Combo }

        private sealed class Field
        {
            public readonly string Key;
            public readonly string Label;
            public readonly FieldKind Kind;
            public readonly bool Required;
            public readonly bool ReadOnly;
            public readonly string ComboSp;
            public readonly string ComboDisplay;
            public readonly string ComboValue;
            public readonly string[] Items;

            public Field(string key, string label, FieldKind kind = FieldKind.Text,
                bool required = false, bool readOnly = false, string comboSp = null,
                string comboDisplay = null, string comboValue = null, string[] items = null)
            {
                Key = key;
                Label = label;
                Kind = kind;
                Required = required;
                ReadOnly = readOnly;
                ComboSp = comboSp;
                ComboDisplay = comboDisplay;
                ComboValue = comboValue;
                Items = items;
            }
        }

        private static class Ui
        {
            public static DataGridView Grid()
            {
                DataGridView grid = new DataGridView
                {
                    ReadOnly = true,
                    AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                    SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                    MultiSelect = false,
                    AllowUserToAddRows = false,
                    BackgroundColor = Sari,
                    GridColor = Lacivert,
                    BorderStyle = BorderStyle.None
                };
                grid.ColumnHeadersDefaultCellStyle.BackColor = Lacivert;
                grid.ColumnHeadersDefaultCellStyle.ForeColor = Color.Gold;
                grid.ColumnHeadersDefaultCellStyle.Font = new Font("Segoe UI", 9F, FontStyle.Bold);
                grid.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(255, 240, 190);
                grid.EnableHeadersVisualStyles = false;
                return grid;
            }

            public static Button Button(string text, EventHandler tiklama)
            {
                Button btn = new Button
                {
                    Text = text,
                    Width = 115,
                    Height = 32,
                    Margin = new Padding(4),
                    BackColor = Lacivert,
                    ForeColor = Color.Gold,
                    FlatStyle = FlatStyle.Flat
                };
                btn.FlatAppearance.BorderColor = Lacivert;
                btn.Click += tiklama;
                return btn;
            }
        }

        /// <summary>
        /// Bir tablo icin liste + Ekle/Guncelle/Sil formunu uretir.
        /// </summary>
        private sealed class CrudPage
        {
            private readonly Db _db;
            private readonly Field[] _alanlar;
            private readonly string _listeSp, _ekleSp, _guncelleSp, _silSp, _idKolon;
            private readonly Action _veriDegisti;
            private readonly Dictionary<string, Control> _kontroller = new Dictionary<string, Control>();
            private readonly DataGridView _grid;
            private readonly FlowLayoutPanel _butonlar;
            private readonly SplitContainer _split;
            private SqlParameter _listeParametresi;

            public TabPage Page { get; private set; }

            public CrudPage(Db db, string baslik, string listeSp, string ekleSp, string guncelleSp,
                string silSp, string idKolon, Action veriDegisti, Field[] alanlar)
            {
                _db = db;
                _alanlar = alanlar;
                _listeSp = listeSp;
                _ekleSp = ekleSp;
                _guncelleSp = guncelleSp;
                _silSp = silSp;
                _idKolon = idKolon;
                _veriDegisti = veriDegisti;

                Page = new TabPage(baslik) { BackColor = Sari };

                SplitContainer split = new SplitContainer
                {
                    Dock = DockStyle.Fill,
                    Orientation = Orientation.Horizontal,
                    BackColor = Sari
                };
                _split = split;

                _grid = Ui.Grid();
                _grid.Dock = DockStyle.Fill;
                _grid.CellClick += (s, e) => SatirdanDoldur();
                split.Panel1.Controls.Add(_grid);

                TableLayoutPanel tablo = new TableLayoutPanel
                {
                    Dock = DockStyle.Top,
                    AutoSize = true,
                    AutoSizeMode = AutoSizeMode.GrowAndShrink,
                    ColumnCount = 2,
                    RowCount = alanlar.Length + 1,
                    BackColor = Sari,
                    Padding = new Padding(10)
                };
                tablo.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 180F));
                tablo.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 350F));

                for (int i = 0; i < alanlar.Length; i++)
                {
                    Field f = alanlar[i];
                    tablo.RowStyles.Add(new RowStyle(SizeType.Absolute, 30F));
                    Label lbl = new Label
                    {
                        Text = f.Label,
                        AutoSize = true,
                        Anchor = AnchorStyles.Left,
                        ForeColor = Lacivert,
                        Padding = new Padding(0, 7, 0, 0)
                    };
                    tablo.Controls.Add(lbl, 0, i);
                    tablo.Controls.Add(KontrolUret(f), 1, i);
                }

                tablo.RowStyles.Add(new RowStyle(SizeType.Absolute, 45F));
                _butonlar = new FlowLayoutPanel
                {
                    AutoSize = true,
                    FlowDirection = FlowDirection.LeftToRight,
                    WrapContents = false,
                    Margin = new Padding(0, 5, 0, 0)
                };
                _butonlar.Controls.Add(Ui.Button("Listele", (s, e) => ListeyiYenile()));
                _butonlar.Controls.Add(Ui.Button("Ekle", (s, e) => Ekle()));
                _butonlar.Controls.Add(Ui.Button("Güncelle", (s, e) => Guncelle()));
                _butonlar.Controls.Add(Ui.Button("Sil", (s, e) => Sil()));
                _butonlar.Controls.Add(Ui.Button("Temizle", (s, e) => Temizle()));
                tablo.Controls.Add(_butonlar, 0, alanlar.Length);
                tablo.SetColumnSpan(_butonlar, 2);

                Panel kaydirici = new Panel { Dock = DockStyle.Fill, AutoScroll = true, BackColor = Sari };
                kaydirici.Controls.Add(tablo);
                split.Panel2.Controls.Add(kaydirici);
                Page.Controls.Add(split);
            }

            public void SplitAyarla()
            {
                if (_split == null || _split.Height <= 0) return;
                int h = _split.Height;
                _split.Panel1MinSize = 0;
                _split.Panel2MinSize = 0;
                int ust = Math.Min(300, Math.Max(80, h / 2));
                int alt = Math.Min(180, Math.Max(80, h / 3));
                if (ust + alt > h) ust = Math.Max(40, h - alt);
                _split.SplitterDistance = Math.Min(ust, h - alt);
                _split.Panel1MinSize = Math.Min(150, _split.SplitterDistance);
                _split.Panel2MinSize = Math.Min(180, h - _split.SplitterDistance);
            }

            public void AddExtraButton(string text, Action tiklama)
            {
                _butonlar.Controls.Add(Ui.Button(text, (s, e) => tiklama()));
            }

            public string AlanOku(string key)
            {
                Control c;
                return _kontroller.TryGetValue(key, out c) && c is TextBox ? c.Text.Trim() : "";
            }

            public void ListeyiFiltrele(int siparisId)
            {
                _listeParametresi = new SqlParameter("@SiparisID", siparisId);
                ListeyiYenile();
            }

            public void ListeyiTemizle()
            {
                _listeParametresi = null;
                ListeyiYenile();
            }

            private Control KontrolUret(Field f)
            {
                Control ctrl;
                switch (f.Kind)
                {
                    case FieldKind.Check:
                        ctrl = new CheckBox { Text = "Aktif", Checked = true, ForeColor = Lacivert, Width = 300 };
                        break;
                    case FieldKind.Combo:
                        ctrl = new ComboBox { Width = 340, DropDownStyle = ComboBoxStyle.DropDownList };
                        break;
                    default:
                        ctrl = new TextBox { Width = 340, ReadOnly = f.ReadOnly };
                        if (f.ReadOnly) ctrl.BackColor = Color.WhiteSmoke;
                        break;
                }
                _kontroller[f.Key] = ctrl;
                return ctrl;
            }

            public void CombolarıYenile()
            {
                foreach (Field f in _alanlar)
                {
                    if (f.Kind != FieldKind.Combo) continue;
                    ComboBox cmb = (ComboBox)_kontroller[f.Key];
                    try
                    {
                        if (!string.IsNullOrEmpty(f.ComboSp))
                        {
                            object eski = cmb.SelectedValue;
                            DataTable dt = _db.GetTable(f.ComboSp);
                            cmb.DataSource = dt;
                            cmb.DisplayMember = f.ComboDisplay;
                            cmb.ValueMember = f.ComboValue;
                            if (eski != null && eski != DBNull.Value)
                            {
                                try { cmb.SelectedValue = eski; } catch { }
                            }
                        }
                        else if (f.Items != null && cmb.Items.Count == 0)
                        {
                            cmb.Items.AddRange(f.Items);
                            if (cmb.Items.Count > 0) cmb.SelectedIndex = 0;
                        }
                    }
                    catch { }
                }
            }

            public void ListeyiYenile()
            {
                _grid.DataSource = _listeParametresi == null
                    ? _db.GetTable(_listeSp)
                    : _db.GetTable(_listeSp, _listeParametresi);
            }

            private void SatirdanDoldur()
            {
                DataGridViewRow satir = _grid.CurrentRow;
                if (satir == null) return;
                foreach (Field f in _alanlar)
                {
                    string kolon = f.Key;
                    if (!KolonVar(kolon)) continue;
                    object deger = satir.Cells[kolon].Value;
                    Control c = _kontroller[f.Key];
                    if (f.Kind == FieldKind.Check)
                    {
                        ((CheckBox)c).Checked = deger != null && Convert.ToBoolean(deger);
                    }
                    else if (f.Kind == FieldKind.Combo)
                    {
                        ComboBox cmb = (ComboBox)c;
                        try
                        {
                            if (deger == null || deger == DBNull.Value) cmb.SelectedIndex = -1;
                            else if (!string.IsNullOrEmpty(f.ComboValue)) cmb.SelectedValue = Convert.ToInt32(deger);
                            else cmb.SelectedItem = deger.ToString();
                        }
                        catch { }
                    }
                    else
                    {
                        TextBox txt = (TextBox)c;
                        if (deger == null || deger == DBNull.Value) txt.Text = "";
                        else if (f.Kind == FieldKind.Date) txt.Text = Convert.ToDateTime(deger).ToString("dd.MM.yyyy");
                        else if (f.Kind == FieldKind.Decimal) txt.Text = Convert.ToDecimal(deger).ToString("N2");
                        else txt.Text = deger.ToString();
                    }
                }
            }

            private bool KolonVar(string ad)
            {
                foreach (DataGridViewColumn c in _grid.Columns)
                    if (c.Name == ad) return true;
                return false;
            }

            private SqlParameter[] ParametreleriTopla()
            {
                List<SqlParameter> parameters = new List<SqlParameter>();
                foreach (Field f in _alanlar)
                {
                    if (f.ReadOnly) continue;
                    object deger;
                    if (!DegerAl(f, out deger)) return null;
                    if (f.Required && (deger == null || deger == DBNull.Value))
                    {
                        MessageBox.Show(f.Label + " alanı zorunlu.", "Eksik Bilgi");
                        return null;
                    }
                    parameters.Add(new SqlParameter("@" + f.Key, deger ?? DBNull.Value));
                }
                return parameters.ToArray();
            }

            private bool DegerAl(Field f, out object deger)
            {
                deger = DBNull.Value;
                Control c = _kontroller[f.Key];

                if (f.Kind == FieldKind.Check)
                {
                    deger = ((CheckBox)c).Checked;
                    return true;
                }

                if (f.Kind == FieldKind.Combo)
                {
                    ComboBox cmb = (ComboBox)c;
                    object secili = cmb.SelectedValue;
                    if (secili == null || secili == DBNull.Value)
                    {
                        if (cmb.SelectedItem != null && !(cmb.SelectedItem is DataRowView))
                            deger = cmb.SelectedItem.ToString();
                        return true;
                    }
                    deger = secili;
                    return true;
                }

                string s = ((TextBox)c).Text.Trim();
                if (s.Length == 0) return true;

                if (f.Kind == FieldKind.Number)
                {
                    int sayi;
                    if (!int.TryParse(s, out sayi))
                    {
                        MessageBox.Show(f.Label + " alanı sayı olmalı.", "Geçersiz Değer");
                        return false;
                    }
                    deger = sayi;
                    return true;
                }

                if (f.Kind == FieldKind.Decimal)
                {
                    decimal sayi;
                    if (!OndalikDene(s, out sayi))
                    {
                        MessageBox.Show(f.Label + " alanı sayı olmalı.", "Geçersiz Değer");
                        return false;
                    }
                    deger = sayi;
                    return true;
                }

                if (f.Kind == FieldKind.Date)
                {
                    DateTime tarih;
                    if (!TarihDene(s, out tarih))
                    {
                        MessageBox.Show(f.Label + " alanı gg.aa.yyyy biçiminde olmalı.", "Geçersiz Tarih");
                        return false;
                    }
                    deger = tarih.Date;
                    return true;
                }

                deger = s;
                return true;
            }

            private static bool OndalikDene(string s, out decimal deger)
            {
                return decimal.TryParse(s, NumberStyles.Any, CultureInfo.CurrentCulture, out deger)
                    || decimal.TryParse(s, NumberStyles.Any, CultureInfo.InvariantCulture, out deger);
            }

            private static bool TarihDene(string s, out DateTime deger)
            {
                return DateTime.TryParse(s, CultureInfo.CurrentCulture, DateTimeStyles.None, out deger)
                    || DateTime.TryParse(s, CultureInfo.InvariantCulture, DateTimeStyles.None, out deger);
            }

            private void Ekle()
            {
                SqlParameter[] parameters = ParametreleriTopla();
                if (parameters == null) return;
                try
                {
                    object yeniId = _db.ExecuteScalar(_ekleSp, parameters);
                    ListeyiYenile();
                    Temizle();
                    _veriDegisti();
                    MessageBox.Show(yeniId != null && yeniId != DBNull.Value
                        ? "Kayıt eklendi. Yeni ID: " + yeniId
                        : "Kayıt eklendi.", "Bilgi");
                }
                catch (Exception ex)
                {
                    MessageBox.Show(ex.Message, "Eklenemedi.", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }

            private void Guncelle()
            {
                int id;
                if (!int.TryParse(AlanOku(_idKolon), out id))
                {
                    MessageBox.Show("Listeden bir kayıt seç.", "Uyarı");
                    return;
                }
                SqlParameter[] parameters = ParametreleriTopla();
                if (parameters == null) return;
                List<SqlParameter> tumu = new List<SqlParameter> { new SqlParameter("@" + _idKolon, id) };
                tumu.AddRange(parameters);
                try
                {
                    _db.Execute(_guncelleSp, tumu.ToArray());
                    ListeyiYenile();
                    _veriDegisti();
                    MessageBox.Show("Başarılı.", "Bilgi");
                }
                catch (Exception ex)
                {
                    MessageBox.Show(ex.Message, "Hata: Güncelleme", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }

            private void Sil()
            {
                int id;
                if (!int.TryParse(AlanOku(_idKolon), out id))
                {
                    MessageBox.Show("Listeden kayıt seçin.", "Uyarı");
                    return;
                }
                if (MessageBox.Show("Seçilen kayıt silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
                try
                {
                    _db.Execute(_silSp, new SqlParameter("@" + _idKolon, id));
                    ListeyiYenile();
                    Temizle();
                    _veriDegisti();
                    MessageBox.Show("Kayıt silindi.", "Bilgi");
                }
                catch (Exception ex)
                {
                    MessageBox.Show(ex.Message, "Hata: Silinemedi.", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }

            private void Temizle()
            {
                foreach (Field f in _alanlar)
                {
                    Control c = _kontroller[f.Key];
                    if (c is TextBox) c.Text = "";
                    else if (c is CheckBox) ((CheckBox)c).Checked = true;
                    else if (c is ComboBox)
                    {
                        ComboBox cmb = (ComboBox)c;
                        if (f.Items != null && cmb.Items.Count > 0) cmb.SelectedIndex = 0;
                        else cmb.SelectedIndex = -1;
                    }
                }
                _grid.ClearSelection();
            }
        }
    }
}
