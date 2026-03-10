using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Data.SqlClient;

namespace WebBanLaptop.Admin
{
    public partial class Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadStats();
                LoadAdminName();
                InitYearDropdown();
                LoadRevenueData();
            }
        }

        private void LoadAdminName()
        {
            if (litAdminName != null)
            {
                litAdminName.Text = Convert.ToString(Session["AdminFullName"] ?? "Admin");
            }
        }

        private void InitYearDropdown()
        {
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            try
            {
                ddlRevenueYear.Items.Clear();
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();
                    using (var cmd = new SqlCommand(
                        "SELECT DISTINCT YEAR(NgayDat) AS Nam FROM DonHang WHERE TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành') ORDER BY Nam DESC", conn))
                    using (var rd = cmd.ExecuteReader())
                    {
                        while (rd.Read())
                        {
                            ddlRevenueYear.Items.Add(new ListItem(rd["Nam"].ToString(), rd["Nam"].ToString()));
                        }
                    }
                }
                if (ddlRevenueYear.Items.Count == 0)
                {
                    ddlRevenueYear.Items.Add(new ListItem(DateTime.Now.Year.ToString(), DateTime.Now.Year.ToString()));
                }
            }
            catch
            {
                ddlRevenueYear.Items.Add(new ListItem(DateTime.Now.Year.ToString(), DateTime.Now.Year.ToString()));
            }
        }

        protected void ddlRevenueYear_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadRevenueData();
        }

        protected void ddlRevenueMonth_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadRevenueData();
        }

        private void LoadRevenueData()
        {
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            int year;
            if (!int.TryParse(ddlRevenueYear.SelectedValue, out year)) year = DateTime.Now.Year;
            int month;
            if (!int.TryParse(ddlRevenueMonth.SelectedValue, out month)) month = 0;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();

                    if (month == 0)
                    {
                        // Doanh thu theo tháng
                        hfChartMode.Value = "month";
                        var labels = new List<string>();
                        var data = new List<decimal>();

                        using (var cmd = new SqlCommand(@"
SELECT m.Thang, ISNULL(r.DoanhThu, 0) AS DoanhThu
FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)) m(Thang)
LEFT JOIN (
    SELECT MONTH(NgayDat) AS Thang, SUM(TongTien) AS DoanhThu
    FROM DonHang
    WHERE YEAR(NgayDat) = @Year AND TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành')
    GROUP BY MONTH(NgayDat)
) r ON m.Thang = r.Thang
ORDER BY m.Thang", conn))
                        {
                            cmd.Parameters.AddWithValue("@Year", year);
                            using (var rd = cmd.ExecuteReader())
                            {
                                while (rd.Read())
                                {
                                    labels.Add("T" + rd["Thang"]);
                                    data.Add(Convert.ToDecimal(rd["DoanhThu"]));
                                }
                            }
                        }

                        hfChartLabels.Value = "[" + string.Join(",", labels.Select(l => "\"" + l + "\"")) + "]";
                        hfChartData.Value = "[" + string.Join(",", data) + "]";

                        // Bảng chi tiết theo tháng
                        var sb = new StringBuilder();
                        int totalOrders = 0;
                        decimal totalRevenue = 0;
                        using (var cmd = new SqlCommand(@"
SELECT MONTH(NgayDat) AS Thang, COUNT(*) AS SoDon, SUM(TongTien) AS DoanhThu
FROM DonHang
WHERE YEAR(NgayDat) = @Year AND TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành')
GROUP BY MONTH(NgayDat)
ORDER BY Thang", conn))
                        {
                            cmd.Parameters.AddWithValue("@Year", year);
                            using (var rd = cmd.ExecuteReader())
                            {
                                while (rd.Read())
                                {
                                    int soDon = Convert.ToInt32(rd["SoDon"]);
                                    decimal dt = Convert.ToDecimal(rd["DoanhThu"]);
                                    totalOrders += soDon;
                                    totalRevenue += dt;
                                    sb.AppendFormat("<tr><td>Tháng {0}</td><td>{1}</td><td class='text-end'>{2:N0}đ</td></tr>",
                                        rd["Thang"], soDon, dt);
                                }
                            }
                        }
                        if (sb.Length == 0) sb.Append("<tr><td colspan='3' class='text-center text-secondary'>Chưa có dữ liệu</td></tr>");
                        litDailyRevenue.Text = sb.ToString();
                        litTotalOrders.Text = totalOrders.ToString();
                        litTotalRevenue.Text = string.Format("{0:N0}đ", totalRevenue);
                    }
                    else
                    {
                        // Doanh thu theo ngày trong tháng
                        hfChartMode.Value = "day";
                        var labels = new List<string>();
                        var data = new List<decimal>();
                        int daysInMonth = DateTime.DaysInMonth(year, month);

                        using (var cmd = new SqlCommand(@"
SELECT d.Ngay, ISNULL(r.DoanhThu, 0) AS DoanhThu
FROM (
    SELECT TOP (@Days) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS Ngay
    FROM sys.all_objects
) d
LEFT JOIN (
    SELECT DAY(NgayDat) AS Ngay, SUM(TongTien) AS DoanhThu
    FROM DonHang
    WHERE YEAR(NgayDat) = @Year AND MONTH(NgayDat) = @Month AND TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành')
    GROUP BY DAY(NgayDat)
) r ON d.Ngay = r.Ngay
ORDER BY d.Ngay", conn))
                        {
                            cmd.Parameters.AddWithValue("@Year", year);
                            cmd.Parameters.AddWithValue("@Month", month);
                            cmd.Parameters.AddWithValue("@Days", daysInMonth);
                            using (var rd = cmd.ExecuteReader())
                            {
                                while (rd.Read())
                                {
                                    labels.Add(Convert.ToInt32(rd["Ngay"]).ToString("D2") + "/" + month);
                                    data.Add(Convert.ToDecimal(rd["DoanhThu"]));
                                }
                            }
                        }

                        hfChartLabels.Value = "[" + string.Join(",", labels.Select(l => "\"" + l + "\"")) + "]";
                        hfChartData.Value = "[" + string.Join(",", data) + "]";

                        // Bảng chi tiết theo ngày
                        var sb = new StringBuilder();
                        int totalOrders = 0;
                        decimal totalRevenue = 0;
                        using (var cmd = new SqlCommand(@"
SELECT DAY(NgayDat) AS Ngay, COUNT(*) AS SoDon, SUM(TongTien) AS DoanhThu
FROM DonHang
WHERE YEAR(NgayDat) = @Year AND MONTH(NgayDat) = @Month AND TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành')
GROUP BY DAY(NgayDat)
ORDER BY Ngay", conn))
                        {
                            cmd.Parameters.AddWithValue("@Year", year);
                            cmd.Parameters.AddWithValue("@Month", month);
                            using (var rd = cmd.ExecuteReader())
                            {
                                while (rd.Read())
                                {
                                    int soDon = Convert.ToInt32(rd["SoDon"]);
                                    decimal dt = Convert.ToDecimal(rd["DoanhThu"]);
                                    totalOrders += soDon;
                                    totalRevenue += dt;
                                    sb.AppendFormat("<tr><td>{0:D2}/{1:D2}/{2}</td><td>{3}</td><td class='text-end'>{4:N0}đ</td></tr>",
                                        Convert.ToInt32(rd["Ngay"]), month, year, soDon, dt);
                                }
                            }
                        }
                        if (sb.Length == 0) sb.Append("<tr><td colspan='3' class='text-center text-secondary'>Chưa có dữ liệu</td></tr>");
                        litDailyRevenue.Text = sb.ToString();
                        litTotalOrders.Text = totalOrders.ToString();
                        litTotalRevenue.Text = string.Format("{0:N0}đ", totalRevenue);
                    }
                }
            }
            catch { }
        }

        private void LoadStats()
        {
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            try
            {
                using (var conn = new SqlConnection(cs))
                {
                    conn.Open();

                    using (var cmd = new SqlCommand("SELECT COUNT(1) FROM Laptop WHERE TrangThai = 1", conn))
                    {
                        var result = cmd.ExecuteScalar();
                        if (litProductCount != null) litProductCount.Text = Convert.ToString(result ?? "0");
                    }

                    using (var cmd = new SqlCommand("SELECT COUNT(1) FROM DonHang", conn))
                    {
                        var result = cmd.ExecuteScalar();
                        if (litOrderCount != null) litOrderCount.Text = Convert.ToString(result ?? "0");
                    }

                    using (var cmd = new SqlCommand("SELECT COUNT(1) FROM KhachHang WHERE TrangThai = 1", conn))
                    {
                        var result = cmd.ExecuteScalar();
                        if (litCustomerCount != null) litCustomerCount.Text = Convert.ToString(result ?? "0");
                    }

                    using (var cmd = new SqlCommand("SELECT ISNULL(SUM(TongTien), 0) FROM DonHang WHERE TrangThai IN (N'Đã giao / Hoàn tất', N'Hoàn thành')", conn))
                    {
                        var result = cmd.ExecuteScalar();
                        decimal revenue = 0;
                        if (result != null && result != DBNull.Value) decimal.TryParse(Convert.ToString(result), out revenue);
                        if (litRevenue != null) litRevenue.Text = string.Format("{0:N0}đ", revenue);
                    }
                }
            }
            catch { }
        }

        protected string GetStatusBadgeClass(object status)
        {
            var s = Convert.ToString(status ?? string.Empty).Trim();
            if (string.Equals(s, "Đã giao / Hoàn tất", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Hoàn thành", StringComparison.OrdinalIgnoreCase))
                return "badge bg-success";
            if (string.Equals(s, "Đang vận chuyển", StringComparison.OrdinalIgnoreCase))
                return "badge bg-info text-dark";
            if (string.Equals(s, "Đã hủy", StringComparison.OrdinalIgnoreCase))
                return "badge bg-danger";
            return "badge bg-warning text-dark";
        }

        protected string GetStatusText(object status)
        {
            var s = Convert.ToString(status ?? string.Empty).Trim();
            if (string.IsNullOrWhiteSpace(s) || string.Equals(s, "Đang chờ", StringComparison.OrdinalIgnoreCase) || string.Equals(s, "Mới", StringComparison.OrdinalIgnoreCase)) return "Chờ xử lý";
            return s;
        }
    }
}