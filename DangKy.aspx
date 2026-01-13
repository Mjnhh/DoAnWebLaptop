<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DangKy.aspx.cs" Inherits="WebBanLaptop.DangKy" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .auth-card { max-width: 720px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="row justify-content-center">
        <div class="col-12">
            <div class="app-surface auth-card mx-auto p-4">
                    <h3 class="mb-1">Đăng ký</h3>
                    <div class="text-secondary mb-3">Tạo tài khoản để mua hàng nhanh hơn.</div>

                    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

                    <asp:ValidationSummary ID="vs1" runat="server" CssClass="alert alert-danger" DisplayMode="BulletList" />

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
                            <label class="form-label">Email (tuỳ chọn)</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control bg-transparent text-white" />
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

                    <div class="d-grid mt-3">
                        <asp:Button ID="btnRegister" runat="server" Text="Tạo tài khoản" CssClass="btn btn-primary btn-lg" OnClick="btnRegister_Click" />
                    </div>

                    <div class="text-center mt-3">
                        <span class="text-secondary">Đã có tài khoản?</span>
                        <a href="DangNhap.aspx" class="text-decoration-none fw-semibold">Đăng nhập</a>
                    </div>
            </div>
        </div>
    </div>
</asp:Content>
