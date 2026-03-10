using System;
using System.Configuration;
using System.Data.SqlClient;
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
        }

        protected bool IsWaitingPayment(object status)
        {
            return string.Equals(Convert.ToString(status ?? string.Empty).Trim(), "Chờ thanh toán", StringComparison.OrdinalIgnoreCase);
        }

        protected void rptOrders_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "RetryPayment")
            {
                HandleRetryPayment(Convert.ToString(e.CommandArgument));
                return;
            }

            if (e.CommandName != "CancelOrder") return;

            int maDH;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maDH)) return;

            int maKH = Convert.ToInt32(Session["MaKH"]);
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();
                    using (var tran = conn.BeginTransaction())
                    {
                        // Verify ownership and cancellable status
                        string currentStatus;
                        using (var cmd = new SqlCommand(
                            "SELECT TrangThai FROM DonHang WHERE MaDH=@MaDH AND MaKH=@MaKH", conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", maDH);
                            cmd.Parameters.AddWithValue("@MaKH", maKH);
                            var obj = cmd.ExecuteScalar();
                            if (obj == null) return; // Not found or not owned
                            currentStatus = Convert.ToString(obj);
                        }

                        if (!IsCancellableStatus(currentStatus)) return;

                        // Restore stock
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

                        // Update order status
                        using (var cmd = new SqlCommand(
                            "UPDATE DonHang SET TrangThai=N'Đã hủy' WHERE MaDH=@MaDH", conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", maDH);
                            cmd.ExecuteNonQuery();
                        }

                        tran.Commit();
                    }
                }

                // Rebind
                rptOrders.DataBind();

                ScriptManager.RegisterStartupScript(this, GetType(), "cancelOk",
                    "alert('Đơn hàng #" + maDH + " đã được hủy thành công.');", true);
            }
            catch
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "cancelErr",
                    "alert('Không thể hủy đơn hàng. Vui lòng thử lại.');", true);
            }
        }

        protected bool CanCancel(object status)
        {
            return IsCancellableStatus(Convert.ToString(status ?? string.Empty));
        }

        private static bool IsCancellableStatus(string status)
        {
            var s = (status ?? string.Empty).Trim();
            return string.Equals(s, "Chờ xử lý", StringComparison.OrdinalIgnoreCase)
                || string.Equals(s, "Chờ thanh toán", StringComparison.OrdinalIgnoreCase)
                || string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase)
                || string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase);
        }

        protected string GetStatusClass(object status)
        {
            var s = Convert.ToString(status ?? string.Empty).Trim();
            if (string.Equals(s, "Chờ xử lý", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Chờ thanh toán", StringComparison.OrdinalIgnoreCase))
                return "status-pending";
            if (string.Equals(s, "Đã giao / Hoàn tất", StringComparison.OrdinalIgnoreCase))
                return "status-completed";
            if (string.Equals(s, "Đang vận chuyển", StringComparison.OrdinalIgnoreCase))
                return "status-shipping";
            if (string.Equals(s, "Đang chuẩn bị hàng", StringComparison.OrdinalIgnoreCase))
                return "status-processing";
            if (string.Equals(s, "Đã hủy", StringComparison.OrdinalIgnoreCase))
                return "status-cancelled";
            return "status-pending";
        }

        protected string GetStatusText(object status)
        {
            var s = Convert.ToString(status ?? string.Empty).Trim();
            if (string.IsNullOrWhiteSpace(s) || string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase))
                return "Chờ xử lý";
            return s;
        }

        private void HandleRetryPayment(string arg)
        {
            int retryMaDH;
            if (!int.TryParse(arg, out retryMaDH)) return;

            int retryMaKH = Convert.ToInt32(Session["MaKH"]);
            var retryCs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(retryCs)) return;

            try
            {
                decimal tongTien = 0;
                using (var conn = new SqlConnection(retryCs))
                {
                    conn.Open();
                    using (var cmd = new SqlCommand(
                        "SELECT TongTien FROM DonHang WHERE MaDH=@MaDH AND MaKH=@MaKH AND TrangThai=N'Chờ thanh toán'", conn))
                    {
                        cmd.Parameters.AddWithValue("@MaDH", retryMaDH);
                        cmd.Parameters.AddWithValue("@MaKH", retryMaKH);
                        var obj = cmd.ExecuteScalar();
                        if (obj == null)
                        {
                            ScriptManager.RegisterStartupScript(this, GetType(), "retryErr",
                                "alert('Không tìm thấy đơn hàng hoặc đơn không ở trạng thái chờ thanh toán.');", true);
                            return;
                        }
                        tongTien = Convert.ToDecimal(obj);
                    }
                }

                var ipAddr = Request.ServerVariables["HTTP_X_FORWARDED_FOR"];
                if (!string.IsNullOrWhiteSpace(ipAddr))
                    ipAddr = ipAddr.Split(',')[0].Trim();
                if (string.IsNullOrWhiteSpace(ipAddr)) ipAddr = Request.ServerVariables["REMOTE_ADDR"];
                if (string.IsNullOrWhiteSpace(ipAddr)) ipAddr = Request.UserHostAddress;
                if (string.IsNullOrWhiteSpace(ipAddr)) ipAddr = "127.0.0.1";

                var paymentUrl = VNPayService.CreatePaymentUrl(
                    retryMaDH, tongTien, "Thanh toan don hang " + retryMaDH, ipAddr);

                Response.Redirect(paymentUrl);
            }
            catch
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "retryErr",
                    "alert('Không thể kết nối VNPay. Vui lòng thử lại sau.');", true);
            }
        }
    }
}
