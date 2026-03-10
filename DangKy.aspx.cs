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
    public partial class DangKy : System.Web.UI.Page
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

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            var tenDN = (txtTenDN.Text ?? string.Empty).Trim();
            var hoTen = (txtHoTen.Text ?? string.Empty).Trim();
            var matKhau = (txtMatKhau.Text ?? string.Empty).Trim();
            var email = (txtEmail.Text ?? string.Empty).Trim();
            var dienThoai = (txtDienThoai.Text ?? string.Empty).Trim();
            var diaChi = (txtDiaChi.Text ?? string.Empty).Trim();

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs))
            {
                ShowError("Thiếu cấu hình kết nối database.");
                return;
            }

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();

                    using (var cmdCheck = new SqlCommand("SELECT COUNT(1) FROM KhachHang WHERE TenDN=@TenDN", conn))
                    {
                        cmdCheck.Parameters.AddWithValue("@TenDN", tenDN);
                        var exists = Convert.ToInt32(cmdCheck.ExecuteScalar());
                        if (exists > 0)
                        {
                            ShowError("Tên đăng nhập đã tồn tại. Vui lòng chọn tên khác.");
                            return;
                        }
                    }

                    int maKH;
                    using (var cmdIns = new SqlCommand(@"INSERT INTO KhachHang (TenDN, MatKhau, HoTen, Email, DienThoai, DiaChi)
VALUES (@TenDN, @MatKhau, @HoTen, NULLIF(@Email,''), NULLIF(@DienThoai,''), NULLIF(@DiaChi,''));
SELECT CAST(SCOPE_IDENTITY() AS INT);", conn))
                    {
                        cmdIns.Parameters.AddWithValue("@TenDN", tenDN);
                        cmdIns.Parameters.AddWithValue("@MatKhau", PasswordHelper.Hash(matKhau));
                        cmdIns.Parameters.AddWithValue("@HoTen", hoTen);
                        cmdIns.Parameters.AddWithValue("@Email", email);
                        cmdIns.Parameters.AddWithValue("@DienThoai", dienThoai);
                        cmdIns.Parameters.AddWithValue("@DiaChi", diaChi);

                        maKH = Convert.ToInt32(cmdIns.ExecuteScalar());
                    }

                    Session["MaKH"] = maKH;
                    Session["HoTenKH"] = hoTen;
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
                ShowError("Không thể đăng ký. Vui lòng thử lại.");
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