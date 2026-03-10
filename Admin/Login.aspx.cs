using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Data.SqlClient;

namespace WebBanLaptop.Admin
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["AdminUsername"] != null)
                {
                    Response.Redirect("Default.aspx", true);
                    return;
                }

                if (lblError != null) lblError.Visible = false;
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (lblError != null) lblError.Visible = false;

            var username = txtUsername != null ? (txtUsername.Text ?? string.Empty).Trim() : string.Empty;
            var password = txtPassword != null ? (txtPassword.Text ?? string.Empty) : string.Empty;

            if (string.IsNullOrWhiteSpace(username) || string.IsNullOrWhiteSpace(password))
            {
                if (lblError != null)
                {
                    lblError.Text = "Vui lòng nhập tài khoản và mật khẩu.";
                    lblError.Visible = true;
                }
                return;
            }

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"].ConnectionString;

            using (var conn = new SqlConnection(cs))
            using (var cmd = new SqlCommand("SELECT TOP 1 HoTen FROM AdminUsers WHERE Username = @u AND MatKhau = @p", conn))
            {
                cmd.Parameters.AddWithValue("@u", username);
                cmd.Parameters.AddWithValue("@p", PasswordHelper.Hash(password));

                conn.Open();
                var nameObj = cmd.ExecuteScalar();
                var fullName = nameObj != null ? Convert.ToString(nameObj) : null;

                if (!string.IsNullOrWhiteSpace(fullName))
                {
                    Session["AdminUsername"] = username;
                    Session["AdminFullName"] = fullName ?? username;
                    Response.Redirect("Default.aspx", true);
                    return;
                }
            }

            if (lblError != null)
            {
                lblError.Text = "Sai tài khoản hoặc mật khẩu.";
                lblError.Visible = true;
            }
        }
    }
}