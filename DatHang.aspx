<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DatHang.aspx.cs" Inherits="WebBanLaptop.DatHang" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .checkout-title { letter-spacing: .2px; }
        #vsHidden { display: none !important; }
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

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" Visible="false" />

    <!-- Notification Modal -->
    <div class="modal fade" id="modalNotif" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;box-shadow:0 24px 60px rgba(0,0,0,.5);">
                <div class="modal-body text-center py-4 px-4">
                    <div id="notifIcon" style="font-size:2.6rem;margin-bottom:12px;"></div>
                    <div id="notifTitle" style="font-size:1.05rem;font-weight:700;margin-bottom:6px;"></div>
                    <div id="notifMsg" style="font-size:.875rem;color:rgba(255,255,255,.65);"></div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);padding:14px 24px;justify-content:center;">
                    <button type="button" class="btn btn-primary btn-sm px-4" data-bs-dismiss="modal">Đóng</button>
                </div>
            </div>
        </div>
    </div>

    <asp:PlaceHolder ID="phEmptyCart" runat="server" Visible="false">
        <div class="app-card p-4 text-center">
            <div style="font-size:3rem;margin-bottom:12px;">🛒</div>
            <div class="fw-semibold mb-2">Giỏ hàng trống</div>
            <div class="text-secondary mb-3">Vui lòng chọn sản phẩm trước khi đặt hàng.</div>
            <a class="btn btn-primary" href="SanPham.aspx">Xem sản phẩm</a>
        </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phCheckout" runat="server" Visible="false">
        <asp:ValidationSummary ID="vs1" runat="server" CssClass="d-none" DisplayMode="BulletList" />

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

                        <div class="mb-3">
                            <div class="fw-semibold mb-2">Phương thức thanh toán</div>
                            <div class="d-grid gap-2">
                                <label class="app-card p-3 d-flex align-items-center gap-2" style="cursor:pointer;">
                                    <asp:RadioButton ID="rbCOD" runat="server" GroupName="PaymentMethod" Checked="true" />
                                    <span>💵 Thanh toán khi nhận hàng (COD)</span>
                                </label>
                                <label class="app-card p-3 d-flex align-items-center gap-2" style="cursor:pointer;">
                                    <asp:RadioButton ID="rbVNPay" runat="server" GroupName="PaymentMethod" />
                                    <span>💳 Thanh toán online qua PayOS</span>
                                </label>
                            </div>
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

    <script>
        // Show modal helper
        function showNotif(icon, title, msg) {
            document.getElementById('notifIcon').textContent = icon;
            document.getElementById('notifTitle').textContent = title;
            document.getElementById('notifMsg').textContent = msg;
            new bootstrap.Modal(document.getElementById('modalNotif')).show();
        }

        // Intercept form validation to show errors in modal
        document.addEventListener('DOMContentLoaded', function () {
            var vs = document.querySelector('.d-none[id$="vs1"]');
            if (vs) {
                var items = vs.querySelectorAll('li');
                if (items.length > 0) {
                    var msgs = Array.from(items).map(function(li){ return li.textContent.trim(); }).filter(Boolean);
                    showNotif('⚠️', 'Vui lòng kiểm tra lại', msgs.join('\n'));
                }
            }
        });
    </script>
</asp:Content>
