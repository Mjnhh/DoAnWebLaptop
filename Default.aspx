<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebBanLaptop.Default" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .app-badge--soldout {
            position: absolute;
            top: 12px;
            left: 12px;
            background: rgba(239,68,68,0.9);
            color: #fff;
            font-size: .75rem;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 999px;
            display: none;
        }
        .app-card--soldout .app-badge--soldout {
            display: inline-block;
        }
        .app-outstock-note {
            display: none;
            font-size: .8rem;
        }
        .app-card--soldout .app-outstock-note {
            display: block;
        }
        .app-card--soldout .btn-outline-light.disabled {
            opacity: .4;
            pointer-events: none;
        }
    </style>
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
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=1">Văn phòng</a>
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=3">Đồ họa</a>
                    <a class="app-chip text-decoration-none" href="SanPham.aspx?MaLoai=4">Sinh viên</a>
                </div>
            </div>
        </div>

        <div class="col-12 col-lg-5">
            <div class="app-surface h-100 p-0">
                <div id="laptopCarousel" class="carousel slide h-100" data-bs-ride="carousel">
                    <div class="carousel-indicators">
                        <button type="button" data-bs-target="#laptopCarousel" data-bs-slide-to="0" class="active"></button>
                        <button type="button" data-bs-target="#laptopCarousel" data-bs-slide-to="1"></button>
                        <button type="button" data-bs-target="#laptopCarousel" data-bs-slide-to="2"></button>
                        <button type="button" data-bs-target="#laptopCarousel" data-bs-slide-to="3"></button>
                    </div>
                    <div class="carousel-inner h-100">
                        <div class="carousel-item active h-100">
                            <img src="Images/gaming-laptop.jpg" class="d-block w-100 h-100 object-fit-cover" alt="Gaming Laptop">
                        </div>
                        <div class="carousel-item h-100">
                            <img src="Images/office-laptop.jpg" class="d-block w-100 h-100 object-fit-cover" alt="Office Laptop">
                        </div>
                        <div class="carousel-item h-100">
                            <img src="Images/design-laptop.jpg" class="d-block w-100 h-100 object-fit-cover" alt="Design Laptop">
                        </div>
                        <div class="carousel-item h-100">
                            <img src="Images/student-laptop.jpg" class="d-block w-100 h-100 object-fit-cover" alt="Student Laptop">
                        </div>
                    </div>
                    <button class="carousel-control-prev" type="button" data-bs-target="#laptopCarousel" data-bs-slide="prev">
                        <span class="carousel-control-prev-icon"></span>
                    </button>
                    <button class="carousel-control-next" type="button" data-bs-target="#laptopCarousel" data-bs-slide="next">
                        <span class="carousel-control-next-icon"></span>
                    </button>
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
                    <div class='<%# "app-card app-card--hover h-100" + (Convert.ToInt32(Eval("SoLuongTon")) > 0 ? string.Empty : " app-card--soldout") %>'>
                        <a class="text-decoration-none position-relative" href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>
                            <img class="app-product-img w-100" alt="Laptop" src='<%# string.IsNullOrEmpty(Convert.ToString(Eval("ImageUrl"))) ? "Images/laptop-default.svg" : ("Images/" + Convert.ToString(Eval("ImageUrl"))) %>' />
                            <span class="app-badge--soldout">Hết hàng</span>
                        </a>
                        <div class="p-3">
                            <div class="fw-semibold mb-1 text-truncate" title='<%# Eval("TenLaptop") %>'><%# Eval("TenLaptop") %></div>
                            <div class="text-secondary small mb-2"><%# Eval("Hang") %> • <%# Eval("CPU") %> • <%# Eval("RAM") %></div>
                            <div class="d-flex align-items-center justify-content-between">
                                <div>
                                    <div class="app-price"><%# string.Format("{0:N0}đ", Eval("Gia")) %></div>
                                    <small class="text-warning app-outstock-note">Đã hết hàng</small>
                                </div>
                                <a class='<%# (Convert.ToInt32(Eval("SoLuongTon")) > 0) ? "btn btn-sm btn-outline-light" : "btn btn-sm btn-outline-light disabled" %>' href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>Xem</a>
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
            SelectCommand="SELECT TOP 8 MaLaptop, TenLaptop, Hang, CPU, RAM, Gia, ImageUrl, SoLuongTon FROM Laptop WHERE TrangThai = 1 ORDER BY NgayTao DESC" />
    </div>
</asp:Content>
