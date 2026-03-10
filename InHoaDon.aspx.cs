using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text;
using System.Web;
using System.Web.UI;

namespace WebBanLaptop
{
    public partial class InHoaDon : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            bool isAdmin    = Session["AdminUsername"] != null;
            bool isCustomer = Session["MaKH"] != null;

            if (!isAdmin && !isCustomer)
            {
                Response.Redirect("DangNhap.aspx?returnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }

            int maDH;
            if (!int.TryParse(Request.QueryString["id"], out maDH) || maDH <= 0)
            {
                litInvoice.Text = ErrorHtml("Mã đơn hàng không hợp lệ.");
                return;
            }

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs))
            {
                litInvoice.Text = ErrorHtml("Lỗi cấu hình hệ thống.");
                return;
            }

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();

                    // --- Load order header ---
                    string hoTen = "", email = "", dtKH = "", diaChiKH = "";
                    string nguoiNhan = "", dtNhan = "", diaChiGiao = "", ghiChu = "";
                    string trangThai = "", phuongThucTT = "";
                    decimal tongTien = 0;
                    DateTime ngayDat = DateTime.Now;
                    int maKHOrder = 0;

                    using (var cmd = new SqlCommand(@"
                        SELECT d.MaDH, d.MaKH, d.NgayDat, d.TongTien,
                               d.NguoiNhan, d.DienThoaiNhan, d.DiaChiGiao,
                               d.GhiChu, d.TrangThai, d.PhuongThucTT,
                               k.HoTen, k.Email, k.DienThoai, k.DiaChi
                        FROM DonHang d
                        INNER JOIN KhachHang k ON k.MaKH = d.MaKH
                        WHERE d.MaDH = @MaDH", conn))
                    {
                        cmd.Parameters.AddWithValue("@MaDH", maDH);
                        using (var rd = cmd.ExecuteReader())
                        {
                            if (!rd.Read())
                            {
                                litInvoice.Text = ErrorHtml("Không tìm thấy đơn hàng #" + maDH + ".");
                                return;
                            }

                            maKHOrder    = Convert.ToInt32(rd["MaKH"]);
                            ngayDat      = Convert.ToDateTime(rd["NgayDat"]);
                            tongTien     = Convert.ToDecimal(rd["TongTien"]);
                            nguoiNhan    = Convert.ToString(rd["NguoiNhan"]    ?? "");
                            dtNhan       = Convert.ToString(rd["DienThoaiNhan"] ?? "");
                            diaChiGiao   = Convert.ToString(rd["DiaChiGiao"]   ?? "");
                            ghiChu       = Convert.ToString(rd["GhiChu"]       ?? "");
                            trangThai    = Convert.ToString(rd["TrangThai"]    ?? "");
                            phuongThucTT = Convert.ToString(rd["PhuongThucTT"] ?? "");
                            hoTen        = Convert.ToString(rd["HoTen"]        ?? "");
                            email        = Convert.ToString(rd["Email"]        ?? "");
                            dtKH         = Convert.ToString(rd["DienThoai"]    ?? "");
                            diaChiKH     = Convert.ToString(rd["DiaChi"]       ?? "");
                        }
                    }

                    // Security: customer can only view their own order
                    if (!isAdmin && isCustomer)
                    {
                        int sessionMaKH = Convert.ToInt32(Session["MaKH"]);
                        if (maKHOrder != sessionMaKH)
                        {
                            litInvoice.Text = ErrorHtml("Bạn không có quyền xem hoá đơn này.");
                            return;
                        }
                    }

                    // Normalize status
                    var s = (trangThai ?? "").Trim();
                    if (string.IsNullOrWhiteSpace(s) ||
                        string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase) ||
                        string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase))
                        trangThai = "Chờ xử lý";

                    // --- Load order items ---
                    var sbItems = new StringBuilder();
                    int stt = 0;

                    using (var cmdItems = new SqlCommand(@"
                        SELECT ct.SoLuong, ct.DonGia, l.TenLaptop, l.Hang
                        FROM CTDonHang ct
                        INNER JOIN Laptop l ON l.MaLaptop = ct.MaLaptop
                        WHERE ct.MaDH = @MaDH
                        ORDER BY ct.MaLaptop", conn))
                    {
                        cmdItems.Parameters.AddWithValue("@MaDH", maDH);
                        using (var rd = cmdItems.ExecuteReader())
                        {
                            while (rd.Read())
                            {
                                stt++;
                                int soLuong      = Convert.ToInt32(rd["SoLuong"]);
                                decimal donGia   = Convert.ToDecimal(rd["DonGia"]);
                                string tenLaptop = Convert.ToString(rd["TenLaptop"] ?? "");
                                string hang      = Convert.ToString(rd["Hang"] ?? "");
                                decimal thanhTien = soLuong * donGia;

                                sbItems.AppendFormat(@"
                                <tr>
                                    <td class='tc'>{0}</td>
                                    <td>
                                        <div class='product-name'>{1}</div>
                                        <div class='product-brand'>{2}</div>
                                    </td>
                                    <td class='tc'>{3}</td>
                                    <td class='tr'>{4:N0}đ</td>
                                    <td class='tr'><strong>{5:N0}đ</strong></td>
                                </tr>",
                                    stt,
                                    HttpUtility.HtmlEncode(tenLaptop),
                                    HttpUtility.HtmlEncode(hang),
                                    soLuong,
                                    donGia,
                                    thanhTien);
                            }
                        }
                    }

                    // --- Build HTML ---
                    hfMaDH.Value = maDH.ToString();

                    var html = new StringBuilder();

                    // Header
                    html.Append(@"
                    <div class='inv-header'>
                        <div>
                            <div class='company-logo'>TMT</div>
                            <div class='company-name'>TMT Store</div>
                            <div class='company-details'>
                                <div>123 Nguyễn Huệ, Quận 1, TP. Hồ Chí Minh</div>
                                <div>Hotline: 1900 0000 &nbsp;|&nbsp; Email: support@asapstore.vn</div>
                            </div>
                        </div>
                        <div class='inv-title-block'>
                            <div class='inv-title'>HÓA ĐƠN</div>
                            <div class='inv-sub'>Mua hàng</div>
                        </div>
                    </div>");

                    // Meta strip
                    html.AppendFormat(@"
                    <div class='inv-meta'>
                        <div class='meta-item'>
                            <span class='meta-label'>Mã đơn hàng</span>
                            <span class='meta-value accent'>#{0}</span>
                        </div>
                        <div class='meta-item'>
                            <span class='meta-label'>Ngày đặt hàng</span>
                            <span class='meta-value'>{1}</span>
                        </div>
                        <div class='meta-item'>
                            <span class='meta-label'>Phương thức TT</span>
                            <span class='meta-value'>{2}</span>
                        </div>
                        <div class='meta-item'>
                            <span class='meta-label'>Trạng thái</span>
                            <span class='status-chip'>{3}</span>
                        </div>
                    </div>",
                        maDH,
                        ngayDat.ToString("dd/MM/yyyy HH:mm"),
                        HttpUtility.HtmlEncode(phuongThucTT),
                        HttpUtility.HtmlEncode(trangThai));

                    // Info grid
                    html.AppendFormat(@"
                    <div class='info-grid'>
                        <div class='info-block'>
                            <div class='info-block-title'>Thông tin khách hàng</div>
                            <div class='info-row'><span class='info-label'>Họ tên:</span><span>{0}</span></div>
                            <div class='info-row'><span class='info-label'>Email:</span><span>{1}</span></div>
                            <div class='info-row'><span class='info-label'>Điện thoại:</span><span>{2}</span></div>
                            <div class='info-row'><span class='info-label'>Địa chỉ:</span><span>{3}</span></div>
                        </div>
                        <div class='info-block'>
                            <div class='info-block-title'>Thông tin giao hàng</div>
                            <div class='info-row'><span class='info-label'>Người nhận:</span><span>{4}</span></div>
                            <div class='info-row'><span class='info-label'>Điện thoại:</span><span>{5}</span></div>
                            <div class='info-row'><span class='info-label'>Địa chỉ giao:</span><span>{6}</span></div>
                            {7}
                        </div>
                    </div>",
                        HttpUtility.HtmlEncode(hoTen),
                        HttpUtility.HtmlEncode(email),
                        HttpUtility.HtmlEncode(dtKH),
                        HttpUtility.HtmlEncode(diaChiKH),
                        HttpUtility.HtmlEncode(nguoiNhan),
                        HttpUtility.HtmlEncode(dtNhan),
                        HttpUtility.HtmlEncode(diaChiGiao),
                        string.IsNullOrWhiteSpace(ghiChu) ? "" :
                            "<div class='info-row'><span class='info-label'>Ghi chú:</span><span>" +
                            HttpUtility.HtmlEncode(ghiChu) + "</span></div>");

                    // Items table
                    html.AppendFormat(@"
                    <table class='items-table'>
                        <thead>
                            <tr>
                                <th class='tc' style='width:46px;'>STT</th>
                                <th>Sản phẩm</th>
                                <th class='tc' style='width:56px;'>SL</th>
                                <th class='tr' style='width:140px;'>Đơn giá</th>
                                <th class='tr' style='width:150px;'>Thành tiền</th>
                            </tr>
                        </thead>
                        <tbody>{0}</tbody>
                        <tfoot>
                            <tr>
                                <td colspan='4' class='tr total-label'>TỔNG CỘNG:</td>
                                <td class='tr total-amount'>{1:N0}đ</td>
                            </tr>
                        </tfoot>
                    </table>",
                        sbItems.ToString(),
                        tongTien);

                    // Footer
                    html.Append(@"
                    <div class='inv-footer'>
                        <div class='thank-you'>Cảm ơn bạn đã tin tưởng mua hàng tại TMT Store!</div>
                        <div class='footer-note'>Đây là hoá đơn điện tử, có giá trị tương đương hoá đơn giấy.</div>
                        <div class='footer-note'>Mọi thắc mắc xin liên hệ: <strong>1900 0000</strong> hoặc <strong>support@asapstore.vn</strong></div>
                    </div>");

                    litInvoice.Text = html.ToString();
                }
            }
            catch (Exception ex)
            {
                litInvoice.Text = ErrorHtml("Lỗi tải hoá đơn: " + HttpUtility.HtmlEncode(ex.Message));
            }
        }

        private static string ErrorHtml(string msg)
        {
            return "<div style='padding:60px;text-align:center;color:#ef4444;font-size:1rem;'>" +
                   "⚠️ " + msg + "</div>";
        }
    }
}
