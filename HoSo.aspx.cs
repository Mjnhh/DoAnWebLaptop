using System;
using System.Configuration;
using System.Data.SqlClient;

namespace WebBanLaptop
{
    public partial class HoSo : System.Web.UI.Page
    {
        public string ActiveTab { get; private set; } = "info";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["MaKH"] == null)
            {
                Response.Redirect("DangNhap.aspx?returnUrl=" + Server.UrlEncode("HoSo.aspx"));
                return;
            }

            if (!IsPostBack)
                LoadProfile();
        }

        private void LoadProfile()
        {
            int maKH = Convert.ToInt32(Session["MaKH"]);
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();

                    // Load profile info
                    using (var cmd = new SqlCommand(
                        "SELECT TenDN, HoTen, Email, DienThoai, DiaChi FROM KhachHang WHERE MaKH=@MaKH", conn))
                    {
                        cmd.Parameters.AddWithValue("@MaKH", maKH);
                        using (var rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                var hoTen = Convert.ToString(rd["HoTen"]);
                                var tenDN = Convert.ToString(rd["TenDN"]);
                                txtTenDNDisplay.Text = tenDN;
                                txtHoTen.Text = hoTen;
                                txtEmail.Text = Convert.ToString(rd["Email"]);
                                txtDienThoai.Text = Convert.ToString(rd["DienThoai"]);
                                txtDiaChi.Text = Convert.ToString(rd["DiaChi"]);
                                lblHoTen.Text = System.Web.HttpUtility.HtmlEncode(hoTen);
                                lblTenDN.Text = System.Web.HttpUtility.HtmlEncode(tenDN);
                                lblAvatar.Text = hoTen.Length > 0 ? hoTen[0].ToString().ToUpper() : "U";
                            }
                        }
                    }

                    // Load order stats
                    using (var cmd = new SqlCommand(
                        @"SELECT
                            COUNT(*) AS TotalOrders,
                            SUM(CASE WHEN TrangThai=N'Đã giao / Hoàn tất' THEN 1 ELSE 0 END) AS Completed
                          FROM DonHang WHERE MaKH=@MaKH", conn))
                    {
                        cmd.Parameters.AddWithValue("@MaKH", maKH);
                        using (var rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                lblTotalOrders.Text = Convert.ToString(rd["TotalOrders"]);
                                lblCompletedOrders.Text = Convert.ToString(rd["Completed"]);
                            }
                        }
                    }
                }
            }
            catch { }
        }

        protected void btnSaveInfo_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            ActiveTab = "info";
            int maKH = Convert.ToInt32(Session["MaKH"]);
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(
                    "UPDATE KhachHang SET HoTen=@HoTen, Email=@Email, DienThoai=NULLIF(@DienThoai,''), DiaChi=NULLIF(@DiaChi,'') WHERE MaKH=@MaKH", conn))
                {
                    cmd.Parameters.AddWithValue("@HoTen", (txtHoTen.Text ?? string.Empty).Trim());
                    cmd.Parameters.AddWithValue("@Email", (txtEmail.Text ?? string.Empty).Trim());
                    cmd.Parameters.AddWithValue("@DienThoai", (txtDienThoai.Text ?? string.Empty).Trim());
                    cmd.Parameters.AddWithValue("@DiaChi", (txtDiaChi.Text ?? string.Empty).Trim());
                    cmd.Parameters.AddWithValue("@MaKH", maKH);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                Session["HoTenKH"] = (txtHoTen.Text ?? string.Empty).Trim();

                lblInfoMsg.Text = "Cập nhật thông tin thành công!";
                lblInfoMsg.CssClass = "alert alert-success d-block mb-3";
                lblInfoMsg.Visible = true;
                LoadProfile();
            }
            catch
            {
                lblInfoMsg.Text = "Không thể lưu thông tin. Vui lòng thử lại.";
                lblInfoMsg.CssClass = "alert alert-danger d-block mb-3";
                lblInfoMsg.Visible = true;
            }
        }

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            ActiveTab = "pwd";
            int maKH = Convert.ToInt32(Session["MaKH"]);
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            var oldPwd = txtOldPassword.Text ?? string.Empty;
            var newPwd = txtNewPassword.Text ?? string.Empty;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();

                    // Verify old password
                    bool valid = false;
                    using (var cmd = new SqlCommand(
                        "SELECT COUNT(1) FROM KhachHang WHERE MaKH=@MaKH AND MatKhau=@MatKhau", conn))
                    {
                        cmd.Parameters.AddWithValue("@MaKH", maKH);
                        cmd.Parameters.AddWithValue("@MatKhau", PasswordHelper.Hash(oldPwd));
                        valid = Convert.ToInt32(cmd.ExecuteScalar()) > 0;
                    }

                    if (!valid)
                    {
                        lblPwdMsg.Text = "Mật khẩu hiện tại không chính xác.";
                        lblPwdMsg.CssClass = "alert alert-danger d-block mb-3";
                        lblPwdMsg.Visible = true;
                        return;
                    }

                    // Update password
                    using (var cmd = new SqlCommand(
                        "UPDATE KhachHang SET MatKhau=@MatKhau WHERE MaKH=@MaKH", conn))
                    {
                        cmd.Parameters.AddWithValue("@MatKhau", PasswordHelper.Hash(newPwd));
                        cmd.Parameters.AddWithValue("@MaKH", maKH);
                        cmd.ExecuteNonQuery();
                    }
                }

                txtOldPassword.Text = "";
                txtNewPassword.Text = "";
                txtConfirmPassword.Text = "";

                lblPwdMsg.Text = "Đổi mật khẩu thành công!";
                lblPwdMsg.CssClass = "alert alert-success d-block mb-3";
                lblPwdMsg.Visible = true;
            }
            catch
            {
                lblPwdMsg.Text = "Không thể đổi mật khẩu. Vui lòng thử lại.";
                lblPwdMsg.CssClass = "alert alert-danger d-block mb-3";
                lblPwdMsg.Visible = true;
            }
        }
    }
}
