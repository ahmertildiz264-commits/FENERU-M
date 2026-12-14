using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Windows.Forms;

namespace fnrium
{
    public class MainForm : Form
    {
        private readonly Db _db = new Db();
        private TabControl _tabs;

        // Kategori
        private DataGridView dgvKategori;
        private TextBox txtKategoriId, txtKategoriAdi, txtKategoriAciklama;

        // Tedarikci
        private DataGridView dgvTedarikci;
        private TextBox txtTedarikciId, txtFirmaAdi, txtYetkili, txtTedarikciTel;

        // Urun
        private DataGridView dgvUrun;
        private TextBox txtUrunId, txtUrunAdi, txtUrunBeden, txtUrunFiyat, txtUrunStok;
        private ComboBox cmbUrunKategori, cmbUrunTedarikci;
        private CheckBox chkUrunAktif;

        // Musteri
        private DataGridView dgvMusteri;
        private TextBox txtMusteriId, txtMusteriAdSoyad, txtMusteriTel, txtMusteriEmail;

        // Personel
        private DataGridView dgvPersonel;
        private TextBox txtPersonelId, txtPersonelAdSoyad, txtPersonelGorev, txtPersonelTel;

        // Siparis
        private DataGridView dgvSiparis;
        private TextBox txtSiparisId;
        private ComboBox cmbSiparisMusteri, cmbSiparisPersonel, cmbSiparisDurum;

        // Siparis detay
        private DataGridView dgvDetay;
        private TextBox txtDetayId, txtDetaySiparisId, txtDetayAdet;
        private ComboBox cmbDetayUrun;

        // Odeme
        private DataGridView dgvOdeme;
        private TextBox txtOdemeId, txtOdemeSiparisId, txtOdemeTutar;
        private ComboBox cmbOdemeYontem;

        // Imza Gunleri
        private DataGridView dgvImza;
        private TextBox txtImzaId, txtImzaOyuncu, txtImzaTarih, txtImzaAciklama;
        private ComboBox cmbImzaKategori;

        // Rapor
        private DataGridView dgvRapor;
        private ComboBox cmbRapor;

        public MainForm()
        {
            Text = "Fenerium Magaza Otomasyonu";
            Width = 1150;
            Height = 740;
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Color.FromArgb(255, 249, 226); // Fenerium sari

            _tabs = new TabControl { Dock = DockStyle.Fill };
            Controls.Add(_tabs);

            _tabs.TabPages.Add(BuildKategoriTab());
            _tabs.TabPages.Add(BuildTedarikciTab());
            _tabs.TabPages.Add(BuildUrunTab());
            _tabs.TabPages.Add(BuildMusteriTab());
            _tabs.TabPages.Add(BuildPersonelTab());
            _tabs.TabPages.Add(BuildSiparisTab());
            _tabs.TabPages.Add(BuildDetayTab());
            _tabs.TabPages.Add(BuildOdemeTab());
            _tabs.TabPages.Add(BuildImzaTab());
            _tabs.TabPages.Add(BuildRaporTab());

            // Magaza renkleri: lacivert sekme, sari zemin
            foreach (TabPage sayfa in _tabs.TabPages)
            {
                sayfa.BackColor = Color.FromArgb(255, 249, 226);
                sayfa.ForeColor = Color.FromArgb(12, 35, 84); // lacivert
                sayfa.Padding = new Padding(4);
            }

            Load += (s, e) => YenileHepsi();
        }

        private void YenileHepsi()
        {
            try
            {
                KategoriListele();
                TedarikciListele();
                UrunListele();
                MusteriListele();
                PersonelListele();
                SiparisListele();
                DetayListele();
                OdemeListele();
                ImzaListele();
                CombosDoldur();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Veritabani baglantisi kurulamadı.\n\n" + ex.Message,
                    "Hata", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void CombosDoldur()
        {
            KategoriComboDoldur();
            TedarikciComboDoldur();
            MusteriComboDoldur();
            PersonelComboDoldur();
            UrunComboDoldur();
            ImzaKategoriComboDoldur();
        }

        // ------------------- KATEGORI -------------------
        private TabPage BuildKategoriTab()
        {
            TabPage page = new TabPage("Kategoriler");
            dgvKategori = MakeGrid();
            dgvKategori.CellClick += (s, e) => KategoriSatirSec();
            page.Controls.Add(dgvKategori);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtKategoriId = AddField(pnl, "Kategori ID:", 20, ref y, true);
            txtKategoriAdi = AddField(pnl, "Kategori Adı:", 20, ref y, false);
            txtKategoriAciklama = AddField(pnl, "Açıklama:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => KategoriListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => KategoriEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => KategoriGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => KategoriSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => { txtKategoriId.Text = ""; txtKategoriAdi.Text = ""; txtKategoriAciklama.Text = ""; }));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void KategoriListele() { dgvKategori.DataSource = _db.GetTable("sp_KategoriListele"); }

        private void KategoriEkle()
        {
            if (string.IsNullOrWhiteSpace(txtKategoriAdi.Text)) { MessageBox.Show("Kategori adı boş olamaz."); return; }
            _db.Execute("sp_KategoriEkle",
                new SqlParameter("@KategoriAdi", txtKategoriAdi.Text.Trim()),
                new SqlParameter("@Aciklama", NullIfEmpty(txtKategoriAciklama.Text)));
            KategoriListele(); KategoriComboDoldur();
            txtKategoriId.Text = ""; txtKategoriAdi.Text = ""; txtKategoriAciklama.Text = "";
        }

        private void KategoriGuncelle()
        {
            if (!int.TryParse(txtKategoriId.Text, out int id)) { MessageBox.Show("Önce listeden bir kayıt seç."); return; }
            _db.Execute("sp_KategoriGuncelle",
                new SqlParameter("@KategoriID", id),
                new SqlParameter("@KategoriAdi", txtKategoriAdi.Text.Trim()),
                new SqlParameter("@Aciklama", NullIfEmpty(txtKategoriAciklama.Text)));
            KategoriListele(); KategoriComboDoldur();
        }

        private void KategoriSil()
        {
            if (!int.TryParse(txtKategoriId.Text, out int id)) { MessageBox.Show("Önce listeden bir kayıt seç."); return; }
            if (MessageBox.Show("Seçili kategori silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_KategoriSil", new SqlParameter("@KategoriID", id));
            KategoriListele(); KategoriComboDoldur();
        }

        private void KategoriSatirSec()
        {
            if (dgvKategori.CurrentRow == null) return;
            txtKategoriId.Text = dgvKategori.CurrentRow.Cells["KategoriID"].Value.ToString();
            txtKategoriAdi.Text = dgvKategori.CurrentRow.Cells["KategoriAdi"].Value.ToString();
            txtKategoriAciklama.Text = dgvKategori.CurrentRow.Cells["Aciklama"].Value?.ToString();
        }

        // ------------------- TEDARIKCI -------------------
        private TabPage BuildTedarikciTab()
        {
            TabPage page = new TabPage("Tedarikçiler");
            dgvTedarikci = MakeGrid();
            dgvTedarikci.CellClick += (s, e) => TedarikciSatirSec();
            page.Controls.Add(dgvTedarikci);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtTedarikciId = AddField(pnl, "Tedarikçi ID:", 20, ref y, true);
            txtFirmaAdi = AddField(pnl, "Firma Adı:", 20, ref y, false);
            txtYetkili = AddField(pnl, "Yetkili Kişi:", 20, ref y, false);
            txtTedarikciTel = AddField(pnl, "Telefon:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => TedarikciListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => TedarikciEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => TedarikciGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => TedarikciSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => { txtTedarikciId.Text = ""; txtFirmaAdi.Text = ""; txtYetkili.Text = ""; txtTedarikciTel.Text = ""; }));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void TedarikciListele() { dgvTedarikci.DataSource = _db.GetTable("sp_TedarikciListele"); }

        private void TedarikciEkle()
        {
            if (string.IsNullOrWhiteSpace(txtFirmaAdi.Text)) { MessageBox.Show("Firma adı boş olamaz."); return; }
            _db.Execute("sp_TedarikciEkle",
                new SqlParameter("@FirmaAdi", txtFirmaAdi.Text.Trim()),
                new SqlParameter("@YetkiliKisi", NullIfEmpty(txtYetkili.Text)),
                new SqlParameter("@Telefon", NullIfEmpty(txtTedarikciTel.Text)));
            TedarikciListele(); TedarikciComboDoldur();
        }

        private void TedarikciGuncelle()
        {
            if (!int.TryParse(txtTedarikciId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            _db.Execute("sp_TedarikciGuncelle",
                new SqlParameter("@TedarikciID", id),
                new SqlParameter("@FirmaAdi", txtFirmaAdi.Text.Trim()),
                new SqlParameter("@YetkiliKisi", NullIfEmpty(txtYetkili.Text)),
                new SqlParameter("@Telefon", NullIfEmpty(txtTedarikciTel.Text)));
            TedarikciListele(); TedarikciComboDoldur();
        }

        private void TedarikciSil()
        {
            if (!int.TryParse(txtTedarikciId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Seçili tedarikçi silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_TedarikciSil", new SqlParameter("@TedarikciID", id));
            TedarikciListele(); TedarikciComboDoldur();
        }

        private void TedarikciSatirSec()
        {
            if (dgvTedarikci.CurrentRow == null) return;
            txtTedarikciId.Text = dgvTedarikci.CurrentRow.Cells["TedarikciID"].Value.ToString();
            txtFirmaAdi.Text = dgvTedarikci.CurrentRow.Cells["FirmaAdi"].Value.ToString();
            txtYetkili.Text = dgvTedarikci.CurrentRow.Cells["YetkiliKisi"].Value?.ToString();
            txtTedarikciTel.Text = dgvTedarikci.CurrentRow.Cells["Telefon"].Value?.ToString();
        }

        // ------------------- URUN -------------------
        private TabPage BuildUrunTab()
        {
            TabPage page = new TabPage("Ürünler");
            dgvUrun = MakeGrid();
            dgvUrun.CellClick += (s, e) => UrunSatirSec();
            page.Controls.Add(dgvUrun);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10), AutoScroll = true };
            page.Controls.Add(pnl);
            int y = 10;
            txtUrunId = AddField(pnl, "Ürün ID:", 20, ref y, true);

            pnl.Controls.Add(new Label { Text = "Kategori:", Left = 20, Top = y + 3, Width = 100 });
            cmbUrunKategori = new ComboBox { Left = 130, Top = y, Width = 240, DropDownStyle = ComboBoxStyle.DropDownList };
            pnl.Controls.Add(cmbUrunKategori); y += 35;

            pnl.Controls.Add(new Label { Text = "Tedarikçi:", Left = 20, Top = y + 3, Width = 100 });
            cmbUrunTedarikci = new ComboBox { Left = 130, Top = y, Width = 240, DropDownStyle = ComboBoxStyle.DropDownList };
            pnl.Controls.Add(cmbUrunTedarikci); y += 35;

            txtUrunAdi = AddField(pnl, "Ürün Adı:", 20, ref y, false);
            txtUrunBeden = AddField(pnl, "Beden:", 20, ref y, false);
            txtUrunFiyat = AddField(pnl, "Fiyat:", 20, ref y, false);
            txtUrunStok = AddField(pnl, "Stok Adet:", 20, ref y, false);
            chkUrunAktif = new CheckBox { Text = "Aktif", Left = 130, Top = y, Checked = true };
            pnl.Controls.Add(chkUrunAktif); y += 35;

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 5);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => UrunListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => UrunEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => UrunGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => UrunSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => UrunTemizle()));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void UrunListele() { dgvUrun.DataSource = _db.GetTable("sp_UrunListele"); }

        private void UrunEkle()
        {
            if (cmbUrunKategori.SelectedValue == null || cmbUrunTedarikci.SelectedValue == null) { MessageBox.Show("Kategori ve tedarikçi seç."); return; }
            if (!decimal.TryParse(txtUrunFiyat.Text, out decimal fiyat)) { MessageBox.Show("Fiyat geçerli değil."); return; }
            if (!int.TryParse(txtUrunStok.Text, out int stok)) { MessageBox.Show("Stok geçerli değil."); return; }

            _db.Execute("sp_UrunEkle",
                new SqlParameter("@KategoriID", cmbUrunKategori.SelectedValue),
                new SqlParameter("@TedarikciID", cmbUrunTedarikci.SelectedValue),
                new SqlParameter("@UrunAdi", txtUrunAdi.Text.Trim()),
                new SqlParameter("@Beden", NullIfEmpty(txtUrunBeden.Text)),
                new SqlParameter("@Fiyat", fiyat),
                new SqlParameter("@StokAdet", stok),
                new SqlParameter("@AktifMi", chkUrunAktif.Checked));
            UrunListele(); UrunComboDoldur(); UrunTemizle();
        }

        private void UrunGuncelle()
        {
            if (!int.TryParse(txtUrunId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (!decimal.TryParse(txtUrunFiyat.Text, out decimal fiyat)) { MessageBox.Show("Fiyat geçerli değil."); return; }
            if (!int.TryParse(txtUrunStok.Text, out int stok)) { MessageBox.Show("Stok geçerli değil."); return; }

            _db.Execute("sp_UrunGuncelle",
                new SqlParameter("@UrunID", id),
                new SqlParameter("@KategoriID", cmbUrunKategori.SelectedValue),
                new SqlParameter("@TedarikciID", cmbUrunTedarikci.SelectedValue),
                new SqlParameter("@UrunAdi", txtUrunAdi.Text.Trim()),
                new SqlParameter("@Beden", NullIfEmpty(txtUrunBeden.Text)),
                new SqlParameter("@Fiyat", fiyat),
                new SqlParameter("@StokAdet", stok),
                new SqlParameter("@AktifMi", chkUrunAktif.Checked));
            UrunListele(); UrunComboDoldur();
        }

        private void UrunSil()
        {
            if (!int.TryParse(txtUrunId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Seçili ürün silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_UrunSil", new SqlParameter("@UrunID", id));
            UrunListele(); UrunComboDoldur(); UrunTemizle();
        }

        private void UrunSatirSec()
        {
            if (dgvUrun.CurrentRow == null) return;
            txtUrunId.Text = dgvUrun.CurrentRow.Cells["UrunID"].Value.ToString();
            cmbUrunKategori.SelectedValue = Convert.ToInt32(dgvUrun.CurrentRow.Cells["KategoriID"].Value);
            cmbUrunTedarikci.SelectedValue = Convert.ToInt32(dgvUrun.CurrentRow.Cells["TedarikciID"].Value);
            txtUrunAdi.Text = dgvUrun.CurrentRow.Cells["UrunAdi"].Value.ToString();
            txtUrunBeden.Text = dgvUrun.CurrentRow.Cells["Beden"].Value?.ToString();
            txtUrunFiyat.Text = dgvUrun.CurrentRow.Cells["Fiyat"].Value.ToString();
            txtUrunStok.Text = dgvUrun.CurrentRow.Cells["StokAdet"].Value.ToString();
            chkUrunAktif.Checked = Convert.ToBoolean(dgvUrun.CurrentRow.Cells["AktifMi"].Value);
        }

        private void UrunTemizle()
        {
            txtUrunId.Text = ""; txtUrunAdi.Text = ""; txtUrunBeden.Text = ""; txtUrunFiyat.Text = ""; txtUrunStok.Text = ""; chkUrunAktif.Checked = true;
        }
        // ------------------- MUSTERI -------------------
        private TabPage BuildMusteriTab()
        {
            TabPage page = new TabPage("Müşteriler");
            dgvMusteri = MakeGrid();
            dgvMusteri.CellClick += (s, e) => MusteriSatirSec();
            page.Controls.Add(dgvMusteri);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtMusteriId = AddField(pnl, "Müşteri ID:", 20, ref y, true);
            txtMusteriAdSoyad = AddField(pnl, "Ad Soyad:", 20, ref y, false);
            txtMusteriTel = AddField(pnl, "Telefon:", 20, ref y, false);
            txtMusteriEmail = AddField(pnl, "E-posta:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => MusteriListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => MusteriEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => MusteriGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => MusteriSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => MusteriTemizle()));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void MusteriListele() { dgvMusteri.DataSource = _db.GetTable("sp_MusteriListele"); }

        private void MusteriEkle()
        {
            if (string.IsNullOrWhiteSpace(txtMusteriAdSoyad.Text)) { MessageBox.Show("Ad soyad boş olamaz."); return; }
            _db.Execute("sp_MusteriEkle",
                new SqlParameter("@AdSoyad", txtMusteriAdSoyad.Text.Trim()),
                new SqlParameter("@Telefon", NullIfEmpty(txtMusteriTel.Text)),
                new SqlParameter("@Email", NullIfEmpty(txtMusteriEmail.Text)));
            MusteriListele(); MusteriComboDoldur(); MusteriTemizle();
        }

        private void MusteriGuncelle()
        {
            if (!int.TryParse(txtMusteriId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            _db.Execute("sp_MusteriGuncelle",
                new SqlParameter("@MusteriID", id),
                new SqlParameter("@AdSoyad", txtMusteriAdSoyad.Text.Trim()),
                new SqlParameter("@Telefon", NullIfEmpty(txtMusteriTel.Text)),
                new SqlParameter("@Email", NullIfEmpty(txtMusteriEmail.Text)));
            MusteriListele(); MusteriComboDoldur();
        }

        private void MusteriSil()
        {
            if (!int.TryParse(txtMusteriId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Seçili müşteri silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_MusteriSil", new SqlParameter("@MusteriID", id));
            MusteriListele(); MusteriComboDoldur(); MusteriTemizle();
        }

        private void MusteriSatirSec()
        {
            if (dgvMusteri.CurrentRow == null) return;
            txtMusteriId.Text = dgvMusteri.CurrentRow.Cells["MusteriID"].Value.ToString();
            txtMusteriAdSoyad.Text = dgvMusteri.CurrentRow.Cells["AdSoyad"].Value.ToString();
            txtMusteriTel.Text = dgvMusteri.CurrentRow.Cells["Telefon"].Value?.ToString();
            txtMusteriEmail.Text = dgvMusteri.CurrentRow.Cells["Email"].Value?.ToString();
        }

        private void MusteriTemizle() { txtMusteriId.Text = ""; txtMusteriAdSoyad.Text = ""; txtMusteriTel.Text = ""; txtMusteriEmail.Text = ""; }

        // ------------------- PERSONEL -------------------
        private TabPage BuildPersonelTab()
        {
            TabPage page = new TabPage("Personeller");
            dgvPersonel = MakeGrid();
            dgvPersonel.CellClick += (s, e) => PersonelSatirSec();
            page.Controls.Add(dgvPersonel);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtPersonelId = AddField(pnl, "Personel ID:", 20, ref y, true);
            txtPersonelAdSoyad = AddField(pnl, "Ad Soyad:", 20, ref y, false);
            txtPersonelGorev = AddField(pnl, "Görev:", 20, ref y, false);
            txtPersonelTel = AddField(pnl, "Telefon:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => PersonelListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => PersonelEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => PersonelGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => PersonelSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => PersonelTemizle()));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void PersonelListele() { dgvPersonel.DataSource = _db.GetTable("sp_PersonelListele"); }

        private void PersonelEkle()
        {
            if (string.IsNullOrWhiteSpace(txtPersonelAdSoyad.Text)) { MessageBox.Show("Ad soyad boş olamaz."); return; }
            _db.Execute("sp_PersonelEkle",
                new SqlParameter("@AdSoyad", txtPersonelAdSoyad.Text.Trim()),
                new SqlParameter("@Gorev", NullIfEmpty(txtPersonelGorev.Text)),
                new SqlParameter("@Telefon", NullIfEmpty(txtPersonelTel.Text)));
            PersonelListele(); PersonelComboDoldur(); PersonelTemizle();
        }

        private void PersonelGuncelle()
        {
            if (!int.TryParse(txtPersonelId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            _db.Execute("sp_PersonelGuncelle",
                new SqlParameter("@PersonelID", id),
                new SqlParameter("@AdSoyad", txtPersonelAdSoyad.Text.Trim()),
                new SqlParameter("@Gorev", NullIfEmpty(txtPersonelGorev.Text)),
                new SqlParameter("@Telefon", NullIfEmpty(txtPersonelTel.Text)));
            PersonelListele(); PersonelComboDoldur();
        }

        private void PersonelSil()
        {
            if (!int.TryParse(txtPersonelId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Seçili personel silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_PersonelSil", new SqlParameter("@PersonelID", id));
            PersonelListele(); PersonelComboDoldur(); PersonelTemizle();
        }

        private void PersonelSatirSec()
        {
            if (dgvPersonel.CurrentRow == null) return;
            txtPersonelId.Text = dgvPersonel.CurrentRow.Cells["PersonelID"].Value.ToString();
            txtPersonelAdSoyad.Text = dgvPersonel.CurrentRow.Cells["AdSoyad"].Value.ToString();
            txtPersonelGorev.Text = dgvPersonel.CurrentRow.Cells["Gorev"].Value?.ToString();
            txtPersonelTel.Text = dgvPersonel.CurrentRow.Cells["Telefon"].Value?.ToString();
        }

        private void PersonelTemizle() { txtPersonelId.Text = ""; txtPersonelAdSoyad.Text = ""; txtPersonelGorev.Text = ""; txtPersonelTel.Text = ""; }

        // ------------------- SIPARIS -------------------
        private TabPage BuildSiparisTab()
        {
            TabPage page = new TabPage("Siparişler");
            dgvSiparis = MakeGrid();
            dgvSiparis.CellClick += (s, e) => SiparisSatirSec();
            page.Controls.Add(dgvSiparis);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtSiparisId = AddField(pnl, "Sipariş ID:", 20, ref y, true);

            pnl.Controls.Add(new Label { Text = "Müşteri:", Left = 20, Top = y + 3, Width = 100 });
            cmbSiparisMusteri = new ComboBox { Left = 130, Top = y, Width = 260, DropDownStyle = ComboBoxStyle.DropDownList };
            pnl.Controls.Add(cmbSiparisMusteri); y += 35;

            pnl.Controls.Add(new Label { Text = "Personel:", Left = 20, Top = y + 3, Width = 100 });
            cmbSiparisPersonel = new ComboBox { Left = 130, Top = y, Width = 260, DropDownStyle = ComboBoxStyle.DropDownList };
            pnl.Controls.Add(cmbSiparisPersonel); y += 35;

            pnl.Controls.Add(new Label { Text = "Durum:", Left = 20, Top = y + 3, Width = 100 });
            cmbSiparisDurum = new ComboBox { Left = 130, Top = y, Width = 260, DropDownStyle = ComboBoxStyle.DropDownList };
            cmbSiparisDurum.Items.AddRange(new object[] { "Hazirlaniyor", "Odeme Alindi", "Kargoda", "Tamamlandi", "Iptal" });
            cmbSiparisDurum.SelectedIndex = 0;
            pnl.Controls.Add(cmbSiparisDurum); y += 35;

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => SiparisListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => SiparisEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => SiparisGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => SiparisSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => { txtSiparisId.Text = ""; cmbSiparisDurum.SelectedIndex = 0; }));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void SiparisListele() { dgvSiparis.DataSource = _db.GetTable("sp_SiparisListele"); }

        private void SiparisEkle()
        {
            if (cmbSiparisMusteri.SelectedValue == null || cmbSiparisPersonel.SelectedValue == null) { MessageBox.Show("Müşteri ve personel seç."); return; }
            DataTable dt = _db.GetTable("sp_SiparisEkle",
                new SqlParameter("@MusteriID", cmbSiparisMusteri.SelectedValue),
                new SqlParameter("@PersonelID", cmbSiparisPersonel.SelectedValue),
                new SqlParameter("@Durum", cmbSiparisDurum.Text));
            SiparisListele();
            if (dt.Rows.Count > 0)
                MessageBox.Show("Sipariş oluşturuldu. Yeni Sipariş ID: " + dt.Rows[0][0].ToString());
        }

        private void SiparisGuncelle()
        {
            if (!int.TryParse(txtSiparisId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            _db.Execute("sp_SiparisGuncelle",
                new SqlParameter("@SiparisID", id),
                new SqlParameter("@MusteriID", cmbSiparisMusteri.SelectedValue),
                new SqlParameter("@PersonelID", cmbSiparisPersonel.SelectedValue),
                new SqlParameter("@Durum", cmbSiparisDurum.Text));
            SiparisListele();
        }

        private void SiparisSil()
        {
            if (!int.TryParse(txtSiparisId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Sipariş ve bağlı detay/ödemeler silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_SiparisSil", new SqlParameter("@SiparisID", id));
            SiparisListele(); DetayListele(); OdemeListele();
        }

        private void SiparisSatirSec()
        {
            if (dgvSiparis.CurrentRow == null) return;
            txtSiparisId.Text = dgvSiparis.CurrentRow.Cells["SiparisID"].Value.ToString();
            cmbSiparisMusteri.SelectedValue = Convert.ToInt32(dgvSiparis.CurrentRow.Cells["MusteriID"].Value);
            cmbSiparisPersonel.SelectedValue = Convert.ToInt32(dgvSiparis.CurrentRow.Cells["PersonelID"].Value);
            cmbSiparisDurum.Text = dgvSiparis.CurrentRow.Cells["Durum"].Value.ToString();
        }
        // ------------------- SIPARIS DETAY -------------------
        private TabPage BuildDetayTab()
        {
            TabPage page = new TabPage("Sipariş Detay");
            dgvDetay = MakeGrid();
            dgvDetay.CellClick += (s, e) => DetaySatirSec();
            page.Controls.Add(dgvDetay);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtDetayId = AddField(pnl, "Detay ID:", 20, ref y, true);
            txtDetaySiparisId = AddField(pnl, "Sipariş ID:", 20, ref y, false);

            pnl.Controls.Add(new Label { Text = "Ürün:", Left = 20, Top = y + 3, Width = 100 });
            cmbDetayUrun = new ComboBox { Left = 130, Top = y, Width = 320, DropDownStyle = ComboBoxStyle.DropDownList };
            pnl.Controls.Add(cmbDetayUrun); y += 35;

            txtDetayAdet = AddField(pnl, "Adet:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Width = 850;
            buttons.Controls.Add(MakeButton("Listele (Tümü)", (s, e) => DetayListele()));
            buttons.Controls.Add(MakeButton("Siparişe Göre", (s, e) => DetayListeleBySiparis()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => DetayEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => DetayGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => DetaySil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => DetayTemizle()));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void DetayListele()
        {
            dgvDetay.DataSource = _db.GetTable("sp_SiparisDetayListele", new SqlParameter("@SiparisID", DBNull.Value));
        }

        private void DetayListeleBySiparis()
        {
            if (!int.TryParse(txtDetaySiparisId.Text, out int siparisId)) { MessageBox.Show("Sipariş ID gir."); return; }
            dgvDetay.DataSource = _db.GetTable("sp_SiparisDetayListele", new SqlParameter("@SiparisID", siparisId));
        }

        private void DetayEkle()
        {
            if (!int.TryParse(txtDetaySiparisId.Text, out int siparisId)) { MessageBox.Show("Sipariş ID geçerli değil."); return; }
            if (cmbDetayUrun.SelectedValue == null) { MessageBox.Show("Ürün seç."); return; }
            if (!int.TryParse(txtDetayAdet.Text, out int adet) || adet <= 0) { MessageBox.Show("Adet geçerli değil."); return; }

            _db.Execute("sp_SiparisDetayEkle",
                new SqlParameter("@SiparisID", siparisId),
                new SqlParameter("@UrunID", cmbDetayUrun.SelectedValue),
                new SqlParameter("@Adet", adet));
            DetayListele(); SiparisListele(); UrunListele(); // trigger stok/toplam gunceller
            DetayTemizle();
        }

        private void DetayGuncelle()
        {
            if (!int.TryParse(txtDetayId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (!int.TryParse(txtDetaySiparisId.Text, out int siparisId)) { MessageBox.Show("Sipariş ID geçerli değil."); return; }
            if (!int.TryParse(txtDetayAdet.Text, out int adet) || adet <= 0) { MessageBox.Show("Adet geçerli değil."); return; }

            _db.Execute("sp_SiparisDetayGuncelle",
                new SqlParameter("@DetayID", id),
                new SqlParameter("@SiparisID", siparisId),
                new SqlParameter("@UrunID", cmbDetayUrun.SelectedValue),
                new SqlParameter("@Adet", adet));
            DetayListele(); SiparisListele(); UrunListele();
        }

        private void DetaySil()
        {
            if (!int.TryParse(txtDetayId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Detay silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_SiparisDetaySil", new SqlParameter("@DetayID", id));
            DetayListele(); SiparisListele(); UrunListele(); DetayTemizle();
        }

        private void DetaySatirSec()
        {
            if (dgvDetay.CurrentRow == null) return;
            txtDetayId.Text = dgvDetay.CurrentRow.Cells["DetayID"].Value.ToString();
            txtDetaySiparisId.Text = dgvDetay.CurrentRow.Cells["SiparisID"].Value.ToString();
            cmbDetayUrun.SelectedValue = Convert.ToInt32(dgvDetay.CurrentRow.Cells["UrunID"].Value);
            txtDetayAdet.Text = dgvDetay.CurrentRow.Cells["Adet"].Value.ToString();
        }

        private void DetayTemizle() { txtDetayId.Text = ""; txtDetaySiparisId.Text = ""; txtDetayAdet.Text = ""; }

        // ------------------- ODEME -------------------
        private TabPage BuildOdemeTab()
        {
            TabPage page = new TabPage("Ödemeler");
            dgvOdeme = MakeGrid();
            dgvOdeme.CellClick += (s, e) => OdemeSatirSec();
            page.Controls.Add(dgvOdeme);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtOdemeId = AddField(pnl, "Ödeme ID:", 20, ref y, true);
            txtOdemeSiparisId = AddField(pnl, "Sipariş ID:", 20, ref y, false);

            pnl.Controls.Add(new Label { Text = "Ödeme Yöntemi:", Left = 20, Top = y + 3, Width = 100 });
            cmbOdemeYontem = new ComboBox { Left = 130, Top = y, Width = 220, DropDownStyle = ComboBoxStyle.DropDownList };
            cmbOdemeYontem.Items.AddRange(new object[] { "Nakit", "Kredi Karti", "Havale" });
            cmbOdemeYontem.SelectedIndex = 0;
            pnl.Controls.Add(cmbOdemeYontem); y += 35;

            txtOdemeTutar = AddField(pnl, "Tutar:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => OdemeListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => OdemeEkle()));
            buttons.Controls.Add(MakeButton("Güncelle", (s, e) => OdemeGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => OdemeSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => OdemeTemizle()));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void OdemeListele() { dgvOdeme.DataSource = _db.GetTable("sp_OdemeListele"); }

        private void OdemeEkle()
        {
            if (!int.TryParse(txtOdemeSiparisId.Text, out int siparisId)) { MessageBox.Show("Sipariş ID geçerli değil."); return; }
            if (!decimal.TryParse(txtOdemeTutar.Text, out decimal tutar)) { MessageBox.Show("Tutar geçerli değil."); return; }
            _db.Execute("sp_OdemeEkle",
                new SqlParameter("@SiparisID", siparisId),
                new SqlParameter("@OdemeYontemi", cmbOdemeYontem.Text),
                new SqlParameter("@Tutar", tutar));
            OdemeListele(); SiparisListele(); // trigger siparis durumunu guncelleyebilir
            OdemeTemizle();
        }

        private void OdemeGuncelle()
        {
            if (!int.TryParse(txtOdemeId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (!int.TryParse(txtOdemeSiparisId.Text, out int siparisId)) { MessageBox.Show("Sipariş ID geçerli değil."); return; }
            if (!decimal.TryParse(txtOdemeTutar.Text, out decimal tutar)) { MessageBox.Show("Tutar geçerli değil."); return; }
            _db.Execute("sp_OdemeGuncelle",
                new SqlParameter("@OdemeID", id),
                new SqlParameter("@SiparisID", siparisId),
                new SqlParameter("@OdemeYontemi", cmbOdemeYontem.Text),
                new SqlParameter("@Tutar", tutar));
            OdemeListele();
        }

        private void OdemeSil()
        {
            if (!int.TryParse(txtOdemeId.Text, out int id)) { MessageBox.Show("Önce kayıt seç."); return; }
            if (MessageBox.Show("Ödeme silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_OdemeSil", new SqlParameter("@OdemeID", id));
            OdemeListele(); OdemeTemizle();
        }

        private void OdemeSatirSec()
        {
            if (dgvOdeme.CurrentRow == null) return;
            txtOdemeId.Text = dgvOdeme.CurrentRow.Cells["OdemeID"].Value.ToString();
            txtOdemeSiparisId.Text = dgvOdeme.CurrentRow.Cells["SiparisID"].Value.ToString();
            cmbOdemeYontem.Text = dgvOdeme.CurrentRow.Cells["OdemeYontemi"].Value.ToString();
            txtOdemeTutar.Text = dgvOdeme.CurrentRow.Cells["Tutar"].Value.ToString();
        }

        private void OdemeTemizle() { txtOdemeId.Text = ""; txtOdemeSiparisId.Text = ""; txtOdemeTutar.Text = ""; cmbOdemeYontem.SelectedIndex = 0; }

        // ------------------- RAPORLAR / VIEW -------------------
        private TabPage BuildRaporTab()
        {
            TabPage page = new TabPage("Raporlar / Sorgular");

            Panel top = new Panel { Dock = DockStyle.Top, Height = 60, Padding = new Padding(10) };
            Label lbl = new Label { Text = "Rapor seç:", Left = 10, Top = 18, Width = 70 };
            cmbRapor = new ComboBox { Left = 90, Top = 15, Width = 420, DropDownStyle = ComboBoxStyle.DropDownList };
            cmbRapor.Items.AddRange(new object[] {
                "Magaza Ozeti (View)",
                "Urun Listesi (View)",
                "Siparis Ozet (View)",
                "Siparis Detayli (View)",
                "Musteri Detay (View)",
                "Personel Detay (View)",
                "Musteri Harcama Ozeti (View)",
                "Kategori Satis Ozeti (View)",
                "Odeme Ozet (View)",
                "Imza Gunleri (View)",
                "En Pahali Urun",
                "En Cok Urun Satin Alan Musteri",
                "Stogu Azalan Urunler (<10)"
            });
            cmbRapor.SelectedIndex = 0;
            Button btnGetir = MakeButton("Getir", (s, e) => RaporGetir());
            btnGetir.Left = 530; btnGetir.Top = 13;
            top.Controls.Add(lbl); top.Controls.Add(cmbRapor); top.Controls.Add(btnGetir);
            page.Controls.Add(top);

            dgvRapor = MakeGrid();
            dgvRapor.Dock = DockStyle.Fill;
            page.Controls.Add(dgvRapor);
            return page;
        }

        private void RaporGetir()
        {
            // Raporlar da stored procedure ile getiriliyor (sorgu metni uygulamada yok).
            string sp = null;
            switch (cmbRapor.SelectedIndex)
            {
                case 0: sp = "sp_RaporMagazaOzet"; break;
                case 1: sp = "sp_RaporUrunListesi"; break;
                case 2: sp = "sp_RaporSiparisOzet"; break;
                case 3: sp = "sp_RaporSiparisDetayli"; break;
                case 4: sp = "sp_RaporMusteriDetay"; break;
                case 5: sp = "sp_RaporPersonelDetay"; break;
                case 6: sp = "sp_RaporMusteriHarcama"; break;
                case 7: sp = "sp_RaporKategoriSatis"; break;
                case 8: sp = "sp_RaporOdemeOzet"; break;
                case 9: sp = "sp_RaporImzaGunleri"; break;
                case 10: sp = "sp_RaporEnPahaliUrun"; break;
                case 11: sp = "sp_RaporEnCokSatanMusteri"; break;
                case 12: sp = "sp_RaporStokAzalan"; break;
            }
            if (sp != null)
                dgvRapor.DataSource = _db.GetTable(sp);
        }

        // ------------------- HELPERS -------------------
        private DataGridView MakeGrid()
        {
            DataGridView grid = new DataGridView
            {
                Dock = DockStyle.Top,
                Height = 320,
                ReadOnly = true,
                AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
                SelectionMode = DataGridViewSelectionMode.FullRowSelect,
                MultiSelect = false,
                BackgroundColor = Color.FromArgb(255, 249, 226),
                GridColor = Color.FromArgb(12, 35, 84)
            };
            grid.ColumnHeadersDefaultCellStyle.BackColor = Color.FromArgb(12, 35, 84);
            grid.ColumnHeadersDefaultCellStyle.ForeColor = Color.Gold;
            grid.AlternatingRowsDefaultCellStyle.BackColor = Color.FromArgb(255, 240, 190);
            grid.EnableHeadersVisualStyles = false;
            return grid;
        }

        private FlowLayoutPanel MakeButtonPanel(int left, int top)
        {
            return new FlowLayoutPanel { Left = left, Top = top, Width = 800, Height = 45 };
        }

        private TextBox AddField(Panel pnl, string label, int left, ref int y, bool readOnly)
        {
            Label lbl = new Label { Text = label, Left = left, Top = y + 3, Width = 100 };
            TextBox txt = new TextBox { Left = left + 110, Top = y, Width = 260, ReadOnly = readOnly };
            if (readOnly) txt.BackColor = Color.WhiteSmoke;
            pnl.Controls.Add(lbl);
            pnl.Controls.Add(txt);
            y += 35;
            return txt;
        }

        private Button MakeButton(string text, EventHandler onClick)
        {
            Button btn = new Button { Text = text, Width = 130, Height = 32, Margin = new Padding(4) };
            btn.Click += onClick;
            return btn;
        }

        private object NullIfEmpty(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? (object)DBNull.Value : value.Trim();
        }

        private void KategoriComboDoldur() { BindCombo(cmbUrunKategori, "sp_KategoriListele", "KategoriAdi", "KategoriID"); BindCombo(cmbImzaKategori, "sp_KategoriListele", "KategoriAdi", "KategoriID"); }
        private void TedarikciComboDoldur() { BindCombo(cmbUrunTedarikci, "sp_TedarikciListele", "FirmaAdi", "TedarikciID"); }
        private void MusteriComboDoldur() { BindCombo(cmbSiparisMusteri, "sp_MusteriListele", "AdSoyad", "MusteriID"); }
        private void PersonelComboDoldur() { BindCombo(cmbSiparisPersonel, "sp_PersonelListele", "AdSoyad", "PersonelID"); }
        private void UrunComboDoldur() { BindCombo(cmbDetayUrun, "sp_UrunListele", "UrunAdi", "UrunID"); }
        private void ImzaKategoriComboDoldur() { BindCombo(cmbImzaKategori, "sp_KategoriListele", "KategoriAdi", "KategoriID"); }

        private void BindCombo(ComboBox combo, string sp, string display, string value)
        {
            try
            {
                DataTable dt = _db.GetTable(sp);
                combo.DataSource = dt;
                combo.DisplayMember = display;
                combo.ValueMember = value;
            }
            catch { }
        }

        // ------------------- IMZA GUNLERI -------------------
        private TabPage BuildImzaTab()
        {
            TabPage page = new TabPage("Imza Gunleri");
            dgvImza = MakeGrid();
            dgvImza.CellClick += (s, e) => ImzaSatirSec();
            page.Controls.Add(dgvImza);

            Panel pnl = new Panel { Dock = DockStyle.Fill, Padding = new Padding(10) };
            page.Controls.Add(pnl);
            int y = 10;
            txtImzaId = AddField(pnl, "Imza ID:", 20, ref y, true);

            pnl.Controls.Add(new Label { Text = "Kategori:", Left = 20, Top = y + 3, Width = 100 });
            cmbImzaKategori = new ComboBox { Left = 130, Top = y, Width = 260, DropDownStyle = ComboBoxStyle.DropDownList };
            pnl.Controls.Add(cmbImzaKategori); y += 35;

            txtImzaOyuncu = AddField(pnl, "Oyuncu Adi:", 20, ref y, false);
            txtImzaTarih = AddField(pnl, "Tarih (gg.aa.yyyy):", 20, ref y, false);
            txtImzaAciklama = AddField(pnl, "Aciklama:", 20, ref y, false);

            FlowLayoutPanel buttons = MakeButtonPanel(20, y + 10);
            buttons.Controls.Add(MakeButton("Listele", (s, e) => ImzaListele()));
            buttons.Controls.Add(MakeButton("Ekle", (s, e) => ImzaEkle()));
            buttons.Controls.Add(MakeButton("Guncelle", (s, e) => ImzaGuncelle()));
            buttons.Controls.Add(MakeButton("Sil", (s, e) => ImzaSil()));
            buttons.Controls.Add(MakeButton("Temizle", (s, e) => ImzaTemizle()));
            pnl.Controls.Add(buttons);
            return page;
        }

        private void ImzaListele() { dgvImza.DataSource = _db.GetTable("sp_ImzaGunuListele"); }

        private void ImzaEkle()
        {
            if (cmbImzaKategori.SelectedValue == null) { MessageBox.Show("Kategori sec."); return; }
            if (string.IsNullOrWhiteSpace(txtImzaOyuncu.Text)) { MessageBox.Show("Oyuncu adi bos olamaz."); return; }
            if (!DateTime.TryParse(txtImzaTarih.Text.Trim(), out DateTime tarih)) { MessageBox.Show("Tarih gecerli degil. Orn: 10.01.2026"); return; }

            _db.Execute("sp_ImzaGunuEkle",
                new SqlParameter("@KategoriID", cmbImzaKategori.SelectedValue),
                new SqlParameter("@OyuncuAdi", txtImzaOyuncu.Text.Trim()),
                new SqlParameter("@EtkinlikTarihi", tarih.Date),
                new SqlParameter("@Aciklama", NullIfEmpty(txtImzaAciklama.Text)));
            ImzaListele(); ImzaTemizle();
        }

        private void ImzaGuncelle()
        {
            if (!int.TryParse(txtImzaId.Text, out int id)) { MessageBox.Show("Once kayit sec."); return; }
            if (!DateTime.TryParse(txtImzaTarih.Text.Trim(), out DateTime tarih)) { MessageBox.Show("Tarih gecerli degil."); return; }

            _db.Execute("sp_ImzaGunuGuncelle",
                new SqlParameter("@ImzaID", id),
                new SqlParameter("@KategoriID", cmbImzaKategori.SelectedValue),
                new SqlParameter("@OyuncuAdi", txtImzaOyuncu.Text.Trim()),
                new SqlParameter("@EtkinlikTarihi", tarih.Date),
                new SqlParameter("@Aciklama", NullIfEmpty(txtImzaAciklama.Text)));
            ImzaListele();
        }

        private void ImzaSil()
        {
            if (!int.TryParse(txtImzaId.Text, out int id)) { MessageBox.Show("Once kayit sec."); return; }
            if (MessageBox.Show("Secili imza gunu silinsin mi?", "Onay", MessageBoxButtons.YesNo) != DialogResult.Yes) return;
            _db.Execute("sp_ImzaGunuSil", new SqlParameter("@ImzaID", id));
            ImzaListele(); ImzaTemizle();
        }

        private void ImzaSatirSec()
        {
            if (dgvImza.CurrentRow == null) return;
            txtImzaId.Text = dgvImza.CurrentRow.Cells["ImzaID"].Value.ToString();
            cmbImzaKategori.SelectedValue = Convert.ToInt32(dgvImza.CurrentRow.Cells["KategoriID"].Value);
            txtImzaOyuncu.Text = dgvImza.CurrentRow.Cells["OyuncuAdi"].Value.ToString();
            txtImzaTarih.Text = Convert.ToDateTime(dgvImza.CurrentRow.Cells["EtkinlikTarihi"].Value).ToString("dd.MM.yyyy");
            txtImzaAciklama.Text = dgvImza.CurrentRow.Cells["Aciklama"].Value?.ToString();
        }

        private void ImzaTemizle() { txtImzaId.Text = ""; txtImzaOyuncu.Text = ""; txtImzaTarih.Text = ""; txtImzaAciklama.Text = ""; }
    }
}

