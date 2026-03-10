using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop.Admin
{
    public partial class DonHang : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void gvDonHang_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            if (e == null) return;

            var maDH = Convert.ToInt32(gvDonHang.DataKeys[e.RowIndex].Values["MaDH"]);
            var maKH = Convert.ToInt32(gvDonHang.DataKeys[e.RowIndex].Values["MaKH"]);

            var newNguoiNhan = e.NewValues["NguoiNhan"] != null ? e.NewValues["NguoiNhan"].ToString() : string.Empty;
            var newDienThoai = e.NewValues["DienThoaiNhan"] != null ? e.NewValues["DienThoaiNhan"].ToString() : string.Empty;
            var newTrangThai = e.NewValues["TrangThai"] != null ? e.NewValues["TrangThai"].ToString() : string.Empty;

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"].ConnectionString;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();
                    using (var tran = conn.BeginTransaction())
                    {
                        // Get old status
                        string oldTrangThai;
                        using (var cmdOld = new SqlCommand("SELECT TrangThai FROM DonHang WHERE MaDH=@MaDH", conn, tran))
                        {
                            cmdOld.Parameters.AddWithValue("@MaDH", maDH);
                            oldTrangThai = Convert.ToString(cmdOld.ExecuteScalar());
                        }

                        // If changing to "Đã hủy" and was not already cancelled, restore stock
                        if (string.Equals(newTrangThai, "Đã hủy", StringComparison.OrdinalIgnoreCase)
                            && !string.Equals(oldTrangThai, "Đã hủy", StringComparison.OrdinalIgnoreCase))
                        {
                            using (var cmdItems = new SqlCommand("SELECT MaLaptop, SoLuong FROM CTDonHang WHERE MaDH=@MaDH", conn, tran))
                            {
                                cmdItems.Parameters.AddWithValue("@MaDH", maDH);
                                using (var rd = cmdItems.ExecuteReader())
                                {
                                    var items = new System.Collections.Generic.List<System.Tuple<int, int>>();
                                    while (rd.Read())
                                    {
                                        items.Add(new System.Tuple<int, int>(
                                            Convert.ToInt32(rd["MaLaptop"]),
                                            Convert.ToInt32(rd["SoLuong"])));
                                    }
                                    rd.Close();

                                    foreach (var item in items)
                                    {
                                        using (var cmdRestore = new SqlCommand(
                                            "UPDATE Laptop SET SoLuongTon = SoLuongTon + @SoLuong WHERE MaLaptop=@MaLaptop", conn, tran))
                                        {
                                            cmdRestore.Parameters.AddWithValue("@MaLaptop", item.Item1);
                                            cmdRestore.Parameters.AddWithValue("@SoLuong", item.Item2);
                                            cmdRestore.ExecuteNonQuery();
                                        }
                                    }
                                }
                            }
                        }

                        // Update the order
                        using (var cmdUpdate = new SqlCommand(
                            "UPDATE DonHang SET NguoiNhan=@NguoiNhan, DienThoaiNhan=@DienThoaiNhan, TrangThai=@TrangThai WHERE MaDH=@MaDH", conn, tran))
                        {
                            cmdUpdate.Parameters.AddWithValue("@NguoiNhan", newNguoiNhan);
                            cmdUpdate.Parameters.AddWithValue("@DienThoaiNhan", newDienThoai);
                            cmdUpdate.Parameters.AddWithValue("@TrangThai", newTrangThai);
                            cmdUpdate.Parameters.AddWithValue("@MaDH", maDH);
                            cmdUpdate.ExecuteNonQuery();
                        }

                        tran.Commit();
                    }
                }

                // Send notification + email to customer
                try
                {
                    var title = "Cập nhật đơn hàng #" + maDH;
                    var message = "Trạng thái: " + newTrangThai;
                    NotificationService.AddNotification(maKH, title, message);

                    // Send email
                    using (var conn2 = new SqlConnection(cs))
                    {
                        conn2.Open();
                        using (var cmdKH = new SqlCommand("SELECT Email, HoTen FROM KhachHang WHERE MaKH=@MaKH", conn2))
                        {
                            cmdKH.Parameters.AddWithValue("@MaKH", maKH);
                            using (var rd = cmdKH.ExecuteReader())
                            {
                                if (rd.Read())
                                {
                                    var email = Convert.ToString(rd["Email"]);
                                    var hoTen = Convert.ToString(rd["HoTen"]);
                                    if (!string.IsNullOrWhiteSpace(email))
                                    {
                                        EmailService.SendStatusUpdate(email, maDH, newTrangThai, hoTen);
                                    }
                                }
                            }
                        }
                    }
                }
                catch { }

                // Cancel the default SqlDataSource update since we handled it manually
                e.Cancel = true;
                gvDonHang.EditIndex = -1;
                gvDonHang.DataBind();

                ScriptManager.RegisterStartupScript(this, GetType(), "notif",
                    "showAdmSuccess('Cập nhật đơn hàng thành công!');", true);
            }
            catch
            {
                e.Cancel = true;
                gvDonHang.EditIndex = -1;
                gvDonHang.DataBind();

                ScriptManager.RegisterStartupScript(this, GetType(), "notif",
                    "showAdmError('Cập nhật thất bại. Vui lòng thử lại.');", true);
            }
        }

        protected void gvDonHang_RowUpdated(object sender, GridViewUpdatedEventArgs e)
        {
            // No longer needed - handled in RowUpdating
        }

        protected string GetStatusClass(object status)
        {
            var s = Convert.ToString(status ?? string.Empty).Trim();
            if (string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Chờ xử lý", StringComparison.OrdinalIgnoreCase))
                return "adm-badge-pending";
            if (string.Equals(s, "Đã giao / Hoàn tất", StringComparison.OrdinalIgnoreCase))
                return "adm-badge-done";
            if (string.Equals(s, "Đang vận chuyển", StringComparison.OrdinalIgnoreCase))
                return "adm-badge-shipping";
            if (string.Equals(s, "Đã hủy", StringComparison.OrdinalIgnoreCase))
                return "adm-badge-cancel";
            return "adm-badge-pending";
        }

        protected string GetStatusText(object status)
        {
            var s = Convert.ToString(status ?? string.Empty).Trim();
            if (string.IsNullOrWhiteSpace(s) || string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase))
                return "Chờ xử lý";
            return s;
        }
    }
}
