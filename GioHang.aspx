<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="GioHang.aspx.cs" Inherits="WebBanLaptop.GioHang" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .cart-title { letter-spacing: .2px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-end justify-content-between mb-3">
        <div>
            <h3 class="cart-title mb-0">Giỏ hàng</h3>
            <div class="text-secondary small">Xem lại sản phẩm trước khi đặt hàng.</div>
        </div>
        <a class="btn btn-outline-light btn-sm" href="SanPham.aspx">Tiếp tục mua sắm</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
        <div class="app-surface p-4">
            <div class="mb-3">Giỏ hàng của bạn đang trống.</div>
            <a class="btn btn-primary" href="SanPham.aspx">Mua sắm ngay</a>
        </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phCart" runat="server" Visible="false">
        <div class="row g-3">
            <div class="col-12 col-lg-8">
                <div class="app-card">
                    <div class="p-0">
                        <asp:GridView ID="gvCart" runat="server" AutoGenerateColumns="false"
                            DataKeyNames="ProductId" OnRowCommand="gvCart_RowCommand"
                            CssClass="table table-striped table-hover mb-0">
                            <Columns>
                                <asp:TemplateField HeaderText="Sản phẩm">
                                    <ItemTemplate>
                                        <div class="fw-semibold"><%# Eval("ProductName") %></div>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:BoundField DataField="UnitPrice" HeaderText="Đơn giá" DataFormatString="{0:N0}đ" HtmlEncode="false" />

                                <asp:TemplateField HeaderText="Số lượng">
                                    <ItemStyle Width="130px" />
                                    <ItemTemplate>
                                        <asp:TextBox ID="txtQty" runat="server" CssClass="form-control form-control-sm bg-transparent text-white" Text='<%# Eval("Quantity") %>' />
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:BoundField DataField="SubTotal" HeaderText="Thành tiền" DataFormatString="{0:N0}đ" HtmlEncode="false" />

                                <asp:TemplateField>
                                    <ItemStyle Width="200px" />
                                    <ItemTemplate>
                                        <div class="d-flex gap-2 justify-content-end">
                                            <asp:LinkButton ID="btnUpdate" runat="server" CssClass="btn btn-sm btn-outline-primary"
                                                CommandName="UpdateItem" CommandArgument="<%# Container.DataItemIndex %>" CausesValidation="false">Cập nhật</asp:LinkButton>
                                            <asp:LinkButton ID="btnRemove" runat="server" CssClass="btn btn-sm btn-outline-danger"
                                                CommandName="RemoveItem" CommandArgument="<%# Container.DataItemIndex %>" CausesValidation="false"
                                                OnClientClick="return showConfirmModal('Xóa sản phẩm này khỏi giỏ hàng?', this);">Xóa</asp:LinkButton>
                                        </div>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>

            <div class="col-12 col-lg-4">
                <div class="app-card">
                    <div class="p-3">
                        <div class="fw-semibold mb-2">Tóm tắt</div>
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-secondary">Tổng số lượng</span>
                            <span class="fw-semibold"><asp:Label ID="lblTotalQty" runat="server" Text="0" /></span>
                        </div>
                        <div class="d-flex justify-content-between mb-3">
                            <span class="text-secondary">Tổng tiền</span>
                            <span class="app-price"><asp:Label ID="lblTotalAmount" runat="server" Text="0" /></span>
                        </div>
                        <div class="d-grid gap-2">
                            <a class="btn btn-primary" href="DatHang.aspx">Tiến hành đặt hàng</a>
                            <asp:LinkButton ID="btnClearCart" runat="server" CssClass="btn btn-outline-danger" CausesValidation="false"
                                OnClick="btnClearCart_Click" OnClientClick="return showConfirmModal('Xóa toàn bộ giỏ hàng?', this);">Xóa giỏ hàng</asp:LinkButton>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </asp:PlaceHolder>

    <!-- Confirm Modal -->
    <div class="modal fade" id="modalConfirm" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;box-shadow:0 24px 60px rgba(0,0,0,.5);">
                <div class="modal-body text-center py-4 px-4">
                    <div style="font-size:2.5rem;margin-bottom:12px;">⚠️</div>
                    <div id="confirmModalMessage" style="font-size:.95rem;color:rgba(255,255,255,.85);"></div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);padding:14px 24px;justify-content:center;gap:8px;">
                    <button type="button" class="btn btn-outline-secondary btn-sm px-4" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" class="btn btn-danger btn-sm px-4" onclick="confirmModalOk()">Xác nhận</button>
                </div>
            </div>
        </div>
    </div>
    <script>
        var _confirmSender = null;
        function showConfirmModal(message, sender) {
            _confirmSender = sender;
            document.getElementById('confirmModalMessage').textContent = message;
            new bootstrap.Modal(document.getElementById('modalConfirm')).show();
            return false;
        }
        function confirmModalOk() {
            bootstrap.Modal.getInstance(document.getElementById('modalConfirm')).hide();
            if (_confirmSender) {
                var btn = _confirmSender;
                _confirmSender = null;
                btn.onclick = null;
                setTimeout(function () { btn.click(); }, 200);
            }
        }
    </script>
</asp:Content>
