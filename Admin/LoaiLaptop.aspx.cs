using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop.Admin
{
    public partial class LoaiLaptop : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void dvLoaiLaptop_ItemInserted(object sender, DetailsViewInsertedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Thêm danh mục thành công!');", true);
            else { e.ExceptionHandled = true; ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Thêm thất bại.');", true); }
        }

        protected void gvLoaiLaptop_RowUpdated(object sender, GridViewUpdatedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Cập nhật thành công!');", true);
            else { e.ExceptionHandled = true; ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Cập nhật thất bại.');", true); }
        }

        protected void gvLoaiLaptop_RowDeleted(object sender, GridViewDeletedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Đã xóa danh mục!');", true);
            else { e.ExceptionHandled = true; ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Xóa thất bại. Danh mục có thể đang được sử dụng.');", true); }
        }
    }
}