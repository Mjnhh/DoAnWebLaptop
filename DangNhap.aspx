<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="WebBanLaptop.DangNhap" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .auth-card { max-width: 520px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="row justify-content-center">
        <div class="col-12">
            <div class="app-surface auth-card mx-auto p-4">
                    <h3 class="mb-1">Đăng nhập</h3>
                    <div class="text-secondary mb-3">Đăng nhập để đặt hàng và xem đơn hàng của bạn.</div>

                    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

                    <asp:ValidationSummary ID="vs1" runat="server" CssClass="alert alert-danger" DisplayMode="BulletList" />

                    <div class="mb-3">
                        <label class="form-label">Tên đăng nhập</label>
                        <asp:TextBox ID="txtTenDN" runat="server" CssClass="form-control bg-transparent text-white" />
                        <asp:RequiredFieldValidator ID="rfvTenDN" runat="server" ControlToValidate="txtTenDN" ErrorMessage="Vui lòng nhập tên đăng nhập." CssClass="text-danger small" Display="Dynamic" />
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Mật khẩu</label>
                        <asp:TextBox ID="txtMatKhau" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                        <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau" ErrorMessage="Vui lòng nhập mật khẩu." CssClass="text-danger small" Display="Dynamic" />
                    </div>

                    <div class="d-grid gap-2">
                        <asp:Button ID="btnLogin" runat="server" Text="Đăng nhập" CssClass="btn btn-primary btn-lg" OnClick="btnLogin_Click" />
                    </div>

                    <div class="text-center mt-3">
                        <span class="text-secondary">Chưa có tài khoản?</span>
                        <a href="DangKy.aspx" class="text-decoration-none fw-semibold">Đăng ký</a>
                    </div>
            </div>
        </div>
    </div>
</asp:Content>
