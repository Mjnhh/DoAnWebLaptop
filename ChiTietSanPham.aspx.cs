using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop
{
    public partial class ChiTietSanPham : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                lblMessage.Text = string.Empty;
            }
        }

        protected void fvLaptop_ItemCommand(object sender, FormViewCommandEventArgs e)
        {
            if (e == null) return;

            if (e.CommandName != "AddToCart" && e.CommandName != "BuyNow") return;

            var arg = Convert.ToString(e.CommandArgument ?? string.Empty);
            var parts = arg.Split('|');
            if (parts.Length < 3)
            {
                lblMessage.Text = "<div class='alert alert-danger border-0 shadow-sm'>Không thể thêm sản phẩm vào giỏ.</div>";
                return;
            }

            int productId;
            if (!int.TryParse(parts[0], out productId))
            {
                lblMessage.Text = "<div class='alert alert-danger border-0 shadow-sm'>Mã sản phẩm không hợp lệ.</div>";
                return;
            }

            var productName = parts[1];
            decimal unitPrice;
            if (!decimal.TryParse(parts[2], out unitPrice)) unitPrice = 0;

            CartUtils.AddToCart(Session, productId, productName, unitPrice, 1);

            if (e.CommandName == "BuyNow")
            {
                Response.Redirect("GioHang.aspx");
                return;
            }

            lblMessage.Text = "<div class='alert alert-success border-0 shadow-sm'>Đã thêm vào giỏ hàng.</div>";
        }
    }
}