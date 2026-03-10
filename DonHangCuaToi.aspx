<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DonHangCuaToi.aspx.cs" Inherits="WebBanLaptop.DonHangCuaToi" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .orders-title { letter-spacing: .2px; }
        .status-badge { padding: 5px 12px; border-radius: 20px; font-size: .8rem; font-weight: 600; display: inline-block; }
        .status-pending { background: rgba(234,179,8,.15); color: #EAB308; border: 1px solid rgba(234,179,8,.3); }
        .status-shipping { background: rgba(59,130,246,.15); color: #3B82F6; border: 1px solid rgba(59,130,246,.3); }
        .status-completed { background: rgba(34,197,94,.15); color: #22C55E; border: 1px solid rgba(34,197,94,.3); }
        .status-cancelled { background: rgba(239,68,68,.15); color: #EF4444; border: 1px solid rgba(239,68,68,.3); }
        .order-card { transition: all .15s ease; }
        .order-card:hover { border-color: rgba(34,211,238,.25); }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h3 fw-bold mb-1">Đơn hàng của tôi</h1>
            <div class="text-secondary">Theo dõi tình trạng các đơn hàng đã đặt</div>
        </div>
        <a class="btn btn-primary btn-sm" href="SanPham.aspx">+ Mua thêm</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" Visible="false" />

    <!-- Success Modal -->
    <div class="modal fade" id="modalSuccess" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;box-shadow:0 24px 60px rgba(0,0,0,.5);">
                <div class="modal-body text-center py-4 px-4">
                    <div style="font-size:3rem;margin-bottom:12px;">✅</div>
                    <div style="font-size:1.1rem;font-weight:700;margin-bottom:6px;">Đặt hàng thành công!</div>
                    <div style="font-size:.875rem;color:rgba(255,255,255,.65);">Cảm ơn bạn đã mua hàng. Chúng tôi sẽ xử lý đơn hàng sớm nhất.</div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);padding:14px 24px;justify-content:center;gap:8px;">
                    <a id="btnModalInvoice" href="#" target="_blank" class="btn btn-outline-info btn-sm px-3">🧾 In hoá đơn</a>
                    <button type="button" class="btn btn-primary btn-sm px-4" data-bs-dismiss="modal">Tuyệt vời!</button>
                </div>
            </div>
        </div>
    </div>

    <asp:SqlDataSource ID="sdsOrders" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT MaDH, NgayDat, CASE WHEN TrangThai IS NULL OR TrangThai IN (N'Mới', N'Đang chờ') THEN N'Chờ xử lý' ELSE TrangThai END AS TrangThai, TongTien, NguoiNhan, DienThoaiNhan, DiaChiGiao FROM DonHang WHERE MaKH=@MaKH ORDER BY NgayDat DESC">
        <SelectParameters>
            <asp:SessionParameter Name="MaKH" SessionField="MaKH" Type="Int32" />
        </SelectParameters>
    </asp:SqlDataSource>

    <asp:Repeater ID="rptOrders" runat="server" DataSourceID="sdsOrders" OnItemCommand="rptOrders_ItemCommand">
        <HeaderTemplate>
            <div class="row g-3">
        </HeaderTemplate>
        <ItemTemplate>
            <div class="col-12">
                <div class="app-card order-card p-3">
                    <div class="row align-items-center">
                        <div class="col-12 col-md-2">
                            <div class="text-secondary small">Mã đơn hàng</div>
                            <div class="fw-bold">#<%# Eval("MaDH") %></div>
                        </div>
                        <div class="col-6 col-md-2">
                            <div class="text-secondary small">Ngày đặt</div>
                            <div><%# Eval("NgayDat", "{0:dd/MM/yyyy}") %></div>
                        </div>
                        <div class="col-6 col-md-2">
                            <div class="text-secondary small">Tổng tiền</div>
                            <div class="fw-semibold app-price"><%# Eval("TongTien", "{0:N0}đ") %></div>
                        </div>
                        <div class="col-12 col-md-3">
                            <div class="text-secondary small">Giao đến</div>
                            <div class="text-truncate" title='<%# Eval("DiaChiGiao") %>'><%# Eval("NguoiNhan") %> - <%# Eval("DienThoaiNhan") %></div>
                        </div>
                        <div class="col-12 col-md-3 mt-2 mt-md-0">
                            <div class="d-flex flex-column align-items-md-end gap-2">
                                <span class='status-badge <%# GetStatusClass(Eval("TrangThai")) %>'><%# GetStatusText(Eval("TrangThai")) %></span>
                                <div class="d-flex flex-wrap gap-1 justify-content-md-end">
                                    <a href='<%# "InHoaDon.aspx?id=" + Eval("MaDH") %>' target="_blank"
                                       class="btn btn-outline-secondary btn-sm" title="Xem và tải hoá đơn PDF">🧾 Hoá đơn</a>
                                    <asp:LinkButton ID="btnRetryPayment" runat="server"
                                        CssClass="btn btn-warning btn-sm"
                                        CommandName="RetryPayment"
                                        CommandArgument='<%# Eval("MaDH") %>'
                                        Visible='<%# IsWaitingPayment(Eval("TrangThai")) %>'
                                        OnClientClick="return showConfirmModal('Chuyển đến trang thanh toán PayOS?', this);">💳 Thanh toán lại</asp:LinkButton>
                                    <asp:LinkButton ID="btnCancel" runat="server"
                                        CssClass="btn btn-outline-danger btn-sm"
                                        CommandName="CancelOrder"
                                        CommandArgument='<%# Eval("MaDH") %>'
                                        Visible='<%# CanCancel(Eval("TrangThai")) %>'
                                        OnClientClick="return showConfirmModal('Bạn có chắc muốn hủy đơn hàng này?', this);">Hủy đơn</asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </ItemTemplate>
        <FooterTemplate>
            </div>
        </FooterTemplate>
    </asp:Repeater>

    <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="app-card p-4 text-center">
        <div class="mb-3" style="font-size: 3rem;">📦</div>
        <div class="fw-semibold mb-2">Chưa có đơn hàng nào</div>
        <div class="text-secondary mb-3">Hãy khám phá các sản phẩm và đặt hàng ngay!</div>
        <a class="btn btn-primary" href="SanPham.aspx">Xem sản phẩm</a>
    </asp:Panel>

    <!-- Confirm Modal -->
    <div class="modal fade" id="modalConfirm" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;box-shadow:0 24px 60px rgba(0,0,0,.5);">
                <div class="modal-body text-center py-4 px-4">
                    <div style="font-size:2.5rem;margin-bottom:12px;">⚠️</div>
                    <div id="confirmModalMessage" style="font-size:.95rem;color:rgba(255,255,255,.85);"></div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);padding:14px 24px;justify-content:center;gap:8px;">
                    <button type="button" class="btn btn-outline-secondary btn-sm px-4" data-bs-dismiss="modal">Không</button>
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

        // Show success modal if redirected from order placement
        document.addEventListener('DOMContentLoaded', function () {
            var urlParams = new URLSearchParams(window.location.search);
            if (urlParams.get('success') === '1') {
                var maDH = urlParams.get('maDH');
                var invoiceBtn = document.getElementById('btnModalInvoice');
                if (invoiceBtn && maDH) {
                    invoiceBtn.href = 'InHoaDon.aspx?id=' + maDH;
                } else if (invoiceBtn) {
                    invoiceBtn.style.display = 'none';
                }
                new bootstrap.Modal(document.getElementById('modalSuccess')).show();
                if (history.replaceState) {
                    history.replaceState(null, null, window.location.pathname);
                }
            }
        });
    </script>
</asp:Content>
