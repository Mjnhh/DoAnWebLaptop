using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop.Admin
{
    public partial class KhachHang : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void gvKhachHang_RowUpdated(object sender, GridViewUpdatedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Cập nhật khách hàng thành công!');", true);
            else { e.ExceptionHandled = true; ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Cập nhật thất bại.');", true); }
        }

        protected void gvKhachHang_RowDeleted(object sender, GridViewDeletedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Đã xóa khách hàng!');", true);
            else { e.ExceptionHandled = true; ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Xóa thất bại. Tài khoản có thể đang có đơn hàng liên kết.');", true); }
        }
    }
}