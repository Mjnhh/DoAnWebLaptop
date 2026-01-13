<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DatHang.aspx.cs" Inherits="WebBanLaptop.DatHang" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .checkout-title { letter-spacing: .2px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb mb-0">
            <li class="breadcrumb-item"><a class="text-decoration-none" href="Default.aspx">Trang chủ</a></li>
            <li class="breadcrumb-item"><a class="text-decoration-none" href="GioHang.aspx">Giỏ hàng</a></li>
            <li class="breadcrumb-item active" aria-current="page">Đặt hàng</li>
        </ol>
    </nav>

    <div class="d-flex align-items-end justify-content-between mb-3">
        <div>
            <h3 class="checkout-title mb-0">Đặt hàng</h3>
            <div class="text-secondary small">Nhập thông tin giao hàng để hoàn tất đơn.</div>
        </div>
        <a class="btn btn-outline-light btn-sm" href="GioHang.aspx">Quay lại giỏ hàng</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <asp:PlaceHolder ID="phEmptyCart" runat="server" Visible="false">
        <div class="alert alert-warning">Giỏ hàng đang trống. Vui lòng chọn sản phẩm trước khi đặt hàng.</div>
        <a class="btn btn-primary" href="SanPham.aspx">Xem sản phẩm</a>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phCheckout" runat="server" Visible="false">
        <asp:ValidationSummary ID="vs1" runat="server" CssClass="alert alert-danger" DisplayMode="BulletList" />

        <div class="row g-3">
            <div class="col-12 col-lg-7">
                <div class="app-card">
                    <div class="p-3">
                        <div class="fw-semibold mb-2">Thông tin giao hàng</div>

                        <div class="mb-3">
                            <label class="form-label">Người nhận</label>
                            <asp:TextBox ID="txtNguoiNhan" runat="server" CssClass="form-control bg-transparent text-white" />
                            <asp:RequiredFieldValidator ID="rfvNguoiNhan" runat="server" ControlToValidate="txtNguoiNhan" ErrorMessage="Vui lòng nhập người nhận." CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Điện thoại</label>
                            <asp:TextBox ID="txtDienThoai" runat="server" CssClass="form-control bg-transparent text-white" />
                            <asp:RequiredFieldValidator ID="rfvDienThoai" runat="server" ControlToValidate="txtDienThoai" ErrorMessage="Vui lòng nhập số điện thoại." CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Địa chỉ giao hàng</label>
                            <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control bg-transparent text-white" TextMode="MultiLine" Rows="2" />
                            <asp:RequiredFieldValidator ID="rfvDiaChi" runat="server" ControlToValidate="txtDiaChi" ErrorMessage="Vui lòng nhập địa chỉ giao hàng." CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="mb-0">
                            <label class="form-label">Ghi chú (tuỳ chọn)</label>
                            <asp:TextBox ID="txtGhiChu" runat="server" CssClass="form-control bg-transparent text-white" TextMode="MultiLine" Rows="3" />
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-lg-5">
                <div class="app-card">
                    <div class="p-3">
                        <div class="fw-semibold mb-2">Tóm tắt đơn hàng</div>

                        <asp:Repeater ID="rptSummary" runat="server">
                            <HeaderTemplate>
                                <div class="d-grid gap-2">
                            </HeaderTemplate>
                            <ItemTemplate>
                                <div class="app-card p-3">
                                    <div class="d-flex justify-content-between">
                                        <div class="me-2">
                                            <div class="fw-semibold"><%# Eval("ProductName") %></div>
                                            <div class="text-secondary small">SL: <%# Eval("Quantity") %> • <%# string.Format("{0:N0}đ", Eval("UnitPrice")) %></div>
                                        </div>
                                        <div class="fw-semibold"><%# string.Format("{0:N0}đ", Eval("SubTotal")) %></div>
                                    </div>
                                </div>
                            </ItemTemplate>
                            <FooterTemplate>
                                </div>
                            </FooterTemplate>
                        </asp:Repeater>

                        <hr />
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-secondary">Tổng số lượng</span>
                            <span class="fw-semibold"><asp:Label ID="lblTotalQty" runat="server" Text="0" /></span>
                        </div>
                        <div class="d-flex justify-content-between mb-3">
                            <span class="text-secondary">Tổng tiền</span>
                            <span class="app-price"><asp:Label ID="lblTotalAmount" runat="server" Text="0" /></span>
                        </div>

                        <div class="d-grid">
                            <asp:Button ID="btnPlaceOrder" runat="server" CssClass="btn btn-primary btn-lg" Text="Đặt hàng" OnClick="btnPlaceOrder_Click" />
                        </div>
                        <div class="text-secondary small mt-2">Bằng việc đặt hàng, bạn đồng ý với các điều khoản mua bán.</div>
                    </div>
                </div>
            </div>
        </div>
    </asp:PlaceHolder>
</asp:Content>
