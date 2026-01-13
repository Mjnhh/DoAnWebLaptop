using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop
{
    public partial class DonHangCuaToi : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["MaKH"] == null)
            {
                Response.Redirect("DangNhap.aspx?returnUrl=" + Server.UrlEncode("DonHangCuaToi.aspx"));
                return;
            }

            if (!IsPostBack)
            {
                if (lblMessage != null && Convert.ToString(Request.QueryString["success"]) == "1")
                {
                    lblMessage.CssClass = "alert alert-success";
                    lblMessage.Text = "Đặt hàng thành công!";
                }
            }
        }
    }
}