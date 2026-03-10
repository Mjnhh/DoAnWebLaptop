using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;

namespace WebBanLaptop
{
    public partial class Layout : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var isLoggedIn = Session["MaKH"] != null;

                if (phGuestLinks != null) phGuestLinks.Visible = !isLoggedIn;
                if (phUserLinks != null) phUserLinks.Visible = isLoggedIn;

                if (isLoggedIn && lblUserName != null)
                {
                    lblUserName.Text = Convert.ToString(Session["HoTenKH"] ?? "Tài khoản");
                }

                if (timerNotif != null) timerNotif.Enabled = isLoggedIn;
            }
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            if (lblCartCount != null)
            {
                lblCartCount.Text = CartUtils.GetTotalQuantity(Session).ToString();
            }

            if (Session["MaKH"] != null)
            {
                int userId;
                if (int.TryParse(Convert.ToString(Session["MaKH"]), out userId))
                {
                    var unread = WebBanLaptop.NotificationService.GetUnreadCount(userId);
                    if (badgeNotif != null)
                    {
                        badgeNotif.InnerText = unread.ToString();
                        badgeNotif.Visible = unread > 0;
                    }

                    var notifications = WebBanLaptop.NotificationService.GetNotifications(userId);
                    if (rptNotif != null)
                    {
                        rptNotif.DataSource = notifications;
                        rptNotif.DataBind();
                    }
                    if (phNotifEmpty != null)
                    {
                        phNotifEmpty.Visible = !notifications.Any();
                    }
                }
            }
        }

        protected void timerNotif_Tick(object sender, EventArgs e)
        {
            // Update notification badge
            if (Session["MaKH"] != null)
            {
                int userId;
                if (int.TryParse(Convert.ToString(Session["MaKH"]), out userId))
                {
                    var unread = WebBanLaptop.NotificationService.GetUnreadCount(userId);
                    if (badgeNotif != null)
                    {
                        badgeNotif.InnerText = unread.ToString();
                        badgeNotif.Visible = unread > 0;
                    }
                }
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            var q = txtSearch != null ? (txtSearch.Text ?? string.Empty).Trim() : string.Empty;
            Response.Redirect("SanPham.aspx?q=" + Server.UrlEncode(q));
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Remove("MaKH");
            Session.Remove("HoTenKH");

            Response.Redirect("Default.aspx");
        }
    }
}
