<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="QuenMatKhau.aspx.cs" Inherits="WebBanLaptop.QuenMatKhau" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .auth-wrapper { min-height: 70vh; padding: 48px 32px; }
        .auth-form {
            border-radius: 20px;
            border: 1px solid rgba(34,211,238,.12);
            background: rgba(7,12,24,.55);
            box-shadow: 0 20px 50px rgba(0,0,0,.32);
            backdrop-filter: blur(18px);
        }
        .otp-input {
            font-size: 1.5rem;
            font-weight: 700;
            letter-spacing: 8px;
            text-align: center;
        }
        .step-badge {
            display: inline-flex; align-items: center; justify-content: center;
            width: 28px; height: 28px; border-radius: 50%;
            background: rgba(34,211,238,.2); color: #22d3ee;
            font-size: .8rem; font-weight: 700; margin-right: 8px;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="auth-wrapper py-5">
        <div class="row justify-content-center">
            <div class="col-12 col-md-8 col-lg-5">
                <div class="auth-form p-4 p-lg-5">

                    <!-- Step 1: Enter username -->
                    <asp:Panel ID="pnlStep1" runat="server">
                        <div class="mb-4">
                            <h3 class="mb-1">&#x51;u&#x1EF3;n m&#x1EAD;t kh&#x1EA9;u</h3>
                            <p class="text-secondary mb-0">Nh&#x1EAD;p t&#xEA;n &#x111;&#x103;ng nh&#x1EAD;p &#x111;&#x1EC3; nh&#x1EAD;n m&#xE3; OTP qua email</p>
                        </div>
                        <asp:ValidationSummary ID="vs1" runat="server" CssClass="d-none" DisplayMode="BulletList" ValidationGroup="Step1" />
                        <div class="mb-3">
                            <label class="form-label">T&#xEA;n &#x111;&#x103;ng nh&#x1EAD;p</label>
                            <asp:TextBox ID="txtTenDN" runat="server" CssClass="form-control bg-transparent text-white" />
                            <asp:RequiredFieldValidator ID="rfvTenDN" runat="server" ControlToValidate="txtTenDN"
                                ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p t&#xEA;n &#x111;&#x103;ng nh&#x1EAD;p." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Step1" />
                        </div>
                        <div class="d-grid mt-4">
                            <asp:Button ID="btnSendOTP" runat="server" CssClass="btn btn-primary btn-lg"
                                Text="G&#x1EED;i m&#xE3; x&#xE1;c nh&#x1EAD;n" OnClick="btnSendOTP_Click" ValidationGroup="Step1" />
                        </div>
                    </asp:Panel>

                    <!-- Step 2: Enter OTP + new password -->
                    <asp:Panel ID="pnlStep2" runat="server" Visible="false">
                        <div class="mb-4">
                            <h3 class="mb-1">X&#xE1;c nh&#x1EAD;n OTP</h3>
                            <p class="text-secondary mb-0">M&#xE3; OTP &#x111;&#xE3; &#x111;&#x01B0;&#x1EE3;c g&#x1EED;i &#x111;&#x1EBF;n <strong><asp:Label ID="lblMaskedEmail" runat="server" /></strong></p>
                        </div>
                        <asp:ValidationSummary ID="vs2" runat="server" CssClass="d-none" DisplayMode="BulletList" ValidationGroup="Step2" />
                        <div class="mb-3">
                            <label class="form-label">M&#xE3; OTP (6 s&#x1ED1;)</label>
                            <asp:TextBox ID="txtOTP" runat="server" CssClass="form-control bg-transparent text-white otp-input" MaxLength="6" />
                            <asp:RequiredFieldValidator ID="rfvOTP" runat="server" ControlToValidate="txtOTP"
                                ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p m&#xE3; OTP." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Step2" />
                        </div>
                        <div class="mb-3">
                            <label class="form-label">M&#x1EAD;t kh&#x1EA9;u m&#x1EDB;i</label>
                            <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                            <asp:RequiredFieldValidator ID="rfvNewPwd" runat="server" ControlToValidate="txtNewPassword"
                                ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p m&#x1EAD;t kh&#x1EA9;u m&#x1EDB;i." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Step2" />
                        </div>
                        <div class="mb-3">
                            <label class="form-label">X&#xE1;c nh&#x1EAD;n m&#x1EAD;t kh&#x1EA9;u</label>
                            <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                            <asp:RequiredFieldValidator ID="rfvConfirmPwd" runat="server" ControlToValidate="txtConfirmPassword"
                                ErrorMessage="Vui l&#xF2;ng x&#xE1;c nh&#x1EAD;n m&#x1EAD;t kh&#x1EA9;u." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Step2" />
                            <asp:CompareValidator ID="cvPassword" runat="server" ControlToValidate="txtConfirmPassword" ControlToCompare="txtNewPassword"
                                ErrorMessage="M&#x1EAD;t kh&#x1EA9;u x&#xE1;c nh&#x1EAD;n kh&#xF4;ng kh&#x1EDB;p." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Step2" />
                        </div>
                        <div class="d-grid mt-4">
                            <asp:Button ID="btnResetPassword" runat="server" CssClass="btn btn-primary btn-lg"
                                Text="&#x110;&#x1EB7;t l&#x1EA1;i m&#x1EAD;t kh&#x1EA9;u" OnClick="btnResetPassword_Click" ValidationGroup="Step2" />
                        </div>
                        <div class="text-center mt-3">
                            <asp:LinkButton ID="btnBackStep1" runat="server" CssClass="text-secondary small text-decoration-none"
                                OnClick="btnBackStep1_Click" CausesValidation="false">&#x2190; Nh&#x1EAD;p l&#x1EA1;i t&#xEA;n &#x111;&#x103;ng nh&#x1EAD;p</asp:LinkButton>
                        </div>
                    </asp:Panel>

                    <!-- Step 3: Success -->
                    <asp:Panel ID="pnlSuccess" runat="server" Visible="false">
                        <div class="text-center py-3">
                            <div style="font-size:3rem;margin-bottom:12px;">&#x2705;</div>
                            <div class="fw-semibold mb-2" style="font-size:1.1rem;">&#x110;&#x1EB7;t l&#x1EA1;i th&#xE0;nh c&#xF4;ng!</div>
                            <p class="text-secondary">M&#x1EAD;t kh&#x1EA9;u c&#x1EE7;a b&#x1EA1;n &#x111;&#xE3; &#x111;&#x01B0;&#x1EE3;c c&#x1EAD;p nh&#x1EAD;t. H&#xE3;y &#x111;&#x103;ng nh&#x1EAD;p l&#x1EA1;i.</p>
                            <a href="DangNhap.aspx" class="btn btn-primary">&#x110;&#x103;ng nh&#x1EAD;p ngay</a>
                        </div>
                    </asp:Panel>

                    <asp:Label ID="lblError" runat="server" CssClass="alert alert-danger d-block mt-3"
                        EnableViewState="false" Visible="false" />

                    <div class="text-center mt-4 text-secondary small">
                        Nh&#x1EDB; m&#x1EAD;t kh&#x1EA9;u r&#x1ED3;i? <a href="DangNhap.aspx" class="fw-semibold text-decoration-none">&#x110;&#x103;ng nh&#x1EAD;p</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
