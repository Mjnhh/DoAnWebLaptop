using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.IO;

namespace WebBanLaptop.Admin
{
    public partial class Laptop : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void dvLaptop_ItemInserted(object sender, DetailsViewInsertedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Thêm laptop thành công!');", true);
            else
            {
                e.ExceptionHandled = true;
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Thêm thất bại. Vui lòng kiểm tra lại dữ liệu.');", true);
            }
        }

        protected void dvLaptop_ItemInserting(object sender, DetailsViewInsertEventArgs e)
        {
            var dv = sender as DetailsView;
            if (dv == null) return;

            // Default: no image
            e.Values["ImageUrl"] = DBNull.Value;

            var fu = dv.FindControl("fuImg") as FileUpload;
            if (fu == null || !fu.HasFile) return;

            var ext = (Path.GetExtension(fu.FileName) ?? string.Empty).ToLowerInvariant();
            if (ext != ".jpg" && ext != ".jpeg" && ext != ".png") return;

            try
            {
                var imagesDir = Server.MapPath("~/Images/");
                if (!Directory.Exists(imagesDir))
                    Directory.CreateDirectory(imagesDir);

                var fileName = "laptop-" + Guid.NewGuid().ToString("N").Substring(0, 8) + ext;
                fu.SaveAs(Path.Combine(imagesDir, fileName));
                e.Values["ImageUrl"] = fileName;
            }
            catch
            {
                // File save failed on server - proceed without image
            }
        }

        protected void gvLaptop_RowUpdated(object sender, GridViewUpdatedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Cập nhật laptop thành công!');", true);
            else
            {
                e.ExceptionHandled = true;
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Cập nhật thất bại. Vui lòng kiểm tra lại dữ liệu.');", true);
            }
        }

        protected void gvLaptop_RowDeleted(object sender, GridViewDeletedEventArgs e)
        {
            if (e.Exception == null)
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmSuccess('Đã xóa laptop thành công!');", true);
            else
            {
                e.ExceptionHandled = true;
                ScriptManager.RegisterStartupScript(this, GetType(), "notif", "showAdmError('Xóa thất bại. Laptop có thể đang liên kết với đơn hàng.');", true);
            }
        }
    }
}