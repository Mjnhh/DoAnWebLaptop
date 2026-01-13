<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="SanPham.aspx.cs" Inherits="WebBanLaptop.SanPham" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .filter-chip { cursor: pointer; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-3">
        <div>
            <h1 class="h4 fw-bold mb-1">Danh sách laptop</h1>
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item"><a class="text-decoration-none" href="Default.aspx">Trang chủ</a></li>
                    <li class="breadcrumb-item active" aria-current="page">Sản phẩm</li>
                </ol>
            </nav>
        </div>
        <div class="d-flex align-items-center gap-2">
            <div class="dropdown">
                <button class="btn btn-outline-light btn-sm dropdown-toggle" type="button" data-bs-toggle="dropdown" aria-expanded="false">Sắp xếp</button>
                <ul class="dropdown-menu dropdown-menu-end">
                    <li><a class="dropdown-item" href='<%= BuildSortUrl("new") %>'>Mới nhất</a></li>
                    <li><a class="dropdown-item" href='<%= BuildSortUrl("price_asc") %>'>Giá tăng dần</a></li>
                    <li><a class="dropdown-item" href='<%= BuildSortUrl("price_desc") %>'>Giá giảm dần</a></li>
                    <li><hr class="dropdown-divider" /></li>
                    <li><a class="dropdown-item" href='<%= BuildSortUrl(string.Empty) %>'>Mặc định</a></li>
                </ul>
            </div>
            <button class="btn btn-primary btn-sm d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#filters" aria-controls="filters">Bộ lọc</button>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-12 col-lg-3">
            <div class="d-none d-lg-block">
                <div class="app-surface p-3">
                    <div class="fw-semibold mb-2">Bộ lọc</div>
                    <div class="small text-secondary mb-3">Chọn tiêu chí phù hợp</div>

                    <div class="mb-3">
                        <div class="fw-semibold mb-2">Hãng</div>
                        <div class="d-flex flex-wrap gap-2">
                            <a class='<%= GetBrandChipClass("Dell") %>' href='<%= BuildBrowseUrl("Dell", null, null, null) %>'>Dell</a>
                            <a class='<%= GetBrandChipClass("HP") %>' href='<%= BuildBrowseUrl("HP", null, null, null) %>'>HP</a>
                            <a class='<%= GetBrandChipClass("ASUS") %>' href='<%= BuildBrowseUrl("ASUS", null, null, null) %>'>ASUS</a>
                            <a class='<%= GetBrandChipClass("Lenovo") %>' href='<%= BuildBrowseUrl("Lenovo", null, null, null) %>'>Lenovo</a>
                            <a class='<%= GetBrandChipClass("Acer") %>' href='<%= BuildBrowseUrl("Acer", null, null, null) %>'>Acer</a>
                        </div>
                    </div>

                    <div class="mb-3">
                        <div class="fw-semibold mb-2">Nhu cầu</div>
                        <div class="d-flex flex-wrap gap-2">
                            <a class='<%= GetCategoryChipClass(1) %>' href='<%= BuildBrowseUrl(null, 1, null, null) %>'>Văn phòng</a>
                            <a class='<%= GetCategoryChipClass(2) %>' href='<%= BuildBrowseUrl(null, 2, null, null) %>'>Gaming</a>
                            <a class='<%= GetCategoryChipClass(3) %>' href='<%= BuildBrowseUrl(null, 3, null, null) %>'>Đồ họa</a>
                            <a class='<%= GetCategoryChipClass(4) %>' href='<%= BuildBrowseUrl(null, 4, null, null) %>'>Sinh viên</a>
                        </div>
                    </div>

                    <div class="mb-3">
                        <div class="fw-semibold mb-2">Khoảng giá</div>
                        <div class="input-group input-group-sm mb-2">
                            <span class="input-group-text">Từ</span>
                            <asp:TextBox ID="txtMinPrice" runat="server" CssClass="form-control bg-transparent text-white" placeholder="10.000.000" />
                        </div>
                        <div class="input-group input-group-sm">
                            <span class="input-group-text">Đến</span>
                            <asp:TextBox ID="txtMaxPrice" runat="server" CssClass="form-control bg-transparent text-white" placeholder="30.000.000" />
                        </div>
                    </div>

                    <asp:LinkButton ID="btnApplyFilters" runat="server" CssClass="btn btn-primary w-100" CausesValidation="false" OnClick="btnApplyFilters_Click">Áp dụng</asp:LinkButton>
                    <div class="mt-2">
                        <a class="btn btn-outline-light btn-sm w-100" href='<%= BuildBrowseUrl(string.Empty, 0, 0, 0) %>'>Xóa lọc</a>
                    </div>
                </div>
            </div>

            <div class="offcanvas offcanvas-start" tabindex="-1" id="filters" aria-labelledby="filtersLabel">
                <div class="offcanvas-header">
                    <h5 class="offcanvas-title" id="filtersLabel">Bộ lọc</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="offcanvas" aria-label="Close"></button>
                </div>
                <div class="offcanvas-body">
                    <div class="app-surface p-3">
                        <div class="fw-semibold mb-2">Hãng</div>
                        <div class="d-flex flex-wrap gap-2 mb-3">
                            <a class='<%= GetBrandChipClass("Dell") %>' href='<%= BuildBrowseUrl("Dell", null, null, null) %>'>Dell</a>
                            <a class='<%= GetBrandChipClass("HP") %>' href='<%= BuildBrowseUrl("HP", null, null, null) %>'>HP</a>
                            <a class='<%= GetBrandChipClass("ASUS") %>' href='<%= BuildBrowseUrl("ASUS", null, null, null) %>'>ASUS</a>
                            <a class='<%= GetBrandChipClass("Lenovo") %>' href='<%= BuildBrowseUrl("Lenovo", null, null, null) %>'>Lenovo</a>
                            <a class='<%= GetBrandChipClass("Acer") %>' href='<%= BuildBrowseUrl("Acer", null, null, null) %>'>Acer</a>
                        </div>

                        <div class="fw-semibold mb-2">Nhu cầu</div>
                        <div class="d-flex flex-wrap gap-2 mb-3">
                            <a class='<%= GetCategoryChipClass(1) %>' href='<%= BuildBrowseUrl(null, 1, null, null) %>'>Văn phòng</a>
                            <a class='<%= GetCategoryChipClass(2) %>' href='<%= BuildBrowseUrl(null, 2, null, null) %>'>Gaming</a>
                            <a class='<%= GetCategoryChipClass(3) %>' href='<%= BuildBrowseUrl(null, 3, null, null) %>'>Đồ họa</a>
                            <a class='<%= GetCategoryChipClass(4) %>' href='<%= BuildBrowseUrl(null, 4, null, null) %>'>Sinh viên</a>
                        </div>

                        <div class="fw-semibold mb-2">Khoảng giá</div>
                        <div class="input-group input-group-sm mb-2">
                            <span class="input-group-text">Từ</span>
                            <asp:TextBox ID="txtMinPriceM" runat="server" CssClass="form-control bg-transparent text-white" placeholder="10.000.000" />
                        </div>
                        <div class="input-group input-group-sm mb-3">
                            <span class="input-group-text">Đến</span>
                            <asp:TextBox ID="txtMaxPriceM" runat="server" CssClass="form-control bg-transparent text-white" placeholder="30.000.000" />
                        </div>

                        <asp:LinkButton ID="btnApplyFiltersM" runat="server" CssClass="btn btn-primary w-100" CausesValidation="false" OnClick="btnApplyFilters_Click">Áp dụng</asp:LinkButton>
                        <div class="mt-2">
                            <a class="btn btn-outline-light btn-sm w-100" href='<%= BuildBrowseUrl(string.Empty, 0, 0, 0) %>'>Xóa lọc</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-12 col-lg-9">
            <asp:ListView ID="lvLaptop" runat="server" DataSourceID="sdsLaptopList">
                <LayoutTemplate>
                    <div class="row g-3">
                        <asp:PlaceHolder ID="itemPlaceholder" runat="server" />
                    </div>
                </LayoutTemplate>
                <ItemTemplate>
                    <div class="col-12 col-md-6 col-xl-4">
                        <div class="app-card app-card--hover h-100">
                            <a class="text-decoration-none" href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>
                                <img class="app-product-img w-100" alt="Laptop" src='<%# string.IsNullOrEmpty(Convert.ToString(Eval("ImageUrl"))) ? "Images/laptop-default.svg" : ("Images/" + Convert.ToString(Eval("ImageUrl"))) %>' />
                            </a>
                            <div class="p-3">
                                <div class="d-flex align-items-start justify-content-between gap-2">
                                    <div class="fw-semibold text-truncate" title='<%# Eval("TenLaptop") %>'><%# Eval("TenLaptop") %></div>
                                    <span class="app-chip"><%# Eval("TenLoai") %></span>
                                </div>
                                <div class="text-secondary small mb-2"><%# Eval("Hang") %> • <%# Eval("CPU") %> • <%# Eval("RAM") %></div>
                                <div class="d-flex align-items-center justify-content-between">
                                    <div class="app-price"><%# string.Format("{0:N0}đ", Eval("Gia")) %></div>
                                    <a class="btn btn-sm btn-outline-light" href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>Xem</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
                <EmptyDataTemplate>
                    <div class="app-card p-3">Không tìm thấy sản phẩm phù hợp.</div>
                </EmptyDataTemplate>
            </asp:ListView>

            <asp:DataPager ID="dpLaptop" runat="server" PagedControlID="lvLaptop" PageSize="9" CssClass="mt-4">
                <Fields>
                    <asp:NumericPagerField ButtonType="Link" NumericButtonCssClass="page-link" CurrentPageLabelCssClass="page-link" NextPreviousButtonCssClass="page-link" />
                </Fields>
            </asp:DataPager>

            <asp:SqlDataSource ID="sdsLaptopList" runat="server" OnSelecting="sdsLaptopList_Selecting"
                ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
                SelectCommand="SELECT l.MaLaptop, l.TenLaptop, l.Hang, l.CPU, l.RAM, l.Gia, l.ImageUrl, c.TenLoai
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
                              ORDER BY l.NgayTao DESC">
                <SelectParameters>
                    <asp:QueryStringParameter Name="q" QueryStringField="q" DefaultValue="" Type="String" />
                    <asp:QueryStringParameter Name="MaLoai" QueryStringField="MaLoai" DefaultValue="0" Type="Int32" />
                    <asp:QueryStringParameter Name="Hang" QueryStringField="Hang" DefaultValue="" Type="String" />
                    <asp:QueryStringParameter Name="Min" QueryStringField="min" DefaultValue="0" Type="Decimal" />
                    <asp:QueryStringParameter Name="Max" QueryStringField="max" DefaultValue="0" Type="Decimal" />
                </SelectParameters>
            </asp:SqlDataSource>
        </div>
    </div>
</asp:Content>
