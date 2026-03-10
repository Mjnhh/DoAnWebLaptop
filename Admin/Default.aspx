<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/AdminLayout.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebBanLaptop.Admin.Default" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .stat-card { transition: transform .18s ease, box-shadow .18s ease; }
        .stat-card:hover { transform: translateY(-2px); box-shadow: 0 12px 28px rgba(0,0,0,.25); }
        .stat-icon { width: 48px; height: 48px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 1.25rem; }
        .stat-value { font-size: 1.75rem; font-weight: 700; }
        .quick-link { transition: background .15s ease, border-color .15s ease; }
        .quick-link:hover { background: rgba(255,255,255,.08); border-color: rgba(34,211,238,.3); }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h3 fw-bold mb-1">Tổng quan</h1>
            <div class="text-secondary">Xin chào, <strong><asp:Literal ID="litAdminName" runat="server" /></strong>! Quản trị hệ thống WebBanLaptop.</div>
        </div>
        <div class="d-flex gap-2">
            <a class="btn btn-outline-light btn-sm" href="../Default.aspx" target="_blank">Xem website</a>
            <a class="btn btn-primary btn-sm" href="Laptop.aspx">+ Thêm laptop</a>
        </div>
    </div>

    <div class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="app-card stat-card p-3 h-100">
                <div class="d-flex align-items-center gap-3">
                    <div class="stat-icon" style="background: rgba(34,211,238,.15); color: #22D3EE;">📦</div>
                    <div>
                        <div class="text-secondary small">Sản phẩm</div>
                        <div class="stat-value"><asp:Literal ID="litProductCount" runat="server" Text="0" /></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="app-card stat-card p-3 h-100">
                <div class="d-flex align-items-center gap-3">
                    <div class="stat-icon" style="background: rgba(59,130,246,.15); color: #3B82F6;">🛒</div>
                    <div>
                        <div class="text-secondary small">Đơn hàng</div>
                        <div class="stat-value"><asp:Literal ID="litOrderCount" runat="server" Text="0" /></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="app-card stat-card p-3 h-100">
                <div class="d-flex align-items-center gap-3">
                    <div class="stat-icon" style="background: rgba(139,92,246,.15); color: #8B5CF6;">👥</div>
                    <div>
                        <div class="text-secondary small">Khách hàng</div>
                        <div class="stat-value"><asp:Literal ID="litCustomerCount" runat="server" Text="0" /></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="app-card stat-card p-3 h-100">
                <div class="d-flex align-items-center gap-3">
                    <div class="stat-icon" style="background: rgba(34,197,94,.15); color: #22C55E;">💰</div>
                    <div>
                        <div class="text-secondary small">Doanh thu</div>
                        <div class="stat-value" style="font-size:1.25rem;"><asp:Literal ID="litRevenue" runat="server" Text="0đ" /></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Doanh thu theo tháng & ngày -->
    <div class="row g-3 mb-4">
        <div class="col-12">
            <div class="app-card p-4">
                <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-3">
                    <div class="fw-semibold" style="font-size:1.1rem;">Thống kê doanh thu</div>
                    <div class="d-flex gap-2">
                        <asp:DropDownList ID="ddlRevenueYear" runat="server" CssClass="form-select form-select-sm" style="width:auto;" AutoPostBack="true" OnSelectedIndexChanged="ddlRevenueYear_SelectedIndexChanged" />
                        <asp:DropDownList ID="ddlRevenueMonth" runat="server" CssClass="form-select form-select-sm" style="width:auto;" AutoPostBack="true" OnSelectedIndexChanged="ddlRevenueMonth_SelectedIndexChanged">
                            <asp:ListItem Value="0" Text="-- Tất cả tháng --" />
                            <asp:ListItem Value="1" Text="Tháng 1" />
                            <asp:ListItem Value="2" Text="Tháng 2" />
                            <asp:ListItem Value="3" Text="Tháng 3" />
                            <asp:ListItem Value="4" Text="Tháng 4" />
                            <asp:ListItem Value="5" Text="Tháng 5" />
                            <asp:ListItem Value="6" Text="Tháng 6" />
                            <asp:ListItem Value="7" Text="Tháng 7" />
                            <asp:ListItem Value="8" Text="Tháng 8" />
                            <asp:ListItem Value="9" Text="Tháng 9" />
                            <asp:ListItem Value="10" Text="Tháng 10" />
                            <asp:ListItem Value="11" Text="Tháng 11" />
                            <asp:ListItem Value="12" Text="Tháng 12" />
                        </asp:DropDownList>
                    </div>
                </div>
                <div class="row g-3">
                    <div class="col-12 col-lg-7">
                        <div style="position:relative; height:320px;">
                            <canvas id="revenueChart"></canvas>
                        </div>
                    </div>
                    <div class="col-12 col-lg-5">
                        <div class="fw-semibold mb-2 small text-secondary">Chi tiết doanh thu theo ngày</div>
                        <div style="max-height:300px; overflow-y:auto;">
                            <table class="table table-sm table-hover align-middle mb-0" style="font-size:.85rem;">
                                <thead class="table-light">
                                    <tr><th>Ngày</th><th>Số đơn</th><th class="text-end">Doanh thu</th></tr>
                                </thead>
                                <tbody>
                                    <asp:Literal ID="litDailyRevenue" runat="server" />
                                </tbody>
                                <tfoot class="table-light fw-bold">
                                    <tr>
                                        <td>Tổng</td>
                                        <td><asp:Literal ID="litTotalOrders" runat="server" Text="0" /></td>
                                        <td class="text-end"><asp:Literal ID="litTotalRevenue" runat="server" Text="0đ" /></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-3">
        <div class="col-12 col-lg-8">
            <div class="app-card p-4 h-100">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <div class="fw-semibold">Đơn hàng gần đây</div>
                    <a class="small text-decoration-none" href="DonHang.aspx">Xem tất cả →</a>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvRecentOrders" runat="server" DataSourceID="sdsRecentOrders"
                        AutoGenerateColumns="false" CssClass="table table-sm table-hover align-middle mb-0"
                        EmptyDataText="Chưa có đơn hàng nào.">
                        <Columns>
                            <asp:BoundField DataField="MaDH" HeaderText="Mã" />
                            <asp:BoundField DataField="HoTen" HeaderText="Khách hàng" />
                            <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                            <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0}đ" />
                            <asp:TemplateField HeaderText="Trạng thái">
                                <ItemTemplate>
                                    <span class='<%# GetStatusBadgeClass(Eval("TrangThai")) %>'><%# GetStatusText(Eval("TrangThai")) %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
        <div class="col-12 col-lg-4">
            <div class="app-card p-4 h-100">
                <div class="fw-semibold mb-3">Truy cập nhanh</div>
                <div class="d-flex flex-column gap-2">
                    <a class="app-card quick-link p-3 text-decoration-none d-flex align-items-center gap-3" href="Laptop.aspx">
                        <span style="font-size:1.25rem;">💻</span>
                        <div>
                            <div class="fw-semibold">Quản lý Laptop</div>
                            <div class="text-secondary small">Thêm, sửa, xóa sản phẩm</div>
                        </div>
                    </a>
                    <a class="app-card quick-link p-3 text-decoration-none d-flex align-items-center gap-3" href="DonHang.aspx">
                        <span style="font-size:1.25rem;">📋</span>
                        <div>
                            <div class="fw-semibold">Quản lý Đơn hàng</div>
                            <div class="text-secondary small">Xử lý và cập nhật trạng thái</div>
                        </div>
                    </a>
                    <a class="app-card quick-link p-3 text-decoration-none d-flex align-items-center gap-3" href="KhachHang.aspx">
                        <span style="font-size:1.25rem;">👤</span>
                        <div>
                            <div class="fw-semibold">Quản lý Khách hàng</div>
                            <div class="text-secondary small">Xem và quản lý tài khoản</div>
                        </div>
                    </a>
                    <a class="app-card quick-link p-3 text-decoration-none d-flex align-items-center gap-3" href="LoaiLaptop.aspx">
                        <span style="font-size:1.25rem;">📁</span>
                        <div>
                            <div class="fw-semibold">Danh mục Loại laptop</div>
                            <div class="text-secondary small">Phân loại sản phẩm</div>
                        </div>
                    </a>
                </div>
            </div>
        </div>
    </div>

    <asp:SqlDataSource ID="sdsRecentOrders" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT TOP 5 d.MaDH, k.HoTen, d.NgayDat, d.TongTien, d.TrangThai FROM DonHang d INNER JOIN KhachHang k ON k.MaKH = d.MaKH ORDER BY d.NgayDat DESC" />

    <asp:HiddenField ID="hfChartLabels" runat="server" />
    <asp:HiddenField ID="hfChartData" runat="server" />
    <asp:HiddenField ID="hfChartMode" runat="server" Value="month" />

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
    <script>
        (function () {
            var labels = JSON.parse(document.getElementById('<%= hfChartLabels.ClientID %>').value || '[]');
            var data = JSON.parse(document.getElementById('<%= hfChartData.ClientID %>').value || '[]');
            var mode = document.getElementById('<%= hfChartMode.ClientID %>').value;
            var title = mode === 'day' ? 'Doanh thu theo ngày' : 'Doanh thu theo tháng';
            var ctx = document.getElementById('revenueChart');
            if (!ctx) return;
            new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Doanh thu (đ)',
                        data: data,
                        backgroundColor: 'rgba(34,211,238,.35)',
                        borderColor: '#22D3EE',
                        borderWidth: 2,
                        borderRadius: 6,
                        maxBarThickness: 48
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        title: { display: true, text: title, color: '#e2e8f0', font: { size: 14, weight: '600' } },
                        tooltip: {
                            callbacks: {
                                label: function (c) { return c.parsed.y.toLocaleString('vi-VN') + 'đ'; }
                            }
                        }
                    },
                    scales: {
                        x: { ticks: { color: '#94a3b8', font: { size: 11 } }, grid: { display: false } },
                        y: {
                            ticks: {
                                color: '#94a3b8', font: { size: 11 },
                                callback: function (v) { return v >= 1e6 ? (v / 1e6) + 'tr' : v >= 1e3 ? (v / 1e3) + 'k' : v; }
                            },
                            grid: { color: 'rgba(255,255,255,.06)' },
                            beginAtZero: true
                        }
                    }
                }
            });
        })();
    </script>
</asp:Content>
