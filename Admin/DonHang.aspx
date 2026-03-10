<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/AdminLayout.Master" AutoEventWireup="true" CodeBehind="DonHang.aspx.cs" Inherits="WebBanLaptop.Admin.DonHang" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h4 fw-bold mb-1">Đơn hàng</h1>
            <div class="text-secondary small">Xem và cập nhật trạng thái đơn hàng</div>
        </div>
    </div>

    <div class="adm-card">
        <div class="adm-card-header">
            <span class="adm-card-title">Danh sách đơn hàng</span>
            <span class="text-secondary small">Nhấp “Sửa” để cập nhật trạng thái</span>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvDonHang" runat="server" DataSourceID="sdsDonHang" DataKeyNames="MaDH,MaKH"
                AutoGenerateColumns="false" CssClass="adm-gridview w-100"
                AllowPaging="true" PageSize="15"
                OnRowUpdated="gvDonHang_RowUpdated"
                OnRowUpdating="gvDonHang_RowUpdating">
                <Columns>
                    <asp:BoundField DataField="MaDH" HeaderText="#" ReadOnly="true" ItemStyle-Width="55" />
                    <asp:TemplateField HeaderText="Khách hàng">
                        <ItemTemplate>
                            <div class="fw-semibold" style="font-size:.85rem;"><%# Eval("HoTen") %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt" ReadOnly="true" DataFormatString="{0:dd/MM/yyyy}" ItemStyle-Width="100" />
                    <asp:TemplateField HeaderText="Tổng tiền">
                        <ItemTemplate><span style="color:#22d3ee;font-weight:600;"><%# string.Format("{0:N0}đ", Eval("TongTien")) %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Người nhận">
                        <ItemTemplate>
                            <div style="font-size:.82rem;"><%# Eval("NguoiNhan") %></div>
                            <div class="text-secondary" style="font-size:.75rem;"><%# Eval("DienThoaiNhan") %></div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtNN" runat="server" Text='<%# Bind("NguoiNhan") %>' CssClass="adm-form-control mb-1" placeholder="Người nhận" />
                            <asp:TextBox ID="txtDT" runat="server" Text='<%# Bind("DienThoaiNhan") %>' CssClass="adm-form-control" placeholder="Điện thoại" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái" ItemStyle-Width="120">
                        <ItemTemplate>
                            <span class='adm-badge <%# GetStatusClass(Eval("TrangThai")) %>'><%# GetStatusText(Eval("TrangThai")) %></span>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="adm-form-control"
                                SelectedValue='<%# Bind("TrangThai") %>'>
                                <asp:ListItem Value="Chờ xử lý">Chờ xử lý</asp:ListItem>
                                <asp:ListItem Value="Đang chuẩn bị hàng">Đang chuẩn bị hàng</asp:ListItem>
                                <asp:ListItem Value="Đang vận chuyển">Đang vận chuyển</asp:ListItem>
                                <asp:ListItem Value="Đã giao / Hoàn tất">Đã giao / Hoàn tất</asp:ListItem>
                                <asp:ListItem Value="Đã hủy">Đã hủy</asp:ListItem>
                            </asp:DropDownList>
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="180">
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Edit" CssClass="adm-btn adm-btn-ghost adm-btn-sm">✏️ Cập nhật</asp:LinkButton>
                            <a href='<%# "../InHoaDon.aspx?id=" + Eval("MaDH") %>' target="_blank"
                               class="adm-btn adm-btn-ghost adm-btn-sm ms-1" title="Xem hoá đơn PDF">🧾 Hoá đơn</a>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:LinkButton runat="server" CommandName="Update" CssClass="adm-btn adm-btn-primary adm-btn-sm">💾 Lưu</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Cancel" CssClass="adm-btn adm-btn-ghost adm-btn-sm ms-1">Hủy</asp:LinkButton>
                        </EditItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <asp:SqlDataSource ID="sdsDonHang" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT d.MaDH, d.MaKH, k.HoTen, d.NgayDat, d.TongTien, d.NguoiNhan, d.DienThoaiNhan, d.DiaChiGiao, CASE WHEN d.TrangThai IN (N'Chờ xử lý', N'Đang chuẩn bị hàng', N'Đang vận chuyển', N'Đã giao / Hoàn tất', N'Đã hủy') THEN d.TrangThai ELSE N'Chờ xử lý' END AS TrangThai FROM DonHang d INNER JOIN KhachHang k ON k.MaKH = d.MaKH ORDER BY d.MaDH DESC"
        UpdateCommand="UPDATE DonHang SET NguoiNhan=@NguoiNhan, DienThoaiNhan=@DienThoaiNhan, TrangThai=@TrangThai WHERE MaDH=@MaDH">
        <UpdateParameters>
            <asp:Parameter Name="NguoiNhan" Type="String" />
            <asp:Parameter Name="DienThoaiNhan" Type="String" />
            <asp:Parameter Name="TrangThai" Type="String" />
            <asp:Parameter Name="MaDH" Type="Int32" />
        </UpdateParameters>
    </asp:SqlDataSource>
</asp:Content>
