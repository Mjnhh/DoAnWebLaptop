using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebBanLaptop
{
    public partial class SoSanhLaptop : System.Web.UI.Page
    {
        private List<int> CompareIds
        {
            get
            {
                var list = Session["CompareIds"] as List<int>;
                if (list == null) { list = new List<int>(); Session["CompareIds"] = list; }
                return list;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Support adding via querystring: SoSanhLaptop.aspx?add=5
                var addId = Request.QueryString["add"];
                if (!string.IsNullOrEmpty(addId))
                {
                    int id;
                    if (int.TryParse(addId, out id) && !CompareIds.Contains(id) && CompareIds.Count < 3)
                    {
                        CompareIds.Add(id);
                    }
                }

                LoadDropdown();
                BuildComparison();
            }
        }

        private void LoadDropdown()
        {
            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            using (var conn = new SqlConnection(cs))
            using (var cmd = new SqlCommand("SELECT MaLaptop, TenLaptop + ' - ' + Hang AS DisplayName FROM Laptop WHERE TrangThai=1 ORDER BY TenLaptop", conn))
            {
                conn.Open();
                ddlLaptop.Items.Clear();
                ddlLaptop.Items.Add(new ListItem("-- Chọn laptop --", "0"));
                using (var rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        ddlLaptop.Items.Add(new ListItem(
                            Convert.ToString(rd["DisplayName"]),
                            Convert.ToString(rd["MaLaptop"])));
                    }
                }
            }
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            int id;
            if (!int.TryParse(ddlLaptop.SelectedValue, out id) || id == 0)
            {
                lblMsg.Text = "Vui lòng chọn một laptop.";
                lblMsg.Visible = true;
                return;
            }

            if (CompareIds.Contains(id))
            {
                lblMsg.Text = "Laptop này đã có trong danh sách so sánh.";
                lblMsg.Visible = true;
                return;
            }

            if (CompareIds.Count >= 3)
            {
                lblMsg.Text = "Tối đa 3 laptop. Hãy xóa bớt trước khi thêm.";
                lblMsg.Visible = true;
                return;
            }

            CompareIds.Add(id);
            lblMsg.Visible = false;
            LoadDropdown();
            BuildComparison();
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            CompareIds.Clear();
            lblMsg.Visible = false;
            LoadDropdown();
            BuildComparison();
        }

        private void BuildComparison()
        {
            if (CompareIds.Count < 1)
            {
                phEmpty.Visible = true;
                phCompare.Visible = false;
                return;
            }

            var cs = ConfigurationManager.ConnectionStrings["WebBanLaptopDBConnectionString"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(cs)) return;

            var laptops = new List<Dictionary<string, string>>();

            using (var conn = new SqlConnection(cs))
            {
                conn.Open();
                foreach (var id in CompareIds)
                {
                    using (var cmd = new SqlCommand(
                        "SELECT l.*, ll.TenLoai FROM Laptop l LEFT JOIN LoaiLaptop ll ON ll.MaLoai=l.MaLoai WHERE l.MaLaptop=@Id", conn))
                    {
                        cmd.Parameters.AddWithValue("@Id", id);
                        using (var rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                var dict = new Dictionary<string, string>();
                                dict["MaLaptop"] = Convert.ToString(rd["MaLaptop"]);
                                dict["TenLaptop"] = Convert.ToString(rd["TenLaptop"]);
                                dict["Hang"] = Convert.ToString(rd["Hang"]);
                                dict["CPU"] = Convert.ToString(rd["CPU"]);
                                dict["RAM"] = Convert.ToString(rd["RAM"]);
                                dict["SSD"] = Convert.ToString(rd["SSD"]);
                                dict["GPU"] = Convert.ToString(rd["GPU"]);
                                dict["ManHinh"] = Convert.ToString(rd["ManHinh"]);
                                dict["TrongLuongKg"] = rd["TrongLuongKg"] != DBNull.Value ? string.Format("{0:F2} kg", rd["TrongLuongKg"]) : "N/A";
                                dict["BaoHanhThang"] = Convert.ToString(rd["BaoHanhThang"]) + " tháng";
                                dict["Gia"] = string.Format("{0:N0}đ", rd["Gia"]);
                                dict["GiaRaw"] = Convert.ToString(rd["Gia"]);
                                dict["SoLuongTon"] = Convert.ToInt32(rd["SoLuongTon"]) > 0 ? "Còn hàng" : "Hết hàng";
                                dict["TenLoai"] = Convert.ToString(rd["TenLoai"]);
                                dict["ImageUrl"] = Convert.ToString(rd["ImageUrl"]);
                                laptops.Add(dict);
                            }
                        }
                    }
                }
            }

            if (laptops.Count < 1)
            {
                phEmpty.Visible = true;
                phCompare.Visible = false;
                return;
            }

            phEmpty.Visible = false;
            phCompare.Visible = true;

            var sb = new StringBuilder();
            sb.Append("<table class='compare-table'>");

            // Header row with images and names
            sb.Append("<tr><th></th>");
            foreach (var l in laptops)
            {
                var imgSrc = string.IsNullOrEmpty(l["ImageUrl"]) ? "Images/default.jpg" : "Images/" + l["ImageUrl"];
                sb.AppendFormat("<td class='text-center'><img src='{0}' class='compare-img mb-2' alt='{1}' onerror=\"this.src='Images/default.jpg'\" /><div class='compare-name'>{1}</div>" +
                    "<a href='ChiTietSanPham.aspx?id={2}' class='btn btn-outline-primary btn-sm mt-2'>Xem chi tiết</a>" +
                    "<a href='SoSanhLaptop.aspx?remove={2}' class='btn btn-outline-danger btn-sm mt-2 ms-1'>Xóa</a></td>",
                    HttpUtility.HtmlAttributeEncode(imgSrc),
                    HttpUtility.HtmlEncode(l["TenLaptop"]),
                    l["MaLaptop"]);
            }
            sb.Append("</tr>");

            // Spec rows
            var specs = new[]
            {
                new[] { "Giá", "Gia" },
                new[] { "Hãng", "Hang" },
                new[] { "Loại", "TenLoai" },
                new[] { "CPU", "CPU" },
                new[] { "RAM", "RAM" },
                new[] { "Ổ cứng", "SSD" },
                new[] { "GPU", "GPU" },
                new[] { "Màn hình", "ManHinh" },
                new[] { "Trọng lượng", "TrongLuongKg" },
                new[] { "Bảo hành", "BaoHanhThang" },
                new[] { "Tồn kho", "SoLuongTon" }
            };

            foreach (var spec in specs)
            {
                sb.AppendFormat("<tr><th>{0}</th>", HttpUtility.HtmlEncode(spec[0]));

                // Check if values differ to highlight
                var values = laptops.Select(l => l.ContainsKey(spec[1]) ? l[spec[1]] : "").ToList();
                var allSame = values.Distinct().Count() <= 1;

                foreach (var l in laptops)
                {
                    var val = l.ContainsKey(spec[1]) ? l[spec[1]] : "N/A";
                    var cssClass = spec[0] == "Giá" ? "compare-price" : "";
                    var highlight = !allSame && laptops.Count > 1 ? " compare-highlight" : "";
                    sb.AppendFormat("<td class='{0}{1}'>{2}</td>", cssClass, highlight, HttpUtility.HtmlEncode(val));
                }
                sb.Append("</tr>");
            }

            sb.Append("</table>");
            litTable.Text = sb.ToString();
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);

            // Handle remove via querystring
            if (!IsPostBack)
            {
                var removeId = Request.QueryString["remove"];
                if (!string.IsNullOrEmpty(removeId))
                {
                    int id;
                    if (int.TryParse(removeId, out id))
                    {
                        CompareIds.Remove(id);
                        Response.Redirect("SoSanhLaptop.aspx");
                    }
                }
            }
        }
    }
}
