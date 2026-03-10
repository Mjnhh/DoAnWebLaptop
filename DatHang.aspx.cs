using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace WebBanLaptop
{
    public partial class DatHang : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["MaKH"] == null)
            {
                Response.Redirect("DangNhap.aspx?returnUrl=" + Server.UrlEncode("DatHang.aspx"));
                return;
            }

            if (!IsPostBack)
            {
                BindCheckout();
            }
        }

        private void BindCheckout()
        {
            var cart = CartUtils.GetCart(Session);
            var isEmpty = cart == null || cart.Count == 0;

            if (phEmptyCart != null) phEmptyCart.Visible = isEmpty;
            if (phCheckout != null) phCheckout.Visible = !isEmpty;

            if (isEmpty) return;

            if (rptSummary != null)
            {
                rptSummary.DataSource = cart;
                rptSummary.DataBind();
            }

            if (lblTotalQty != null) lblTotalQty.Text = CartUtils.GetTotalQuantity(Session).ToString();
            if (lblTotalAmount != null) lblTotalAmount.Text = string.Format("{0:N0}đ", CartUtils.GetTotalAmount(Session));

            if (txtNguoiNhan != null && string.IsNullOrWhiteSpace(txtNguoiNhan.Text))
            {
                txtNguoiNhan.Text = Convert.ToString(Session["HoTenKH"] ?? string.Empty);
            }
        }

        protected void btnPlaceOrder_Click(object sender, EventArgs e)
        {
            if (Session["MaKH"] == null)
            {
                Response.Redirect("DangNhap.aspx?returnUrl=" + Server.UrlEncode("DatHang.aspx"));
                return;
            }

            if (!Page.IsValid) return;

            var cart = CartUtils.GetCart(Session);
            if (cart == null || cart.Count == 0)
            {
                BindCheckout();
                return;
            }

            int maKH = Convert.ToInt32(Session["MaKH"]);
            var nguoiNhan = (txtNguoiNhan.Text ?? string.Empty).Trim();
            var dienThoai = (txtDienThoai.Text ?? string.Empty).Trim();
            var diaChi = (txtDiaChi.Text ?? string.Empty).Trim();
            var ghiChu = txtGhiChu != null ? (txtGhiChu.Text ?? string.Empty).Trim() : string.Empty;

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs))
            {
                ShowError("Thiếu cấu hình kết nối database.");
                return;
            }

            try
            {
                int maDH;
                var priceMap = new Dictionary<int, decimal>();
                decimal tongTien = 0;
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();
                    using (var tran = conn.BeginTransaction())
                    {

                        using (var cmdCheck = new SqlCommand(@"SELECT Gia, SoLuongTon
FROM Laptop WITH (UPDLOCK, ROWLOCK)
WHERE MaLaptop=@MaLaptop", conn, tran))
                        using (var cmdUpdateStock = new SqlCommand(@"UPDATE Laptop
SET SoLuongTon = SoLuongTon - @SoLuong
WHERE MaLaptop=@MaLaptop", conn, tran))
                        {
                            cmdCheck.Parameters.Add("@MaLaptop", SqlDbType.Int);

                            cmdUpdateStock.Parameters.Add("@MaLaptop", SqlDbType.Int);
                            cmdUpdateStock.Parameters.Add("@SoLuong", SqlDbType.Int);

                            foreach (var item in cart)
                            {
                                cmdCheck.Parameters["@MaLaptop"].Value = item.ProductId;

                                decimal gia;
                                int ton;
                                using (var rd = cmdCheck.ExecuteReader())
                                {
                                    if (!rd.Read()) throw new InvalidOperationException("NOT_FOUND:" + item.ProductId);
                                    gia = Convert.ToDecimal(rd["Gia"]);
                                    ton = Convert.ToInt32(rd["SoLuongTon"]);
                                }

                                if (ton < item.Quantity)
                                {
                                    throw new InvalidOperationException("OUT_OF_STOCK:" + item.ProductId);
                                }

                                cmdUpdateStock.Parameters["@MaLaptop"].Value = item.ProductId;
                                cmdUpdateStock.Parameters["@SoLuong"].Value = item.Quantity;
                                cmdUpdateStock.ExecuteNonQuery();

                                priceMap[item.ProductId] = gia;
                                tongTien += gia * item.Quantity;
                            }
                        }

                        bool isVNPay = rbVNPay != null && rbVNPay.Checked;
                        var trangThaiDon = isVNPay ? "Chờ thanh toán" : "Chờ xử lý";
                        var phuongThuc = isVNPay ? "PayOS" : "COD";

                        using (var cmdOrder = new SqlCommand(@"INSERT INTO DonHang (MaKH, NguoiNhan, DienThoaiNhan, DiaChiGiao, GhiChu, TongTien, TrangThai, PhuongThucTT)
VALUES (@MaKH, @NguoiNhan, @DienThoaiNhan, @DiaChiGiao, NULLIF(@GhiChu,''), @TongTien, @TrangThai, @PhuongThucTT);
SELECT CAST(SCOPE_IDENTITY() AS INT);", conn, tran))
                        {
                            cmdOrder.Parameters.AddWithValue("@MaKH", maKH);
                            cmdOrder.Parameters.AddWithValue("@NguoiNhan", nguoiNhan);
                            cmdOrder.Parameters.AddWithValue("@DienThoaiNhan", dienThoai);
                            cmdOrder.Parameters.AddWithValue("@DiaChiGiao", diaChi);
                            cmdOrder.Parameters.AddWithValue("@GhiChu", ghiChu);
                            cmdOrder.Parameters.AddWithValue("@TongTien", tongTien);
                            cmdOrder.Parameters.AddWithValue("@TrangThai", trangThaiDon);
                            cmdOrder.Parameters.AddWithValue("@PhuongThucTT", phuongThuc);

                            maDH = Convert.ToInt32(cmdOrder.ExecuteScalar());
                        }

                        using (var cmdDetail = new SqlCommand(@"INSERT INTO CTDonHang (MaDH, MaLaptop, SoLuong, DonGia)
VALUES (@MaDH, @MaLaptop, @SoLuong, @DonGia);", conn, tran))
                        {
                            cmdDetail.Parameters.Add("@MaDH", SqlDbType.Int);
                            cmdDetail.Parameters.Add("@MaLaptop", SqlDbType.Int);
                            cmdDetail.Parameters.Add("@SoLuong", SqlDbType.Int);
                            var pDonGia = cmdDetail.Parameters.Add("@DonGia", SqlDbType.Decimal);
                            pDonGia.Precision = 18;
                            pDonGia.Scale = 0;

                            foreach (var item in cart)
                            {
                                cmdDetail.Parameters["@MaDH"].Value = maDH;
                                cmdDetail.Parameters["@MaLaptop"].Value = item.ProductId;
                                cmdDetail.Parameters["@SoLuong"].Value = item.Quantity;
                                cmdDetail.Parameters["@DonGia"].Value = priceMap[item.ProductId];
                                cmdDetail.ExecuteNonQuery();
                            }
                        }

                        tran.Commit();
                    }

                    // Send order confirmation email
                    try
                    {
                        string email = null;
                        using (var cmdEmail = new SqlCommand("SELECT Email FROM KhachHang WHERE MaKH=@MaKH", conn))
                        {
                            cmdEmail.Parameters.AddWithValue("@MaKH", maKH);
                            var emailObj = cmdEmail.ExecuteScalar();
                            email = emailObj != null ? Convert.ToString(emailObj) : null;
                        }

                        if (!string.IsNullOrWhiteSpace(email))
                        {
                            var emailItems = new System.Collections.Generic.List<OrderItemInfo>();
                            foreach (var item in cart)
                            {
                                emailItems.Add(new OrderItemInfo
                                {
                                    ProductName = item.ProductName,
                                    Quantity = item.Quantity,
                                    UnitPrice = priceMap.ContainsKey(item.ProductId) ? priceMap[item.ProductId] : item.UnitPrice
                                });
                            }
                            EmailService.SendOrderConfirmation(email, maDH, tongTien, nguoiNhan, emailItems);
                        }
                    }
                    catch { }
                }

                // If PayOS, redirect to payment gateway instead of clearing cart
                if (rbVNPay != null && rbVNPay.Checked)
                {
                    try
                    {
                        var returnUrl = ConfigurationManager.AppSettings["PayOSReturnUrl"];
                        var cancelUrl = ConfigurationManager.AppSettings["PayOSCancelUrl"];

                        var checkoutUrl = PayOSService.CreatePaymentLink(
                            maDH,
                            (long)tongTien,
                            "DH" + maDH,
                            returnUrl,
                            cancelUrl);

                        Response.Redirect(checkoutUrl);
                        return;
                    }
                    catch
                    {
                        // If PayOS fails, fall back to COD
                        ShowError("Không thể kết nối PayOS. Đơn hàng đã được tạo với hình thức COD.");
                    }
                }

                CartUtils.ClearCart(Session);
                Response.Redirect("DonHangCuaToi.aspx?success=1&maDH=" + maDH);
            }
            catch (InvalidOperationException ex)
            {
                if (ex.Message != null && ex.Message.StartsWith("OUT_OF_STOCK:", StringComparison.OrdinalIgnoreCase))
                {
                    ShowError("Số lượng tồn kho không đủ cho một số sản phẩm. Vui lòng giảm số lượng và thử lại.");
                    return;
                }

                if (ex.Message != null && ex.Message.StartsWith("NOT_FOUND:", StringComparison.OrdinalIgnoreCase))
                {
                    ShowError("Một số sản phẩm không còn tồn tại. Vui lòng quay lại giỏ hàng và thử lại.");
                    return;
                }

                ShowError("Đặt hàng không thành công. Vui lòng thử lại.");
            }
            catch
            {
                ShowError("Đặt hàng không thành công. Vui lòng thử lại.");
            }
        }

        private void ShowError(string message)
        {
            var safeMsg = (message ?? string.Empty).Replace("'", "\\'");
            ScriptManager.RegisterStartupScript(this, GetType(), "notif",
                string.Format("document.addEventListener('DOMContentLoaded',function(){{showNotif('\\u26a0\\ufe0f','\\u0110\\u1eb7t h\\u00e0ng th\\u1ea5t b\\u1ea1i','{0}');}});", safeMsg),
                true);
        }
    }
}