using System;
using System.Configuration;
using System.Data.SqlClient;

namespace WebBanLaptop
{
    public partial class QuenMatKhau : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["MaKH"] != null)
                Response.Redirect("Default.aspx");
        }

        protected void btnSendOTP_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            var tenDN = (txtTenDN.Text ?? string.Empty).Trim();
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) { ShowError("Loi he thong."); return; }

            try
            {
                int maKH = 0;
                string email = null, hoTen = null;

                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand(
                    "SELECT TOP 1 MaKH, Email, HoTen FROM KhachHang WHERE TenDN=@TenDN AND TrangThai=1", conn))
                {
                    cmd.Parameters.AddWithValue("@TenDN", tenDN);
                    conn.Open();
                    using (var rd = cmd.ExecuteReader())
                    {
                        if (rd.Read())
                        {
                            maKH = Convert.ToInt32(rd["MaKH"]);
                            email = Convert.ToString(rd["Email"]);
                            hoTen = Convert.ToString(rd["HoTen"]);
                        }
                    }
                }

                if (maKH <= 0 || string.IsNullOrWhiteSpace(email))
                {
                    ShowError("Ten dang nhap khong ton tai hoac tai khoan chua co email. Vui long lien he ho tro.");
                    return;
                }

                var otp = new Random().Next(100000, 999999).ToString();
                Session["ForgotOTP"] = otp;
                Session["ForgotMaKH"] = maKH;
                Session["ForgotOTPExpiry"] = DateTime.Now.AddMinutes(10);

                EmailService.SendOTP(email, hoTen, otp);

                var parts = email.Split('@');
                var masked = (parts[0].Length > 3 ? parts[0].Substring(0, 3) : parts[0]) + "***@" + (parts.Length > 1 ? parts[1] : "");
                lblMaskedEmail.Text = masked;

                pnlStep1.Visible = false;
                pnlStep2.Visible = true;
            }
            catch
            {
                ShowError("Khong the gui email. Vui long thu lai sau.");
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            var inputOTP = (txtOTP.Text ?? string.Empty).Trim();
            var newPwd = txtNewPassword.Text ?? string.Empty;

            var storedOTP = Convert.ToString(Session["ForgotOTP"]);
            var maKH = Session["ForgotMaKH"];
            var expiry = Session["ForgotOTPExpiry"];

            if (string.IsNullOrWhiteSpace(storedOTP) || maKH == null)
            {
                ShowError("Phien dat lai mat khau da het han. Vui long thu lai.");
                pnlStep2.Visible = false;
                pnlStep1.Visible = true;
                return;
            }

            if (expiry != null && DateTime.Now > (DateTime)expiry)
            {
                ShowError("Ma OTP da het han (10 phut). Vui long yeu cau ma moi.");
                return;
            }

            if (inputOTP != storedOTP)
            {
                ShowError("Ma OTP khong chinh xac. Vui long kiem tra lai.");
                return;
            }

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) { ShowError("Loi he thong."); return; }

            try
            {
                using (var conn = new SqlConnection(cs))
                using (var cmd = new SqlCommand("UPDATE KhachHang SET MatKhau=@MatKhau WHERE MaKH=@MaKH", conn))
                {
                    cmd.Parameters.AddWithValue("@MatKhau", PasswordHelper.Hash(newPwd));
                    cmd.Parameters.AddWithValue("@MaKH", Convert.ToInt32(maKH));
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                Session.Remove("ForgotOTP");
                Session.Remove("ForgotMaKH");
                Session.Remove("ForgotOTPExpiry");

                pnlStep2.Visible = false;
                pnlSuccess.Visible = true;
            }
            catch
            {
                ShowError("Khong the cap nhat mat khau. Vui long thu lai.");
            }
        }

        protected void btnBackStep1_Click(object sender, EventArgs e)
        {
            pnlStep2.Visible = false;
            pnlStep1.Visible = true;
            Session.Remove("ForgotOTP");
            Session.Remove("ForgotMaKH");
        }

        private void ShowError(string message)
        {
            lblError.Text = message;
            lblError.Visible = true;
        }
    }
}
