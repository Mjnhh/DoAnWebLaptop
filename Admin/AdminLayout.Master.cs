using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop.Admin
{
    public partial class AdminLayout : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var path = (Request != null && Request.Url != null) ? (Request.Url.AbsolutePath ?? string.Empty) : string.Empty;
            path = path.ToLowerInvariant();

            if (path.EndsWith("/admin/login.aspx") || path.EndsWith("/admin/logout.aspx"))
            {
                return;
            }

            if (Session["AdminUsername"] == null)
            {
                Response.Redirect("~/Admin/Login.aspx", true);
                return;
            }
        }
    }
}