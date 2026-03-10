using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace WebBanLaptop
{
    public partial class VNPayReturn : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int orderId;
            string responseCode;

            var isValid = VNPayService.ValidateCallback(Request.QueryString, out orderId, out responseCode);

            if (!isValid)
            {
                ShowFail("Chữ ký không hợp lệ. Giao dịch có thể bị giả mạo.");
                return;
            }

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs))
            {
                ShowFail("Lỗi cấu hình hệ thống.");
                return;
            }

            if (responseCode == "00")
            {
                // Payment successful
                try
                {
                    var vnpTxnNo = Request.QueryString["vnp_TransactionNo"] ?? "";

                    using (var conn = new SqlConnection(cs))
                    {
                        conn.Open();

                        // Update order status and save VNPay transaction ID
                        using (var cmd = new SqlCommand(
                            "UPDATE DonHang SET TrangThai=N'Chờ xử lý', MaGiaoDichVNPay=@TxnNo WHERE MaDH=@MaDH AND TrangThai=N'Chờ thanh toán'", conn))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", orderId);
                            cmd.Parameters.AddWithValue("@TxnNo", vnpTxnNo);
                            cmd.ExecuteNonQuery();
                        }

                        // Get order info for display
                        decimal tongTien = 0;
                        using (var cmd = new SqlCommand("SELECT TongTien FROM DonHang WHERE MaDH=@MaDH", conn))
                        {
                            cmd.Parameters.AddWithValue("@MaDH", orderId);
                            var obj = cmd.ExecuteScalar();
                            if (obj != null) tongTien = Convert.ToDecimal(obj);
                        }

                        // Send confirmation email
                        try
                        {
                            int maKH = 0;
                            string email = null, hoTen = null;
                            using (var cmd = new SqlCommand(
                                "SELECT d.MaKH, k.Email, k.HoTen FROM DonHang d INNER JOIN KhachHang k ON k.MaKH=d.MaKH WHERE d.MaDH=@MaDH", conn))
                            {
                                cmd.Parameters.AddWithValue("@MaDH", orderId);
                                using (var rd = cmd.ExecuteReader())
                                {
                                    if (rd.Read())
                                    {
                                        maKH = Convert.ToInt32(rd["MaKH"]);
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
                                    cmd.Parameters.AddWithValue("@MaDH", orderId);
                                    using (var rd = cmd.ExecuteReader())
                                    {
                                        while (rd.Read())
                                        {
                                            items.Add(new OrderItemInfo
                                            {
                                                ProductName = Convert.ToString(rd["TenLaptop"]),
                                                Quantity = Convert.ToInt32(rd["SoLuong"]),
                                                UnitPrice = Convert.ToDecimal(rd["DonGia"])
                                            });
                                        }
                                    }
                                }
                                EmailService.SendOrderConfirmation(email, orderId, tongTien, hoTen, items);
                            }
                        }
                        catch { }

                        lblMaDH.Text = orderId.ToString();
                        lblAmount.Text = string.Format("{0:N0}đ", tongTien);
                        lblTxn.Text = vnpTxnNo;
                    }

                    // Clear cart
                    CartUtils.ClearCart(Session);

                    phSuccess.Visible = true;
                    phFail.Visible = false;
                }
                catch
                {
                    ShowFail("Đã xảy ra lỗi khi xử lý thanh toán.");
                }
            }
            else
            {
                // Payment failed - restore stock
                try
                {
                    using (var conn = new SqlConnection(cs))
                    {
                        conn.Open();
                        using (var tran = conn.BeginTransaction())
                        {
                            // Restore stock from order items
                            using (var cmdItems = new SqlCommand("SELECT MaLaptop, SoLuong FROM CTDonHang WHERE MaDH=@MaDH", conn, tran))
                            {
                                cmdItems.Parameters.AddWithValue("@MaDH", orderId);
                                using (var rd = cmdItems.ExecuteReader())
                                {
                                    var items = new System.Collections.Generic.List<Tuple<int, int>>();
                                    while (rd.Read())
                                    {
                                        items.Add(new Tuple<int, int>(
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

                            // Mark order as failed
                            using (var cmd = new SqlCommand(
                                "UPDATE DonHang SET TrangThai=N'Đã hủy' WHERE MaDH=@MaDH AND TrangThai=N'Chờ thanh toán'", conn, tran))
                            {
                                cmd.Parameters.AddWithValue("@MaDH", orderId);
                                cmd.ExecuteNonQuery();
                            }

                            tran.Commit();
                        }
                    }
                }
                catch { }

                ShowFail("Giao dịch không thành công hoặc đã bị hủy. Mã lỗi: " + responseCode);
            }
        }

        private void ShowFail(string message)
        {
            phSuccess.Visible = false;
            phFail.Visible = true;
            lblError.Text = message;
        }
    }
}
