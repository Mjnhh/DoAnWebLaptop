<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DangKy.aspx.cs" Inherits="WebBanLaptop.DangKy" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .auth-wrapper {
            min-height: 70vh;
            padding: 48px 32px;
        }
        .auth-form {
            border-radius: 20px;
            border: 1px solid rgba(34,211,238,.12);
            background: rgba(7,12,24,.55);
            box-shadow: 0 20px 50px rgba(0,0,0,.32);
            backdrop-filter: blur(18px);
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="auth-wrapper py-5">
        <div class="row justify-content-center">
            <div class="col-12 col-lg-7">
                <div class="auth-form p-4 p-lg-5">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <div>
                            <h3 class="mb-1">Đăng ký</h3>
                            <p class="text-secondary mb-0">Nhập thông tin để bắt đầu</p>
                        </div>
                        <a href="DangNhap.aspx" class="btn btn-sm btn-outline-light">Đăng nhập</a>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" Style="display:none;" />
                    <asp:ValidationSummary ID="vs1" runat="server" CssClass="d-none" DisplayMode="BulletList" />

                    <div class="row g-3">
                        <div class="col-12 col-md-6">
                            <label class="form-label">Tên đăng nhập</label>
                            <asp:TextBox ID="txtTenDN" runat="server" CssClass="form-control bg-transparent text-white" />
                            <asp:RequiredFieldValidator ID="rfvTenDN" runat="server" ControlToValidate="txtTenDN" ErrorMessage="Vui lòng nhập tên đăng nhập." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label">Họ tên</label>
                            <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control bg-transparent text-white" />
                            <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen" ErrorMessage="Vui lòng nhập họ tên." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label">Mật khẩu</label>
                            <asp:TextBox ID="txtMatKhau" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                            <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau" ErrorMessage="Vui lòng nhập mật khẩu." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label">Nhập lại mật khẩu</label>
                            <asp:TextBox ID="txtMatKhau2" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                            <asp:RequiredFieldValidator ID="rfvMatKhau2" runat="server" ControlToValidate="txtMatKhau2" ErrorMessage="Vui lòng nhập lại mật khẩu." CssClass="text-danger small" Display="Dynamic" />
                            <asp:CompareValidator ID="cvMatKhau" runat="server" ControlToValidate="txtMatKhau2" ControlToCompare="txtMatKhau" ErrorMessage="Mật khẩu nhập lại không khớp." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label">Email <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Email" />
                            <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Vui lòng nhập email." CssClass="text-danger small" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Email không hợp lệ." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label">Điện thoại (tuỳ chọn)</label>
                            <asp:TextBox ID="txtDienThoai" runat="server" CssClass="form-control bg-transparent text-white" />
                        </div>
                        <div class="col-12">
                            <label class="form-label">Địa chỉ (tuỳ chọn)</label>
                            <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control bg-transparent text-white" TextMode="MultiLine" Rows="2" />
                        </div>
                    </div>
                    <div class="d-grid mt-4">
                        <asp:Button ID="btnRegister" runat="server" CssClass="btn btn-primary btn-lg" Text="Tạo tài khoản" OnClick="btnRegister_Click" />
                    </div>
                    <div class="text-center mt-4 text-secondary small">
                        Đã có tài khoản? <a href="DangNhap.aspx" class="fw-semibold text-decoration-none">Đăng nhập ngay</a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Notification Modal -->
    <div class="modal fade" id="modalReg" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;">
                <div class="modal-body text-center py-4">
                    <div style="font-size:2.5rem;margin-bottom:12px;">ℹ️</div>
                    <div style="font-weight:700;margin-bottom:6px;">Thông báo</div>
                    <div id="regNotifMsg" style="font-size:.875rem;color:rgba(255,255,255,.65);"></div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);justify-content:center;">
                    <button type="button" class="btn btn-primary btn-sm" data-bs-dismiss="modal">Đóng</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function () {
            var messages = [];

            var vs = document.querySelector('.d-none[id$="vs1"]');
            if (vs) {
                vs.querySelectorAll('li').forEach(function (li) {
                    var text = li.textContent.trim();
                    if (text) messages.push(text);
                });
            }

            var lbl = document.getElementById('<%= lblMessage.ClientID %>');
            if (lbl) {
                var text = lbl.textContent ? lbl.textContent.trim() : '';
                if (text) messages.push(text);
            }

            if (messages.length > 0 && window.bootstrap) {
                var msgEl = document.getElementById('regNotifMsg');
                if (msgEl) {
                    msgEl.textContent = messages.join('\n');
                    new bootstrap.Modal(document.getElementById('modalReg')).show();
                }
            }
        });
    </script>
</asp:Content>
