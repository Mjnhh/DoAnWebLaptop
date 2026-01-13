<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="DonHangCuaToi.aspx.cs" Inherits="WebBanLaptop.DonHangCuaToi" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .orders-title { letter-spacing: .2px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-end justify-content-between mb-3">
        <div>
            <h3 class="orders-title mb-0">Đơn hàng của tôi</h3>
            <div class="text-secondary small">Theo dõi tình trạng đơn hàng đã đặt.</div>
        </div>
        <a class="btn btn-outline-light btn-sm" href="SanPham.aspx">Mua thêm</a>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <asp:SqlDataSource ID="sdsOrders" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT MaDH, NgayDat, TrangThai, TongTien, NguoiNhan, DienThoaiNhan, DiaChiGiao FROM DonHang WHERE MaKH=@MaKH ORDER BY NgayDat DESC">
        <SelectParameters>
            <asp:SessionParameter Name="MaKH" SessionField="MaKH" Type="Int32" />
        </SelectParameters>
    </asp:SqlDataSource>

    <div class="app-card p-0">
        <asp:GridView ID="gvOrders" runat="server" DataSourceID="sdsOrders" AutoGenerateColumns="false"
            CssClass="table table-striped table-hover align-middle mb-0" EmptyDataText="Chưa có đơn hàng nào.">
            <Columns>
                <asp:BoundField DataField="MaDH" HeaderText="Mã" />
                <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="false" />
                <asp:BoundField DataField="NguoiNhan" HeaderText="Người nhận" />
                <asp:BoundField DataField="DienThoaiNhan" HeaderText="Điện thoại" />
                <asp:BoundField DataField="DiaChiGiao" HeaderText="Địa chỉ" />
                <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0}đ" HtmlEncode="false" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class="app-chip"><%# Eval("TrangThai") %></span>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>
