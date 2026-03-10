<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="SanPham.aspx.cs" Inherits="WebBanLaptop.SanPham" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .filter-chip { cursor: pointer; transition: all .15s ease; }
        .filter-chip:hover { transform: translateY(-1px); }
        .load-more-btn { 
            display: inline-flex; 
            align-items: center; 
            gap: 8px; 
            padding: 12px 28px; 
            border-radius: 999px; 
            font-weight: 600;
            background: linear-gradient(135deg, rgba(34,211,238,.12), rgba(59,130,246,.12));
            border: 1px solid rgba(34,211,238,.25);
            color: rgba(234,242,255,.92);
            transition: all .2s ease;
        }
        .load-more-btn:hover { 
            background: linear-gradient(135deg, rgba(34,211,238,.2), rgba(59,130,246,.2));
            border-color: rgba(34,211,238,.4);
            color: #fff;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(59,130,246,.2);
        }
        .filter-section { margin-bottom: 16px; }
        .filter-title { font-weight: 600; margin-bottom: 10px; font-size: .9rem; }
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
        .app-card--soldout .app-badge--soldout { display: inline-block; }
        .app-outstock-note { display: none; font-size: .8rem; }
        .app-card--soldout .app-outstock-note { display: block; }
        .app-card--soldout .btn-outline-light.disabled { opacity: .4; pointer-events: none; }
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

                    <div class="filter-section">
                        <div class="filter-title">Hãng sản xuất</div>
                        <div class="d-flex flex-wrap gap-2">
                            <a class='<%= GetBrandChipClass("Dell") %>' href='<%= BuildToggleBrandUrl("Dell") %>'>Dell</a>
                            <a class='<%= GetBrandChipClass("HP") %>' href='<%= BuildToggleBrandUrl("HP") %>'>HP</a>
                            <a class='<%= GetBrandChipClass("ASUS") %>' href='<%= BuildToggleBrandUrl("ASUS") %>'>ASUS</a>
                            <a class='<%= GetBrandChipClass("Lenovo") %>' href='<%= BuildToggleBrandUrl("Lenovo") %>'>Lenovo</a>
                            <a class='<%= GetBrandChipClass("Acer") %>' href='<%= BuildToggleBrandUrl("Acer") %>'>Acer</a>
                        </div>
                    </div>

                    <div class="filter-section">
                        <div class="filter-title">Nhu cầu sử dụng</div>
                        <div class="d-flex flex-wrap gap-2">
                            <a class='<%= GetCategoryChipClass(1) %>' href='<%= BuildToggleCategoryUrl(1) %>'>Văn phòng</a>
                            <a class='<%= GetCategoryChipClass(2) %>' href='<%= BuildToggleCategoryUrl(2) %>'>Gaming</a>
                            <a class='<%= GetCategoryChipClass(3) %>' href='<%= BuildToggleCategoryUrl(3) %>'>Đồ họa</a>
                            <a class='<%= GetCategoryChipClass(4) %>' href='<%= BuildToggleCategoryUrl(4) %>'>Sinh viên</a>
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
                        <div class="filter-title">Hãng sản xuất</div>
                        <div class="d-flex flex-wrap gap-2 mb-3">
                            <a class='<%= GetBrandChipClass("Dell") %>' href='<%= BuildToggleBrandUrl("Dell") %>'>Dell</a>
                            <a class='<%= GetBrandChipClass("HP") %>' href='<%= BuildToggleBrandUrl("HP") %>'>HP</a>
                            <a class='<%= GetBrandChipClass("ASUS") %>' href='<%= BuildToggleBrandUrl("ASUS") %>'>ASUS</a>
                            <a class='<%= GetBrandChipClass("Lenovo") %>' href='<%= BuildToggleBrandUrl("Lenovo") %>'>Lenovo</a>
                            <a class='<%= GetBrandChipClass("Acer") %>' href='<%= BuildToggleBrandUrl("Acer") %>'>Acer</a>
                        </div>

                        <div class="filter-title">Nhu cầu sử dụng</div>
                        <div class="d-flex flex-wrap gap-2 mb-3">
                            <a class='<%= GetCategoryChipClass(1) %>' href='<%= BuildToggleCategoryUrl(1) %>'>Văn phòng</a>
                            <a class='<%= GetCategoryChipClass(2) %>' href='<%= BuildToggleCategoryUrl(2) %>'>Gaming</a>
                            <a class='<%= GetCategoryChipClass(3) %>' href='<%= BuildToggleCategoryUrl(3) %>'>Đồ họa</a>
                            <a class='<%= GetCategoryChipClass(4) %>' href='<%= BuildToggleCategoryUrl(4) %>'>Sinh viên</a>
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
            <asp:UpdatePanel ID="upProducts" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
            <asp:ListView ID="lvLaptop" runat="server" DataSourceID="sdsLaptopList" OnDataBound="lvLaptop_DataBound">
                <LayoutTemplate>
                    <div class="row g-3">
                        <asp:PlaceHolder ID="itemPlaceholder" runat="server" />
                    </div>
                </LayoutTemplate>
                <ItemTemplate>
                    <div class="col-12 col-md-6 col-xl-4">
                    <div class='<%# "app-card app-card--hover h-100" + (Convert.ToInt32(Eval("SoLuongTon")) > 0 ? string.Empty : " app-card--soldout") %>'>
                        <a class="text-decoration-none position-relative" href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>
                            <img class="app-product-img w-100" alt="Laptop" src='<%# string.IsNullOrEmpty(Convert.ToString(Eval("ImageUrl"))) ? "Images/laptop-default.svg" : ("Images/" + Convert.ToString(Eval("ImageUrl"))) %>' />
                            <span class="app-badge--soldout">Hết hàng</span>
                        </a>
                        <div class="p-3">
                            <div class="d-flex align-items-start justify-content-between gap-2">
                                <div class="fw-semibold text-truncate" title='<%# Eval("TenLaptop") %>'><%# Eval("TenLaptop") %></div>
                                <span class="app-chip app-chip--truncate" title='<%# Eval("TenLoai") %>'><%# Eval("TenLoai") %></span>
                            </div>
                            <div class="text-secondary small mb-2"><%# Eval("Hang") %> • <%# Eval("CPU") %> • <%# Eval("RAM") %></div>
                            <div class="d-flex align-items-center justify-content-between">
                                <div class="app-price"><%# string.Format("{0:N0}đ", Eval("Gia")) %></div>
                                <small class="text-warning app-outstock-note">Đã hết hàng</small>
                                <a class='<%# (Convert.ToInt32(Eval("SoLuongTon")) > 0) ? "btn btn-sm btn-outline-light" : "btn btn-sm btn-outline-light disabled" %>' href='<%# "ChiTietSanPham.aspx?MaLaptop=" + Eval("MaLaptop") %>'>Xem</a>
                            </div>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
                <EmptyDataTemplate>
                    <div class="app-card p-3">Không tìm thấy sản phẩm phù hợp.</div>
                </EmptyDataTemplate>
            </asp:ListView>

            <div class="text-center mt-4">
                <asp:DataPager ID="dpLaptop" runat="server" PagedControlID="lvLaptop" PageSize="9" RenderOuterTable="false" OnPreRender="dpLaptop_PreRender">
                    <Fields>
                        <asp:TemplatePagerField OnPagerCommand="dpLaptop_PagerCommand">
                            <PagerTemplate>
                                <asp:LinkButton ID="btnLoadMore" runat="server" CssClass="load-more-btn" CausesValidation="false" CommandName="LoadMore">
                                    <span>Xem thêm sản phẩm</span>
                                    <span style="font-size:.85em;">↓</span>
                                </asp:LinkButton>
                            </PagerTemplate>
                        </asp:TemplatePagerField>
                    </Fields>
                </asp:DataPager>
            </div>

            <asp:SqlDataSource ID="sdsLaptopList" runat="server" OnSelecting="sdsLaptopList_Selecting"
                ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
                SelectCommand="SELECT l.MaLaptop, l.TenLaptop, l.Hang, l.CPU, l.RAM, l.Gia, l.ImageUrl, l.SoLuongTon, c.TenLoai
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
            </ContentTemplate>
            </asp:UpdatePanel>
        </div>
    </div>
</asp:Content>
