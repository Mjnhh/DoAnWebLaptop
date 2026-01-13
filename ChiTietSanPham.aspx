<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="ChiTietSanPham.aspx.cs" Inherits="WebBanLaptop.ChiTietSanPham" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a class="text-decoration-none" href="Default.aspx">Trang chủ</a></li>
            <li class="breadcrumb-item"><a class="text-decoration-none" href="SanPham.aspx">Sản phẩm</a></li>
            <li class="breadcrumb-item active" aria-current="page">Chi tiết</li>
        </ol>
    </nav>

    <asp:FormView ID="fvLaptop" runat="server" DataSourceID="sdsLaptopDetail" DataKeyNames="MaLaptop" OnItemCommand="fvLaptop_ItemCommand">
        <ItemTemplate>
            <div class="row g-4">
                <div class="col-12 col-lg-6">
                    <div class="app-surface p-3">
                        <img class="img-fluid rounded-3" style="width:100%; height:360px; object-fit:cover;" alt="Laptop" src='<%# string.IsNullOrEmpty(Convert.ToString(Eval("ImageUrl"))) ? "Images/laptop-default.svg" : ("Images/" + Convert.ToString(Eval("ImageUrl"))) %>' />
                        <div class="row g-2 mt-2">
                            <div class="col-3"><div class="ratio ratio-1x1 app-card rounded-3"></div></div>
                            <div class="col-3"><div class="ratio ratio-1x1 app-card rounded-3"></div></div>
                            <div class="col-3"><div class="ratio ratio-1x1 app-card rounded-3"></div></div>
                            <div class="col-3"><div class="ratio ratio-1x1 app-card rounded-3"></div></div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-lg-6">
                    <div class="app-surface p-4 h-100">
                        <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                            <span class='<%# (Convert.ToInt32(Eval("SoLuongTon")) > 0) ? "app-chip app-chip--active" : "app-chip" %>'><%# (Convert.ToInt32(Eval("SoLuongTon")) > 0) ? "Còn hàng" : "Hết hàng" %></span>
                            <span class="app-chip">Bảo hành <%# Eval("BaoHanhThang") %> tháng</span>
                            <span class="app-chip"><%# Eval("Hang") %></span>
                        </div>

                        <h1 class="h4 fw-bold mb-2"><%# Eval("TenLaptop") %></h1>
                        <div class="text-secondary mb-3">
                            <%# Eval("CPU") %> • <%# Eval("RAM") %> • <%# Eval("SSD") %> • <%# Eval("GPU") %>
                        </div>

                        <div class="d-flex align-items-end gap-3 mb-3">
                            <div class="h3 mb-0 app-price"><%# string.Format("{0:N0}đ", Eval("Gia")) %></div>
                        </div>

                        <div class="d-grid gap-2 d-md-flex">
                            <asp:LinkButton ID="btnAddToCart" runat="server" CssClass="btn btn-primary btn-lg"
                                CommandName="AddToCart"
                                CommandArgument='<%# Eval("MaLaptop") + "|" + Eval("TenLaptop") + "|" + Eval("Gia") %>'
                                CausesValidation="false">Thêm vào giỏ</asp:LinkButton>
                            <asp:LinkButton ID="btnBuyNow" runat="server" CssClass="btn btn-outline-light btn-lg"
                                CommandName="BuyNow"
                                CommandArgument='<%# Eval("MaLaptop") + "|" + Eval("TenLaptop") + "|" + Eval("Gia") %>'
                                CausesValidation="false">Mua ngay</asp:LinkButton>
                        </div>

                        <hr class="my-4" />

                        <div class="row g-3">
                            <div class="col-12 col-md-6">
                                <div class="app-card p-3 h-100">
                                    <div class="fw-semibold">Cam kết chính hãng</div>
                                    <div class="text-secondary small">Tem/serial rõ ràng, hóa đơn đầy đủ.</div>
                                </div>
                            </div>
                            <div class="col-12 col-md-6">
                                <div class="app-card p-3 h-100">
                                    <div class="fw-semibold">Hỗ trợ kỹ thuật</div>
                                    <div class="text-secondary small">Cài đặt + tối ưu máy khi nhận hàng.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="mt-4 app-surface p-4">
                <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-3">
                    <h2 class="h5 fw-bold mb-0">Thông số kỹ thuật</h2>
                </div>
                <div class="table-responsive">
                    <table class="table table-sm align-middle">
                        <tbody>
                            <tr>
                                <td class="text-secondary" style="width:220px;">CPU</td>
                                <td><%# Eval("CPU") %></td>
                            </tr>
                            <tr>
                                <td class="text-secondary">RAM</td>
                                <td><%# Eval("RAM") %></td>
                            </tr>
                            <tr>
                                <td class="text-secondary">Ổ cứng</td>
                                <td><%# Eval("SSD") %></td>
                            </tr>
                            <tr>
                                <td class="text-secondary">GPU</td>
                                <td><%# Eval("GPU") %></td>
                            </tr>
                            <tr>
                                <td class="text-secondary">Màn hình</td>
                                <td><%# Eval("ManHinh") %></td>
                            </tr>
                            <tr>
                                <td class="text-secondary">Bảo hành</td>
                                <td><%# Eval("BaoHanhThang") %> tháng</td>
                            </tr>
                            <tr>
                                <td class="text-secondary">Mô tả</td>
                                <td><%# Eval("MoTa") %></td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </ItemTemplate>
        <EmptyDataTemplate>
            <div class="alert alert-warning border-0 shadow-sm">Không tìm thấy sản phẩm.</div>
        </EmptyDataTemplate>
    </asp:FormView>

    <asp:SqlDataSource ID="sdsLaptopDetail" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT MaLaptop, TenLaptop, Hang, CPU, RAM, SSD, GPU, ManHinh, BaoHanhThang, Gia, SoLuongTon, ImageUrl, MoTa
                      FROM Laptop
                      WHERE TrangThai = 1 AND MaLaptop = @MaLaptop">
        <SelectParameters>
            <asp:QueryStringParameter Name="MaLaptop" QueryStringField="MaLaptop" Type="Int32" DefaultValue="0" />
        </SelectParameters>
    </asp:SqlDataSource>
</asp:Content>
