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

                // Auto-login from Remember Me cookie
                var cookie = Request.Cookies["ASAP_RememberMe"];
                if (cookie != null && !string.IsNullOrWhiteSpace(cookie.Value))
                {
                    int savedMaKH;
                    if (int.TryParse(cookie.Value, out savedMaKH) && savedMaKH > 0)
                    {
                        var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
                        if (!string.IsNullOrWhiteSpace(cs))
                        {
                            try
                            {
                                using (var conn = new SqlConnection(cs))
                                using (var cmd = new SqlCommand(
                                    "SELECT TOP 1 MaKH, HoTen FROM KhachHang WHERE MaKH=@MaKH AND TrangThai=1", conn))
                                {
                                    cmd.Parameters.AddWithValue("@MaKH", savedMaKH);
                                    conn.Open();
                                    using (var rd = cmd.ExecuteReader())
                                    {
                                        if (rd.Read())
                                        {
                                            Session["MaKH"] = Convert.ToInt32(rd["MaKH"]);
                                            Session["HoTenKH"] = Convert.ToString(rd["HoTen"]);
                                            var returnUrl = Convert.ToString(Request.QueryString["returnUrl"]);
                                            if (!string.IsNullOrWhiteSpace(returnUrl))
                                                Response.Redirect(returnUrl);
                                            else
                                                Response.Redirect("Default.aspx");
                                            return;
                                        }
                                    }
                                }
                            }
                            catch { }
                        }
                        // Cookie invalid - clear it
                        var expiredCookie = new HttpCookie("ASAP_RememberMe") { Expires = DateTime.Now.AddDays(-1) };
                        Response.Cookies.Add(expiredCookie);
                    }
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
                using (var cmd = new SqlCommand(@"SELECT TOP 1 MaKH, HoTen, TrangThai
FROM KhachHang
WHERE TenDN=@TenDN AND MatKhau=@MatKhau", conn))
                {
                    cmd.Parameters.AddWithValue("@TenDN", tenDN);
                    cmd.Parameters.AddWithValue("@MatKhau", PasswordHelper.Hash(matKhau));

                    conn.Open();
                    using (var rd = cmd.ExecuteReader())
                    {
                        if (!rd.Read())
                        {
                            ShowError("Sai tên đăng nhập hoặc mật khẩu.");
                            return;
                        }

                        bool trangThai = Convert.ToBoolean(rd["TrangThai"]);
                        if (!trangThai)
                        {
                            ShowError("Tài khoản đã bị khóa, vui lòng liên hệ hỗ trợ.");
                            return;
                        }

                        Session["MaKH"] = Convert.ToInt32(rd["MaKH"]);
                        Session["HoTenKH"] = Convert.ToString(rd["HoTen"]);

                        if (Request.Form["chkRemember"] == "1")
                        {
                            var rememberCookie = new HttpCookie("ASAP_RememberMe", Convert.ToInt32(rd["MaKH"]).ToString());
                            rememberCookie.Expires = DateTime.Now.AddDays(30);
                            Response.Cookies.Add(rememberCookie);
                        }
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