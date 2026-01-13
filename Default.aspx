<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebBanLaptop.Default" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="row g-4 align-items-stretch">
        <div class="col-12 col-lg-7">
            <div class="app-surface app-hero p-4 p-lg-5 h-100">
                <div class="d-inline-flex align-items-center gap-2 mb-3">
                    <span class="app-chip app-chip--primary">New Season</span>
                    <span class="app-chip">Laptop chính hãng</span>
                    <span class="app-chip">Trả góp 0%</span>
                </div>
                <h1 class="display-6 fw-bold mb-3">Chọn laptop chuẩn nhu cầu, mua sắm an tâm.</h1>
                <p class="text-secondary fs-6 mb-4">
                    Từ văn phòng, đồ họa đến gaming. So sánh cấu hình nhanh, ưu đãi rõ ràng, giao hàng tiện lợi.
                </p>

                <div class="row g-2">
                    <div class="col-12 col-md-8">
                        <div class="input-group">
                            <span class="input-group-text">Tìm</span>
                            <input type="text" class="form-control bg-transparent text-white" placeholder="Ví dụ: i5 12th, RTX 4060, ThinkPad..." />
                        </div>
                    </div>
                    <div class="col-12 col-md-4">
                        <a class="btn btn-primary w-100" href="SanPham.aspx">Khám phá ngay</a>
                    </div>
                </div>

                <div class="d-flex flex-wrap gap-2 mt-4">
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=2">Gaming</a>
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?q=Ultrabook">Ultrabook</a>
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=1">Văn phòng</a>
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=3">Đồ họa</a>
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=4">Sinh viên</a>
                </div>
            </div>
        </div>

        <div class="col-12 col-lg-5">
            <div class="app-surface p-4 h-100">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <h2 class="h5 mb-0 fw-semibold">Ưu đãi nổi bật</h2>
                    <a class="small text-decoration-none" href="SanPham.aspx">Xem tất cả</a>
                </div>

                <div class="row g-3">
                    <div class="col-12">
                        <div class="app-card p-3">
                            <div class="d-flex align-items-start gap-3">
                                <div class="rounded-3 d-flex align-items-center justify-content-center" style="width:40px;height:40px;background:rgba(34,211,238,.18);color:rgba(234,242,255,.92);">
                                    <strong>%</strong>
                                </div>
                                <div>
                                    <div class="fw-semibold">Giảm đến 2.000.000đ</div>
                                    <div class="text-secondary small">Áp dụng cho một số mẫu laptop hot trong tuần.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-12">
                        <div class="app-card p-3">
                            <div class="d-flex align-items-start gap-3">
                                <div class="rounded-3 d-flex align-items-center justify-content-center" style="width:40px;height:40px;background:rgba(59,130,246,.18);color:rgba(234,242,255,.92);">
                                    <strong>+</strong>
                                </div>
                                <div>
                                    <div class="fw-semibold">Tặng chuột + balo</div>
                                    <div class="text-secondary small">Khi mua laptop từ 15 triệu.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-12">
                        <div class="app-card p-3">
                            <div class="d-flex align-items-start gap-3">
                                <div class="rounded-3 d-flex align-items-center justify-content-center" style="width:40px;height:40px;background:rgba(139,92,246,.16);color:rgba(234,242,255,.92);">
                                    <strong>★</strong>
                                </div>
                                <div>
                                    <div class="fw-semibold">Bảo hành 12 tháng</div>
                                    <div class="text-secondary small">Hỗ trợ đổi mới theo chính sách.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="mt-5">
        <div class="d-flex align-items-end justify-content-between gap-3 mb-3">
            <div>
                <h2 class="h4 mb-1 fw-bold">Sản phẩm đề xuất</h2>
                <div class="text-secondary">Gợi ý nhanh theo xu hướng mua sắm</div>
            </div>
            <a class="btn btn-outline-light btn-sm" href="SanPham.aspx">Xem danh sách</a>
        </div>

        <asp:Repeater ID="rptLaptop" runat="server" DataSourceID="sdsLaptopNew">
            <HeaderTemplate>
                <div class="row g-3">
            </HeaderTemplate>
            <ItemTemplate>
                <div class="col-12 col-md-6 col-xl-3">
                    <div class="app-card app-card--hover h-100">
                        <a class="text-decoration-none" href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>
                            <img class="app-product-img w-100" alt="Laptop" src='<%# string.IsNullOrEmpty(Convert.ToString(Eval("ImageUrl"))) ? "Images/laptop-default.svg" : ("Images/" + Convert.ToString(Eval("ImageUrl"))) %>' />
                        </a>
                        <div class="p-3">
                            <div class="fw-semibold mb-1 text-truncate" title='<%# Eval("TenLaptop") %>'><%# Eval("TenLaptop") %></div>
                            <div class="text-secondary small mb-2"><%# Eval("Hang") %> • <%# Eval("CPU") %> • <%# Eval("RAM") %></div>
                            <div class="d-flex align-items-center justify-content-between">
                                <div class="app-price"><%# string.Format("{0:N0}đ", Eval("Gia")) %></div>
                                <a class="btn btn-sm btn-outline-light" href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>Xem</a>
                            </div>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
            <FooterTemplate>
                </div>
            </FooterTemplate>
        </asp:Repeater>

        <asp:SqlDataSource ID="sdsLaptopNew" runat="server"
            ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
            SelectCommand="SELECT TOP 8 MaLaptop, TenLaptop, Hang, CPU, RAM, Gia, ImageUrl FROM Laptop WHERE TrangThai = 1 ORDER BY NgayTao DESC" />
    </div>
</asp:Content>
