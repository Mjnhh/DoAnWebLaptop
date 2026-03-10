using System;
using System.Collections.Generic;
using System.Configuration;
using System.Net;
using System.Net.Mail;

namespace WebBanLaptop
{
    public static class EmailService
    {
        public static void SendOrderConfirmation(string toEmail, int maDH, decimal tongTien, string nguoiNhan, List<OrderItemInfo> items)
        {
            if (string.IsNullOrWhiteSpace(toEmail)) return;

            var subject = "Xác nhận đơn hàng #" + maDH + " - TMT Store";

            var rows = "";
            int stt = 1;
            foreach (var item in items)
            {
                rows += string.Format(
                    "<tr><td style='padding:8px;border-bottom:1px solid #333;'>{0}</td>" +
                    "<td style='padding:8px;border-bottom:1px solid #333;'>{1}</td>" +
                    "<td style='padding:8px;border-bottom:1px solid #333;text-align:center;'>{2}</td>" +
                    "<td style='padding:8px;border-bottom:1px solid #333;text-align:right;'>{3:N0}đ</td></tr>",
                    stt++, item.ProductName, item.Quantity, item.UnitPrice * item.Quantity);
            }

            var body = string.Format(@"
<div style='font-family:""Segoe UI"",Arial,sans-serif;max-width:600px;margin:0 auto;background:#1a1a2e;color:#e0e0e0;border-radius:12px;overflow:hidden;'>
    <div style='background:linear-gradient(135deg,#3B82F6,#8B5CF6);padding:24px;text-align:center;'>
        <h1 style='color:#fff;margin:0;font-size:22px;'>TMT Store</h1>
        <p style='color:rgba(255,255,255,0.85);margin:8px 0 0;'>Xác nhận đơn hàng</p>
    </div>
    <div style='padding:24px;'>
        <p>Xin chào <strong>{0}</strong>,</p>
        <p>Cảm ơn bạn đã đặt hàng tại TMT Store! Đơn hàng <strong>#{1}</strong> của bạn đã được tiếp nhận.</p>

        <table style='width:100%;border-collapse:collapse;margin:16px 0;'>
            <tr style='background:#2a2a3e;'>
                <th style='padding:10px 8px;text-align:left;color:#22d3ee;'>STT</th>
                <th style='padding:10px 8px;text-align:left;color:#22d3ee;'>Sản phẩm</th>
                <th style='padding:10px 8px;text-align:center;color:#22d3ee;'>SL</th>
                <th style='padding:10px 8px;text-align:right;color:#22d3ee;'>Thành tiền</th>
            </tr>
            {2}
        </table>

        <div style='text-align:right;padding:12px;background:#2a2a3e;border-radius:8px;margin-top:8px;'>
            <span style='font-size:18px;font-weight:700;color:#22d3ee;'>Tổng cộng: {3:N0}đ</span>
        </div>

        <p style='margin-top:20px;color:#aaa;font-size:13px;'>Chúng tôi sẽ thông báo khi đơn hàng được xử lý. Nếu có thắc mắc, vui lòng liên hệ hotline: <strong>1900 0000</strong>.</p>
    </div>
    <div style='background:#12121f;padding:16px;text-align:center;font-size:12px;color:#666;'>
        &copy; 2025 TMT Store. All rights reserved.
    </div>
</div>", nguoiNhan, maDH, rows, tongTien);

            Send(toEmail, subject, body);
        }

        public static void SendStatusUpdate(string toEmail, int maDH, string trangThai, string nguoiNhan)
        {
            if (string.IsNullOrWhiteSpace(toEmail)) return;

            var subject = "Cập nhật đơn hàng #" + maDH + " - TMT Store";

            var statusColor = "#22d3ee";
            if (trangThai.Contains("hủy")) statusColor = "#ef4444";
            else if (trangThai.Contains("giao") || trangThai.Contains("Hoàn tất")) statusColor = "#22c55e";
            else if (trangThai.Contains("vận chuyển")) statusColor = "#f59e0b";

            var body = string.Format(@"
<div style='font-family:""Segoe UI"",Arial,sans-serif;max-width:600px;margin:0 auto;background:#1a1a2e;color:#e0e0e0;border-radius:12px;overflow:hidden;'>
    <div style='background:linear-gradient(135deg,#3B82F6,#8B5CF6);padding:24px;text-align:center;'>
        <h1 style='color:#fff;margin:0;font-size:22px;'>TMT Store</h1>
        <p style='color:rgba(255,255,255,0.85);margin:8px 0 0;'>Cập nhật đơn hàng</p>
    </div>
    <div style='padding:24px;'>
        <p>Xin chào <strong>{0}</strong>,</p>
        <p>Đơn hàng <strong>#{1}</strong> của bạn đã được cập nhật trạng thái:</p>
        <div style='text-align:center;padding:16px;background:#2a2a3e;border-radius:8px;margin:16px 0;'>
            <span style='font-size:20px;font-weight:700;color:{2};'>{3}</span>
        </div>
        <p style='color:#aaa;font-size:13px;'>Nếu có thắc mắc, vui lòng liên hệ hotline: <strong>1900 0000</strong>.</p>
    </div>
    <div style='background:#12121f;padding:16px;text-align:center;font-size:12px;color:#666;'>
        &copy; 2025 TMT Store. All rights reserved.
    </div>
</div>", nguoiNhan, maDH, statusColor, trangThai);

            Send(toEmail, subject, body);
        }

        public static void SendOTP(string toEmail, string hoTen, string otp)
        {
            if (string.IsNullOrWhiteSpace(toEmail)) return;

            var subject = "Ma xac nhan dat lai mat khau - TMT Store";

            var body = string.Format(@"
<div style='font-family:""Segoe UI"",Arial,sans-serif;max-width:600px;margin:0 auto;background:#1a1a2e;color:#e0e0e0;border-radius:12px;overflow:hidden;'>
    <div style='background:linear-gradient(135deg,#3B82F6,#8B5CF6);padding:24px;text-align:center;'>
        <h1 style='color:#fff;margin:0;font-size:22px;'>TMT Store</h1>
        <p style='color:rgba(255,255,255,0.85);margin:8px 0 0;'>Xac nhan dat lai mat khau</p>
    </div>
    <div style='padding:24px;'>
        <p>Xin chao <strong>{0}</strong>,</p>
        <p>Ban da yeu cau dat lai mat khau. Su dung ma OTP duoi day:</p>
        <div style='text-align:center;padding:20px;background:#2a2a3e;border-radius:8px;margin:16px 0;border:2px dashed rgba(34,211,238,.4);'>
            <span style='font-size:2.5rem;font-weight:900;color:#22d3ee;letter-spacing:12px;'>{1}</span>
        </div>
        <p style='color:#f59e0b;font-size:14px;'>Ma co hieu luc trong 10 phut. Khong chia se ma nay cho bat ky ai.</p>
        <p style='color:#aaa;font-size:13px;'>Neu ban khong yeu cau dat lai mat khau, vui long bo qua email nay.</p>
    </div>
    <div style='background:#12121f;padding:16px;text-align:center;font-size:12px;color:#666;'>
        &copy; 2025 TMT Store. All rights reserved.
    </div>
</div>", hoTen, otp);

            Send(toEmail, subject, body);
        }

        public static void SendPasswordReset(string toEmail, string hoTen, string newPassword)
        {
            if (string.IsNullOrWhiteSpace(toEmail)) return;

            var subject = "Cấp lại mật khẩu - TMT Store";

            var body = string.Format(@"
<div style='font-family:""Segoe UI"",Arial,sans-serif;max-width:600px;margin:0 auto;background:#1a1a2e;color:#e0e0e0;border-radius:12px;overflow:hidden;'>
    <div style='background:linear-gradient(135deg,#3B82F6,#8B5CF6);padding:24px;text-align:center;'>
        <h1 style='color:#fff;margin:0;font-size:22px;'>TMT Store</h1>
        <p style='color:rgba(255,255,255,0.85);margin:8px 0 0;'>Cấp lại mật khẩu</p>
    </div>
    <div style='padding:24px;'>
        <p>Xin chào <strong>{0}</strong>,</p>
        <p>Yêu cầu đặt lại mật khẩu của bạn đã được xử lý. Mật khẩu mới của bạn là:</p>
        <div style='text-align:center;padding:16px;background:#2a2a3e;border-radius:8px;margin:16px 0;'>
            <span style='font-size:22px;font-weight:700;color:#22d3ee;letter-spacing:4px;'>{1}</span>
        </div>
        <p style='color:#f59e0b;'>Vui lòng đăng nhập và đổi mật khẩu ngay sau khi nhận được email này.</p>
        <p style='color:#aaa;font-size:13px;'>Nếu bạn không yêu cầu đặt lại mật khẩu, vui lòng liên hệ hotline: <strong>1900 0000</strong>.</p>
    </div>
    <div style='background:#12121f;padding:16px;text-align:center;font-size:12px;color:#666;'>
        &copy; 2025 TMT Store. All rights reserved.
    </div>
</div>", hoTen, newPassword);

            Send(toEmail, subject, body);
        }

        private static void Send(string to, string subject, string htmlBody)
        {
            var smtpHost = ConfigurationManager.AppSettings["SmtpHost"] ?? "smtp.gmail.com";
            var smtpPort = int.Parse(ConfigurationManager.AppSettings["SmtpPort"] ?? "587");
            var smtpUser = ConfigurationManager.AppSettings["SmtpUser"] ?? "";
            var smtpPass = ConfigurationManager.AppSettings["SmtpPass"] ?? "";
            var fromName = ConfigurationManager.AppSettings["SmtpFromName"] ?? "TMT Store";

            if (string.IsNullOrWhiteSpace(smtpUser) || string.IsNullOrWhiteSpace(smtpPass)) return;

            using (var msg = new MailMessage())
            {
                msg.From = new MailAddress(smtpUser, fromName);
                msg.To.Add(to);
                msg.Subject = subject;
                msg.Body = htmlBody;
                msg.IsBodyHtml = true;

                using (var client = new SmtpClient(smtpHost, smtpPort))
                {
                    client.EnableSsl = true;
                    client.Credentials = new NetworkCredential(smtpUser, smtpPass);
                    client.Send(msg);
                }
            }
        }
    }

    public class OrderItemInfo
    {
        public string ProductName { get; set; }
        public int Quantity { get; set; }
        public decimal UnitPrice { get; set; }
    }
}
