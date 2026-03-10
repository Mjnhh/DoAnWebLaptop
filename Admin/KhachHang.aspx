<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/AdminLayout.Master" AutoEventWireup="true" CodeBehind="KhachHang.aspx.cs" Inherits="WebBanLaptop.Admin.KhachHang" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h4 fw-bold mb-1">Khách hàng</h1>
            <div class="text-secondary small">Quản lý tài khoản khách hàng đăng ký</div>
        </div>
    </div>

    <div class="adm-card">
        <div class="adm-card-header">
            <span class="adm-card-title">Danh sách khách hàng</span>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvKhachHang" runat="server" DataSourceID="sdsKhachHang" DataKeyNames="MaKH"
                AutoGenerateColumns="false" CssClass="adm-gridview w-100"
                AllowPaging="true" PageSize="15"
                OnRowUpdated="gvKhachHang_RowUpdated" OnRowDeleted="gvKhachHang_RowDeleted">
                <Columns>
                    <asp:BoundField DataField="MaKH" HeaderText="#" ReadOnly="true" ItemStyle-Width="50" />
                    <asp:TemplateField HeaderText="Khách hàng">
                        <ItemTemplate>
                            <div class="fw-semibold" style="font-size:.85rem;"><%# Eval("HoTen") %></div>
                            <div class="text-secondary" style="font-size:.75rem;"><%# Eval("TenDN") %></div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtHoTen" runat="server" Text='<%# Bind("HoTen") %>' CssClass="adm-form-control" placeholder="Họ tên" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Liên hệ">
                        <ItemTemplate>
                            <div style="font-size:.82rem;"><%# Eval("Email") %></div>
                            <div class="text-secondary" style="font-size:.75rem;"><%# Eval("DienThoai") %></div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtEmail" runat="server" Text='<%# Bind("Email") %>' CssClass="adm-form-control mb-1" placeholder="Email" />
                            <asp:TextBox ID="txtDT" runat="server" Text='<%# Bind("DienThoai") %>' CssClass="adm-form-control" placeholder="Điện thoại" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Địa chỉ">
                        <ItemTemplate><span class="text-secondary" style="font-size:.82rem;"><%# Eval("DiaChi") %></span></ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtDC" runat="server" Text='<%# Bind("DiaChi") %>' CssClass="adm-form-control" placeholder="Địa chỉ" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="NgayDangKy" HeaderText="Ngày đăng ký" ReadOnly="true" DataFormatString="{0:dd/MM/yyyy}" ItemStyle-Width="110" />
                    <asp:TemplateField HeaderText="Trạng thái" ItemStyle-Width="90">
                        <ItemTemplate>
                            <span class='adm-badge <%# Convert.ToBoolean(Eval("TrangThai")) ? "adm-badge-active" : "adm-badge-inactive" %>' style="white-space:nowrap; min-width:86px; display:inline-block; text-align:center;">
                                <%# Convert.ToBoolean(Eval("TrangThai")) ? "Hoạt động" : "Khóa" %>
                            </span>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:CheckBox ID="chkTT" runat="server" Checked='<%# Bind("TrangThai") %>' Text="Kích hoạt" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="160">
                        <ItemTemplate>
                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                <asp:LinkButton runat="server" CommandName="Edit" CssClass="adm-btn adm-btn-ghost adm-btn-sm">✏️ Sửa</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="Delete" CssClass="adm-btn adm-btn-danger adm-btn-sm"
                                    OnClientClick="return showConfirmModal('Xác nhận xóa khách hàng này? Thao tác không thể hoàn tác.', this)">🗑️</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                <asp:LinkButton runat="server" CommandName="Update" CssClass="adm-btn adm-btn-primary adm-btn-sm">💾 Lưu</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="Cancel" CssClass="adm-btn adm-btn-ghost adm-btn-sm">Hủy</asp:LinkButton>
                            </div>
                        </EditItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- Confirm Modal -->
    <div class="modal fade" id="modalConfirm" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content" style="background:#1a2540;border:1px solid rgba(255,255,255,.12);border-radius:12px;box-shadow:0 20px 50px rgba(0,0,0,.5);">
                <div class="modal-body text-center py-4 px-4">
                    <div style="font-size:2.2rem;margin-bottom:10px;">⚠️</div>
                    <div id="confirmModalMessage" style="font-size:.9rem;color:rgba(255,255,255,.85);"></div>
                </div>
                <div class="modal-footer" style="border-top:1px solid rgba(255,255,255,.08);padding:12px 20px;justify-content:center;gap:8px;">
                    <button type="button" class="adm-btn adm-btn-ghost adm-btn-sm px-4" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" class="adm-btn adm-btn-danger adm-btn-sm px-4" onclick="confirmModalOk()">Xóa</button>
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
    </script>

    <asp:SqlDataSource ID="sdsKhachHang" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT MaKH, TenDN, MatKhau, HoTen, Email, DienThoai, DiaChi, NgayDangKy, TrangThai FROM KhachHang ORDER BY MaKH DESC"
        InsertCommand="INSERT INTO KhachHang(TenDN, MatKhau, HoTen, Email, DienThoai, DiaChi, TrangThai) VALUES (@TenDN, @MatKhau, @HoTen, @Email, @DienThoai, @DiaChi, @TrangThai)"
        UpdateCommand="UPDATE KhachHang SET HoTen=@HoTen, Email=@Email, DienThoai=@DienThoai, DiaChi=@DiaChi, TrangThai=@TrangThai WHERE MaKH=@MaKH"
        DeleteCommand="DELETE FROM KhachHang WHERE MaKH=@MaKH">
        <InsertParameters>
            <asp:Parameter Name="TenDN" Type="String" />
            <asp:Parameter Name="MatKhau" Type="String" />
            <asp:Parameter Name="HoTen" Type="String" />
            <asp:Parameter Name="Email" Type="String" />
            <asp:Parameter Name="DienThoai" Type="String" />
            <asp:Parameter Name="DiaChi" Type="String" />
            <asp:Parameter Name="TrangThai" Type="Boolean" DefaultValue="true" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="HoTen" Type="String" />
            <asp:Parameter Name="Email" Type="String" />
            <asp:Parameter Name="DienThoai" Type="String" />
            <asp:Parameter Name="DiaChi" Type="String" />
            <asp:Parameter Name="TrangThai" Type="Boolean" />
            <asp:Parameter Name="MaKH" Type="Int32" />
        </UpdateParameters>
        <DeleteParameters>
            <asp:Parameter Name="MaKH" Type="Int32" />
        </DeleteParameters>
    </asp:SqlDataSource>
</asp:Content>
