using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;

namespace WebBanLaptop
{
    public partial class SanPham : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var q0 = Convert.ToString(Request.QueryString["q"] ?? string.Empty);
            var hang0 = Convert.ToString(Request.QueryString["Hang"] ?? string.Empty);

            if (!IsPostBack && string.IsNullOrWhiteSpace(q0) && !string.IsNullOrWhiteSpace(hang0))
            {
                Response.Redirect(BuildBrowseUrl(hang0, null, null, null, null));
                return;
            }

            ApplySorting();

            EnsureDataSourceParams();

            if (!IsPostBack)
            {
                var min = Convert.ToString(Request.QueryString["min"] ?? string.Empty);
                var max = Convert.ToString(Request.QueryString["max"] ?? string.Empty);

                if (txtMinPrice != null) txtMinPrice.Text = min;
                if (txtMaxPrice != null) txtMaxPrice.Text = max;
                if (txtMinPriceM != null) txtMinPriceM.Text = min;
                if (txtMaxPriceM != null) txtMaxPriceM.Text = max;
            }
        }

        private void EnsureDataSourceParams()
        {
            if (sdsLaptopList == null) return;

            var q = Convert.ToString(Request.QueryString["q"] ?? string.Empty);
            var hang = Convert.ToString(Request.QueryString["Hang"] ?? string.Empty);

            int maLoai;
            if (!int.TryParse(Convert.ToString(Request.QueryString["MaLoai"] ?? "0"), out maLoai)) maLoai = 0;

            decimal min;
            if (!decimal.TryParse(Convert.ToString(Request.QueryString["min"] ?? "0"), out min)) min = 0;

            decimal max;
            if (!decimal.TryParse(Convert.ToString(Request.QueryString["max"] ?? "0"), out max)) max = 0;

            if (sdsLaptopList.SelectParameters["q"] != null) sdsLaptopList.SelectParameters["q"].DefaultValue = q;
            if (sdsLaptopList.SelectParameters["Hang"] != null) sdsLaptopList.SelectParameters["Hang"].DefaultValue = hang;
            if (sdsLaptopList.SelectParameters["MaLoai"] != null) sdsLaptopList.SelectParameters["MaLoai"].DefaultValue = maLoai.ToString();
            if (sdsLaptopList.SelectParameters["Min"] != null) sdsLaptopList.SelectParameters["Min"].DefaultValue = min.ToString("0");
            if (sdsLaptopList.SelectParameters["Max"] != null) sdsLaptopList.SelectParameters["Max"].DefaultValue = max.ToString("0");
        }

        protected void sdsLaptopList_Selecting(object sender, SqlDataSourceSelectingEventArgs e)
        {
            var q = Convert.ToString(Request.QueryString["q"] ?? string.Empty);
            var hang = Convert.ToString(Request.QueryString["Hang"] ?? string.Empty);

            int maLoai;
            if (!int.TryParse(Convert.ToString(Request.QueryString["MaLoai"] ?? "0"), out maLoai)) maLoai = 0;

            decimal min;
            if (!decimal.TryParse(Convert.ToString(Request.QueryString["min"] ?? "0"), out min)) min = 0;

            decimal max;
            if (!decimal.TryParse(Convert.ToString(Request.QueryString["max"] ?? "0"), out max)) max = 0;

            Action<string, object> setParam = (name, value) =>
            {
                if (e.Command.Parameters.Contains(name))
                {
                    e.Command.Parameters[name].Value = value;
                }
            };

            setParam("@q", q);
            setParam("q", q);

            setParam("@MaLoai", maLoai);
            setParam("MaLoai", maLoai);

            var hangValue = string.IsNullOrWhiteSpace(hang) ? (object)DBNull.Value : hang;
            setParam("@Hang", hangValue);
            setParam("Hang", hangValue);

            setParam("@Min", min);
            setParam("Min", min);

            setParam("@Max", max);
            setParam("Max", max);
        }

        private void ApplySorting()
        {
            if (sdsLaptopList == null) return;

            var sort = Convert.ToString(Request.QueryString["sort"] ?? string.Empty);

            var orderBy = "l.NgayTao DESC";
            if (string.Equals(sort, "price_asc", StringComparison.OrdinalIgnoreCase))
            {
                orderBy = "l.Gia ASC";
            }
            else if (string.Equals(sort, "price_desc", StringComparison.OrdinalIgnoreCase))
            {
                orderBy = "l.Gia DESC";
            }
            else if (string.Equals(sort, "new", StringComparison.OrdinalIgnoreCase))
            {
                orderBy = "l.NgayTao DESC";
            }

            sdsLaptopList.SelectCommand = @"SELECT l.MaLaptop, l.TenLaptop, l.Hang, l.CPU, l.RAM, l.Gia, l.ImageUrl, c.TenLoai
                              FROM Laptop l
                              INNER JOIN LoaiLaptop c ON c.MaLoai = l.MaLoai
                              WHERE l.TrangThai = 1
                                AND (@q = '' OR l.TenLaptop LIKE '%' + @q + '%' OR l.Hang LIKE '%' + @q + '%' OR ISNULL(l.CPU,'') LIKE '%' + @q + '%' OR ISNULL(l.GPU,'') LIKE '%' + @q + '%')
                                AND (@MaLoai = 0 OR l.MaLoai = @MaLoai)
                                AND (
                                     @Hang IS NULL
                                     OR LTRIM(RTRIM(@Hang)) = ''
                                     OR UPPER(LTRIM(RTRIM(ISNULL(l.Hang,'')))) LIKE '%' + UPPER(LTRIM(RTRIM(@Hang))) + '%'
                                     OR UPPER(LTRIM(RTRIM(ISNULL(l.TenLaptop,'')))) LIKE '%' + UPPER(LTRIM(RTRIM(@Hang))) + '%'
                                    )
                                AND (@Min = 0 OR l.Gia >= @Min)
                                AND (@Max = 0 OR l.Gia <= @Max)
                              ORDER BY " + orderBy;
        }

        protected void btnApplyFilters_Click(object sender, EventArgs e)
        {
            var minText = txtMinPrice != null ? (txtMinPrice.Text ?? string.Empty) : string.Empty;
            var maxText = txtMaxPrice != null ? (txtMaxPrice.Text ?? string.Empty) : string.Empty;

            if (string.IsNullOrWhiteSpace(minText) && txtMinPriceM != null) minText = txtMinPriceM.Text ?? string.Empty;
            if (string.IsNullOrWhiteSpace(maxText) && txtMaxPriceM != null) maxText = txtMaxPriceM.Text ?? string.Empty;

            decimal? min = ParseMoney(minText);
            decimal? max = ParseMoney(maxText);

            Response.Redirect(BuildBrowseUrl(null, null, min, max));
        }

        protected string GetBrandChipClass(string brand)
        {
            var current = Convert.ToString(Request.QueryString["Hang"] ?? string.Empty);
            if (string.Equals(current, brand, StringComparison.OrdinalIgnoreCase))
            {
                return "app-chip app-chip--active text-decoration-none filter-chip";
            }

            return "app-chip text-decoration-none filter-chip";
        }

        protected string GetCategoryChipClass(int maLoai)
        {
            int current;
            if (int.TryParse(Convert.ToString(Request.QueryString["MaLoai"] ?? "0"), out current) && current == maLoai)
            {
                return "app-chip app-chip--active text-decoration-none filter-chip";
            }

            return "app-chip text-decoration-none filter-chip";
        }

        protected string BuildBrowseUrl(string hangOverride, int? maLoaiOverride, decimal? minOverride, decimal? maxOverride)
        {
            return BuildBrowseUrl(hangOverride, maLoaiOverride, minOverride, maxOverride, null);
        }

        protected string BuildSortUrl(string sort)
        {
            return BuildBrowseUrl(null, null, null, null, sort);
        }

        protected string BuildBrowseUrl(string hangOverride, int? maLoaiOverride, decimal? minOverride, decimal? maxOverride, string sortOverride)
        {
            var q = Convert.ToString(Request.QueryString["q"] ?? string.Empty);
            var hangCurrent = Convert.ToString(Request.QueryString["Hang"] ?? string.Empty);
            var sortCurrent = Convert.ToString(Request.QueryString["sort"] ?? string.Empty);

            int maLoaiCurrent;
            if (!int.TryParse(Convert.ToString(Request.QueryString["MaLoai"] ?? "0"), out maLoaiCurrent)) maLoaiCurrent = 0;

            decimal minCurrent;
            if (!decimal.TryParse(Convert.ToString(Request.QueryString["min"] ?? "0"), out minCurrent)) minCurrent = 0;

            decimal maxCurrent;
            if (!decimal.TryParse(Convert.ToString(Request.QueryString["max"] ?? "0"), out maxCurrent)) maxCurrent = 0;

            var hang = hangOverride != null ? hangOverride : hangCurrent;
            var maLoai = maLoaiOverride.HasValue ? maLoaiOverride.Value : maLoaiCurrent;
            var min = minOverride.HasValue ? minOverride.Value : minCurrent;
            var max = maxOverride.HasValue ? maxOverride.Value : maxCurrent;
            var sort = sortOverride != null ? sortOverride : sortCurrent;

            if (hangOverride != null)
            {
                if (string.IsNullOrWhiteSpace(q) || string.Equals(q, hangCurrent, StringComparison.OrdinalIgnoreCase))
                {
                    q = hangOverride;
                }
            }

            if (string.IsNullOrWhiteSpace(q) && !string.IsNullOrWhiteSpace(hang))
            {
                q = hang;
            }

            var url = "SanPham.aspx";
            var qs = HttpUtility.ParseQueryString(string.Empty);

            if (!string.IsNullOrWhiteSpace(q)) qs["q"] = q;
            if (maLoai > 0) qs["MaLoai"] = maLoai.ToString();
            if (!string.IsNullOrWhiteSpace(hang)) qs["Hang"] = hang;
            if (min > 0) qs["min"] = min.ToString("0");
            if (max > 0) qs["max"] = max.ToString("0");
            if (!string.IsNullOrWhiteSpace(sort)) qs["sort"] = sort;

            var built = qs.ToString();
            return string.IsNullOrWhiteSpace(built) ? url : (url + "?" + built);
        }

        private decimal? ParseMoney(string input)
        {
            if (string.IsNullOrWhiteSpace(input)) return null;

            var s = (input ?? string.Empty).Trim();
            s = s.Replace("đ", "");
            s = s.Replace("VND", "");
            s = s.Replace("vnd", "");
            s = s.Replace(".", "");
            s = s.Replace(",", "");
            s = s.Replace(" ", "");

            decimal value;
            if (decimal.TryParse(s, out value)) return value;
            return null;
        }
    }
}