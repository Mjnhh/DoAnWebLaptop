<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="WebBanLaptop.DangNhap" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .auth-wrapper {
            min-height: 70vh;
            padding: 48px 32px;
        }
        .auth-panel {
            background: linear-gradient(135deg, rgba(34,211,238,.15), rgba(59,130,246,.12));
            border: 1px solid rgba(255,255,255,.08);
            border-radius: 20px;
        }
        .auth-form {
            border-radius: 20px;
            border: 1px solid rgba(34,211,238,.12);
            background: rgba(7,12,24,.55);
            box-shadow: 0 20px 50px rgba(0,0,0,.32);
            backdrop-filter: blur(18px);
        }
        .auth-visual {
            border-radius: 24px;
            overflow: hidden;
            position: relative;
            min-height: 320px;
            background: radial-gradient(circle at top, rgba(34,211,238,.4), transparent 55%),
                        linear-gradient(160deg, #0f172a, #010409);
        }
        .auth-visual img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            opacity: .4;
        }
        .auth-visual__content {
            position: absolute;
            inset: 0;
            padding: 32px;
            display: flex;
            flex-direction: column;
            justify-content: flex-end;
            color: #fff;
            background: linear-gradient(180deg, rgba(2,6,23,0) 0%, rgba(2,6,23,.85) 80%);
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="auth-wrapper py-5">
        <div class="row g-4 align-items-center">
            <div class="col-12 col-lg-6">
                <div class="auth-panel h-100 p-0">
                    <div class="auth-visual">
                        <img src="Images/auth-hero.jpg" alt="TMTStore" />
                        <div class="auth-visual__content">
                            <h2 class="fw-bold mb-2" style="font-size:2rem;">Chào mừng trở lại</h2>
                            <p class="text-secondary mb-0">Luôn đồng hành cùng bạn trong mỗi đơn hàng.</p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-12 col-lg-6">
                <div class="auth-form p-4 p-lg-5">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <div>
                            <h3 class="mb-1">Đăng nhập</h3>
                            <p class="text-secondary mb-0">Nhập thông tin tài khoản của bạn</p>
                        </div>
                        <a href="DangKy.aspx" class="btn btn-sm btn-outline-light">Đăng ký</a>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" Style="display:none;" />
                    <asp:ValidationSummary ID="vs1" runat="server" CssClass="d-none" DisplayMode="BulletList" />

                    <div class="mb-3">
                        <label class="form-label">Tên đăng nhập</label>
                        <asp:TextBox ID="txtTenDN" runat="server" CssClass="form-control bg-transparent text-white" />
                        <asp:RequiredFieldValidator ID="rfvTenDN" runat="server" ControlToValidate="txtTenDN" ErrorMessage="Vui lòng nhập tên đăng nhập." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <label class="form-label mb-0">Mật khẩu</label>
                            <a href="QuenMatKhau.aspx" class="text-secondary small text-decoration-none">Quên mật khẩu?</a>
                        </div>
                        <asp:TextBox ID="txtMatKhau" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                        <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau" ErrorMessage="Vui lòng nhập mật khẩu." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" value="1" id="chkRemember" name="chkRemember" />
                            <label class="form-check-label text-secondary" for="chkRemember">Ghi nhớ đăng nhập</label>
                        </div>
                        <span class="text-secondary small">Hỗ trợ 24/7: 0900 000 000</span>
                    </div>
                    <div class="d-grid gap-2">
                        <asp:Button ID="btnLogin" runat="server" CssClass="btn btn-primary btn-lg" Text="Đăng nhập" OnClick="btnLogin_Click" />
                    </div>
                    <div class="text-center mt-4 text-secondary small">
                        Chưa có tài khoản? <a href="DangKy.aspx" class="fw-semibold text-decoration-none">Đăng ký ngay</a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Notification Modal -->
    <div class="modal fade" id="modalNotif" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;">
                <div class="modal-body text-center py-4">
                    <div id="notifIcon" style="font-size:2.5rem;margin-bottom:12px;">⚠️</div>
                    <div id="notifTitle" style="font-weight:700;margin-bottom:6px;">Thông báo</div>
                    <div id="notifMsg" style="font-size:.875rem;color:rgba(255,255,255,.65);"></div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);justify-content:center;">
                    <button type="button" class="btn btn-primary btn-sm" data-bs-dismiss="modal">Đóng</button>
                </div>
            </div>
        </div>
    </div>

    <script src="Scripts/bootstrap.bundle.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            var messages = [];

            var vs = document.querySelector('.d-none[id$="vs1"]');
            if (vs) {
                var items = vs.querySelectorAll('li');
                items.forEach(function (li) {
                    var text = li.textContent.trim();
                    if (text) messages.push(text);
                });
            }

            var lbl = document.getElementById('<%= lblMessage.ClientID %>');
            if (lbl) {
                var text = lbl.textContent ? lbl.textContent.trim() : '';
                if (text) messages.push(text);
            }

            if (messages.length > 0) {
                var msgEl = document.getElementById('notifMsg');
                if (msgEl) {
                    msgEl.textContent = messages.join('\n');
                    var modal = document.getElementById('modalNotif');
                    if (modal && window.bootstrap) {
                        new bootstrap.Modal(modal).show();
                    }
                }
            }
        });
    </script>
</asp:Content>
