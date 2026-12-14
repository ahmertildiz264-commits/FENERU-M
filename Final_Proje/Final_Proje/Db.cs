using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace Final_Proje
{
    /// <summary>
    /// Tum veritabani erisimi tek yerde. Uygulamada hicbir yerde SQL query metni yok;
    /// her islem stored procedure ile ve CommandType.StoredProcedure ile yapilir.
    /// </summary>
    public class Db
    {
        private static bool _fallbackKullaniliyor;

        private static string ConnectionStringAl()
        {
            string ad = _fallbackKullaniliyor ? "FeneriumDB_SQLEXPRESS" : "FeneriumDB";
            ConnectionStringSettings ayar = ConfigurationManager.ConnectionStrings[ad];
            if (ayar == null)
                throw new InvalidOperationException("App.config icinde '" + ad + "' baglanti dizgisi yok.");
            return ayar.ConnectionString;
        }

        private static SqlConnection BaglantiAc()
        {
            if (!_fallbackKullaniliyor)
            {
                SqlConnection ilk = new SqlConnection(ConnectionStringAl());
                try
                {
                    ilk.Open();
                    return ilk;
                }
                catch (SqlException)
                {
                    ilk.Dispose();
                    _fallbackKullaniliyor = true; // SQLEXPRESS adresini dene
                }
            }

            SqlConnection conn = new SqlConnection(ConnectionStringAl());
            conn.Open();
            return conn;
        }

        private static SqlCommand KomutHazirla(string spAdi, SqlConnection conn, SqlParameter[] parametreler)
        {
            SqlCommand cmd = new SqlCommand(spAdi, conn);
            cmd.CommandType = CommandType.StoredProcedure; // hocanin istedigi: parameter type / SP
            if (parametreler != null && parametreler.Length > 0)
                cmd.Parameters.AddRange(parametreler);
            return cmd;
        }

        public DataTable GetTable(string spAdi, params SqlParameter[] parametreler)
        {
            DataTable dt = new DataTable();
            using (SqlConnection conn = BaglantiAc())
            using (SqlCommand cmd = KomutHazirla(spAdi, conn, parametreler))
            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
            {
                da.Fill(dt);
            }
            return dt;
        }

        public int Execute(string spAdi, params SqlParameter[] parametreler)
        {
            using (SqlConnection conn = BaglantiAc())
            using (SqlCommand cmd = KomutHazirla(spAdi, conn, parametreler))
            {
                return cmd.ExecuteNonQuery();
            }
        }

        public object ExecuteScalar(string spAdi, params SqlParameter[] parametreler)
        {
            using (SqlConnection conn = BaglantiAc())
            using (SqlCommand cmd = KomutHazirla(spAdi, conn, parametreler))
            {
                return cmd.ExecuteScalar();
            }
        }
    }
}
