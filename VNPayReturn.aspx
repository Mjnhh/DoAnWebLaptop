<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="VNPayReturn.aspx.cs" Inherits="WebBanLaptop.VNPayReturn" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="row justify-content-center py-5">
        <div class="col-12 col-md-6 col-lg-5">
            <div class="app-card p-4 text-center">
                <asp:PlaceHolder ID="phSuccess" runat="server" Visible="false">
                    <div style="font-size:3.5rem;margin-bottom:12px;">✅</div>
                    <h3 class="fw-bold mb-2">Thanh toán thành công!</h3>
                    <p class="text-secondary mb-1">Mã đơn hàng: <strong>#<asp:Label ID="lblMaDH" runat="server" /></strong></p>
                    <p class="text-secondary mb-1">Số tiền: <strong class="app-price"><asp:Label ID="lblAmount" runat="server" /></strong></p>
                    <p class="text-secondary mb-3">Mã giao dịch VNPay: <asp:Label ID="lblTxn" runat="server" /></p>
                    <a class="btn btn-primary" href="DonHangCuaToi.aspx">Xem đơn hàng của tôi</a>
                </asp:PlaceHolder>

                <asp:PlaceHolder ID="phFail" runat="server" Visible="false">
                    <div style="font-size:3.5rem;margin-bottom:12px;">❌</div>
                    <h3 class="fw-bold mb-2">Thanh toán thất bại</h3>
                    <p class="text-secondary mb-3"><asp:Label ID="lblError" runat="server" Text="Giao dịch không thành công hoặc đã bị hủy." /></p>
                    <a class="btn btn-primary me-2" href="DonHangCuaToi.aspx">Xem đơn hàng</a>
                    <a class="btn btn-outline-light" href="SanPham.aspx">Tiếp tục mua sắm</a>
                </asp:PlaceHolder>
            </div>
        </div>
    </div>
</asp:Content>
