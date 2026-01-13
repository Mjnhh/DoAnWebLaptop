using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop
{
    public partial class GioHang : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindCart();
            }
        }

        private void BindCart()
        {
            var cart = CartUtils.GetCart(Session);

            if (phEmpty != null) phEmpty.Visible = cart == null || cart.Count == 0;
            if (phCart != null) phCart.Visible = cart != null && cart.Count > 0;

            if (gvCart != null)
            {
                gvCart.DataSource = cart;
                gvCart.DataBind();
            }

            if (lblTotalQty != null)
            {
                lblTotalQty.Text = CartUtils.GetTotalQuantity(Session).ToString();
            }

            if (lblTotalAmount != null)
            {
                lblTotalAmount.Text = string.Format("{0:N0}đ", CartUtils.GetTotalAmount(Session));
            }
        }

        protected void gvCart_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (gvCart == null) return;
            if (e.CommandArgument == null) return;

            int rowIndex;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out rowIndex)) return;
            if (rowIndex < 0 || rowIndex >= gvCart.Rows.Count) return;

            var productIdObj = gvCart.DataKeys[rowIndex]?.Value;
            int productId;
            if (productIdObj == null || !int.TryParse(Convert.ToString(productIdObj), out productId)) return;

            if (string.Equals(e.CommandName, "UpdateItem", StringComparison.OrdinalIgnoreCase))
            {
                var row = gvCart.Rows[rowIndex];
                var txtQty = row.FindControl("txtQty") as TextBox;
                int qty;
                if (txtQty == null || !int.TryParse((txtQty.Text ?? string.Empty).Trim(), out qty))
                {
                    qty = 1;
                }

                CartUtils.UpdateQuantity(Session, productId, qty);
                BindCart();
                return;
            }

            if (string.Equals(e.CommandName, "RemoveItem", StringComparison.OrdinalIgnoreCase))
            {
                CartUtils.RemoveFromCart(Session, productId);
                BindCart();
                return;
            }
        }

        protected void btnClearCart_Click(object sender, EventArgs e)
        {
            CartUtils.ClearCart(Session);
            BindCart();
        }
    }
}