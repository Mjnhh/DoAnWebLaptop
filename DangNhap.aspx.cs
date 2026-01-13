using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace WebBanLaptop
{
    public partial class DangNhap : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["MaKH"] != null)
                {
                    Response.Redirect("Default.aspx");
                    return;
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            var tenDN = (txtTenDN.Text ?? string.Empty).Trim();
            var matKhau = (txtMatKhau.Text ?? string.Empty).Trim();

            if (string.IsNullOrWhiteSpace(tenDN) || string.IsNullOrWhiteSpace(matKhau))
            {
                ShowError("Vui lòng nhập đầy đủ thông tin đăng nhập.");
                return;
            }

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs))
            {
                ShowError("Thiếu cấu hình kết nối database.");
                return;
            }

            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(@"SELECT TOP 1 MaKH, HoTen
FROM KhachHang
WHERE TenDN=@TenDN AND MatKhau=@MatKhau AND TrangThai=1", conn))
                {
                    cmd.Parameters.AddWithValue("@TenDN", tenDN);
                    cmd.Parameters.AddWithValue("@MatKhau", matKhau);

                    conn.Open();
                    using (var rd = cmd.ExecuteReader())
                    {
                        if (!rd.Read())
                        {
                            ShowError("Sai tên đăng nhập hoặc mật khẩu.");
                            return;
                        }

                        Session["MaKH"] = Convert.ToInt32(rd["MaKH"]);
                        Session["HoTenKH"] = Convert.ToString(rd["HoTen"]);
                    }
                }

                var returnUrl = Convert.ToString(Request.QueryString["returnUrl"]);
                if (!string.IsNullOrWhiteSpace(returnUrl))
                {
                    Response.Redirect(returnUrl);
                    return;
                }

                Response.Redirect("Default.aspx");
            }
            catch
            {
                ShowError("Không thể đăng nhập. Vui lòng thử lại.");
            }
        }

        private void ShowError(string message)
        {
            if (lblMessage == null) return;
            lblMessage.CssClass = "alert alert-danger";
            lblMessage.Text = message;
        }
    }
}