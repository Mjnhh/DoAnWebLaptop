<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WebBanLaptop.Admin.Login" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Đăng nhập Admin — TMTStore</title>
    <link href="../Content/bootstrap.min.css" rel="stylesheet" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700&display=swap" rel="stylesheet" />
    <link href="../Content/theme.css" rel="stylesheet" />
    <link href="../Content/admin-theme.css" rel="stylesheet" />
    <style>
        .login-wrap { min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 24px; }
        .login-card { width: 100%; max-width: 420px; background: #0d1117; border: 1px solid rgba(255,255,255,.09); border-radius: 18px; padding: 36px; box-shadow: 0 32px 64px rgba(0,0,0,.5); }
        .login-logo-icon { width: 48px; height: 48px; border-radius: 14px; background: linear-gradient(135deg,#22d3ee,#3b82f6); display: inline-flex; align-items: center; justify-content: center; font-size: 1.3rem; font-weight: 800; color: #0d1117; margin-bottom: 20px; }
    </style>
</head>
<body class="bg-body-tertiary">
    <form id="form1" runat="server">
        <div class="login-wrap">
            <div class="login-card">
                <div class="login-logo-icon">T</div>
                <div class="fw-bold mb-1" style="font-size:1.4rem;">
                    <span style="color:#fff;">TMT</span><span style="color:#22d3ee;">Store</span>
                </div>
                <div class="text-secondary mb-4" style="font-size:.875rem;">Đăng nhập vào trang quản trị</div>

                <asp:Label ID="lblError" runat="server" Visible="false" CssClass="alert alert-danger border-0 w-100 mb-3" style="border-radius:10px;" />

                <div class="adm-input-row">
                    <div class="adm-form-label">Tên đăng nhập</div>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="adm-form-control" placeholder="admin" />
                </div>

                <div class="adm-input-row">
                    <div class="adm-form-label">Mật khẩu</div>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="adm-form-control" placeholder="••••••••" />
                </div>

                <asp:LinkButton ID="btnLogin" runat="server" CssClass="adm-btn adm-btn-primary w-100 justify-content-center mt-2" OnClick="btnLogin_Click" CausesValidation="false">Đăng nhập →</asp:LinkButton>

                <div class="text-secondary small mt-3 text-center">Demo: <code style="color:rgba(34,211,238,.8);">admin</code> / <code style="color:rgba(34,211,238,.8);">admin123</code></div>
            </div>
        </div>

        <script src="../Scripts/bootstrap.bundle.min.js"></script>
    </form>
</body>
</html>
