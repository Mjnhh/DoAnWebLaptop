using System;
using System.Configuration;
using System.Data.SqlClient;

namespace WebBanLaptop
{
    public partial class PayOSReturn : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            // PayOS trả về: ?code=00&id=...&cancel=false&status=PAID&orderCode=123&signature=...
            var code           = Request.QueryString["code"]      ?? "";
            var id             = Request.QueryString["id"]        ?? "";
            var cancel         = Request.QueryString["cancel"]    ?? "false";
            var status         = Request.QueryString["status"]    ?? "";
            var orderCodeStr   = Request.QueryString["orderCode"] ?? "";
            var signature      = Request.QueryString["signature"] ?? "";

            int orderCode;
            if (!int.TryParse(orderCodeStr, out orderCode))
            {
                ShowFail("Thông tin đơn hàng không hợp lệ.");
                return;
            }

            // Verify checksum
            if (!string.IsNullOrEmpty(signature))
            {
                if (!PayOSService.VerifyReturnUrl(code, id, cancel, status, orderCodeStr, signature))
                {
                    ShowFail("Chữ ký không hợp lệ.");
                    return;
                }
            }

            // Huỷ hoặc thất bại
            if (cancel == "true" || status == "CANCELLED" || code != "00")
            {
                RestoreAndCancel(orderCode);
                ShowFail("Giao dịch đã bị huỷ hoặc không thành công.");
                return;
            }

            // Thanh toán thành công
            if (status == "PAID")
            {
                var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
                if (string.IsNullOrWhiteSpace(cs)) { ShowFail("Lỗi cấu hình hệ thống."); return; }

                try
                {
                    using (var conn = new SqlConnection(cs))
                    {
                        conn.Open();

                        using (var cmd = new SqlCommand(
                            "UPDATE DonHang SET TrangThai=N'Chờ xử lý' WHERE MaDH=@MaDH AND TrangThai=N'Chờ thanh toán'", conn))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", orderCode);
                            cmd.ExecuteNonQuery();
                        }

                        decimal tongTien = 0;
                        using (var cmd = new SqlCommand("SELECT TongTien FROM DonHang WHERE MaDH=@MaDH", conn))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", orderCode);
                            var obj = cmd.ExecuteScalar();
                            if (obj != null) tongTien = Convert.ToDecimal(obj);
                        }

                        // Gửi email xác nhận
                        try
                        {
                            string email = null, hoTen = null;
                            using (var cmd = new SqlCommand(
                                "SELECT d.MaKH, k.Email, k.HoTen FROM DonHang d INNER JOIN KhachHang k ON k.MaKH=d.MaKH WHERE d.MaDH=@MaDH", conn))
                            {
                                cmd.Parameters.AddWithValue("@MaDH", orderCode);
                                using (var rd = cmd.ExecuteReader())
                                {
                                    if (rd.Read())
                                    {
                                        email = Convert.ToString(rd["Email"]);
                                        hoTen = Convert.ToString(rd["HoTen"]);
                                    }
                                }
                            }

                            if (!string.IsNullOrWhiteSpace(email))
                            {
                                var items = new System.Collections.Generic.List<OrderItemInfo>();
                                using (var cmd = new SqlCommand(
                                    "SELECT l.TenLaptop, ct.SoLuong, ct.DonGia FROM CTDonHang ct INNER JOIN Laptop l ON l.MaLaptop=ct.MaLaptop WHERE ct.MaDH=@MaDH", conn))
                                {
                                    cmd.Parameters.AddWithValue("@MaDH", orderCode);
                                    using (var rd = cmd.ExecuteReader())
                                        while (rd.Read())
                                            items.Add(new OrderItemInfo
                                            {
                                                ProductName = Convert.ToString(rd["TenLaptop"]),
                                                Quantity    = Convert.ToInt32(rd["SoLuong"]),
                                                UnitPrice   = Convert.ToDecimal(rd["DonGia"])
                                            });
                                }
                                EmailService.SendOrderConfirmation(email, orderCode, tongTien, hoTen, items);
                            }
                        }
                        catch { }

                        lblMaDH.Text   = orderCode.ToString();
                        lblAmount.Text = string.Format("{0:N0}đ", tongTien);
                    }

                    CartUtils.ClearCart(Session);
                    phSuccess.Visible = true;
                    phFail.Visible    = false;
                }
                catch
                {
                    ShowFail("Đã xảy ra lỗi khi xử lý thanh toán.");
                }
                return;
            }

            // Status khác (PENDING...)
            ShowFail("Giao dịch chưa hoàn tất. Mã trạng thái: " + status);
        }

        private void RestoreAndCancel(int orderCode)
        {
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();
                    using (var tran = conn.BeginTransaction())
                    {
                        using (var cmdItems = new SqlCommand("SELECT MaLaptop, SoLuong FROM CTDonHang WHERE MaDH=@MaDH", conn, tran))
                        {
                            cmdItems.Parameters.AddWithValue("@MaDH", orderCode);
                            using (var rd = cmdItems.ExecuteReader())
                            {
                                var items = new System.Collections.Generic.List<System.Tuple<int, int>>();
                                while (rd.Read())
                                    items.Add(System.Tuple.Create(Convert.ToInt32(rd["MaLaptop"]), Convert.ToInt32(rd["SoLuong"])));
                                rd.Close();

                                foreach (var item in items)
                                    using (var cmd = new SqlCommand("UPDATE Laptop SET SoLuongTon = SoLuongTon + @SoLuong WHERE MaLaptop=@MaLaptop", conn, tran))
                                    {
                                        cmd.Parameters.AddWithValue("@MaLaptop", item.Item1);
                                        cmd.Parameters.AddWithValue("@SoLuong", item.Item2);
                                        cmd.ExecuteNonQuery();
                                    }
                            }
                        }

                        using (var cmd = new SqlCommand(
                            "UPDATE DonHang SET TrangThai=N'Đã hủy' WHERE MaDH=@MaDH AND TrangThai=N'Chờ thanh toán'", conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", orderCode);
                            cmd.ExecuteNonQuery();
                        }

                        tran.Commit();
                    }
                }
            }
            catch { }
        }

        private void ShowFail(string message)
        {
            phSuccess.Visible = false;
            phFail.Visible    = true;
            lblError.Text     = message;
        }
    }
}
