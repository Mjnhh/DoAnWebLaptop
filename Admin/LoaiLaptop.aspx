<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/AdminLayout.Master" AutoEventWireup="true" CodeBehind="LoaiLaptop.aspx.cs" Inherits="WebBanLaptop.Admin.LoaiLaptop" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h4 fw-bold mb-1">Danh mục Laptop</h1>
            <div class="text-secondary small">Quản lý phân loại sản phẩm</div>
        </div>
        <button type="button" class="adm-btn adm-btn-primary" onclick="document.getElementById('modalAddLoai').style.display='flex'">
            + Thêm danh mục
        </button>
    </div>

    <div class="row g-3">
        <div class="col-12">
            <div class="adm-card">
                <div class="adm-card-header">
                    <span class="adm-card-title">Danh sách danh mục</span>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvLoaiLaptop" runat="server" DataSourceID="sdsLoaiLaptop" DataKeyNames="MaLoai"
                        AutoGenerateColumns="false" CssClass="adm-gridview w-100"
                        AllowPaging="true" PageSize="15"
                        OnRowUpdated="gvLoaiLaptop_RowUpdated" OnRowDeleted="gvLoaiLaptop_RowDeleted">
                        <Columns>
                            <asp:BoundField DataField="MaLoai" HeaderText="#" ReadOnly="true" ItemStyle-Width="60" />
                            <asp:TemplateField HeaderText="Tên danh mục">
                                <ItemTemplate><span class="fw-semibold"><%# Eval("TenLoai") %></span></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtTen" runat="server" Text='<%# Bind("TenLoai") %>' CssClass="adm-form-control" />
                                </EditItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Mô tả">
                                <ItemTemplate><span class="text-secondary" style="font-size:.85rem;"><%# Eval("MoTa") %></span></ItemTemplate>
                                <EditItemTemplate>
                                    <asp:TextBox ID="txtMoTa" runat="server" Text='<%# Bind("MoTa") %>' CssClass="adm-form-control" />
                                </EditItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Trạng thái">
                                <ItemTemplate>
                                    <span class='adm-badge <%# Convert.ToBoolean(Eval("TrangThai")) ? "adm-badge-active" : "adm-badge-inactive" %>'>
                                        <%# Convert.ToBoolean(Eval("TrangThai")) ? "Hiện" : "Ẩn" %>
                                    </span>
                                </ItemTemplate>
                                <EditItemTemplate>
                                    <asp:CheckBox ID="chkTT" runat="server" Checked='<%# Bind("TrangThai") %>' Text="Hiển thị" />
                                </EditItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="160">
                                <ItemTemplate>
                                    <div class="d-flex align-items-center gap-2 flex-wrap">
                                        <asp:LinkButton runat="server" CommandName="Edit" CssClass="adm-btn adm-btn-ghost adm-btn-sm">✏️ Sửa</asp:LinkButton>
                                        <asp:LinkButton runat="server" CommandName="Delete" CssClass="adm-btn adm-btn-danger adm-btn-sm"
                                            OnClientClick="return showConfirmModal('Xác nhận xóa danh mục này? Thao tác không thể hoàn tác.', this)">🗑️</asp:LinkButton>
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
        </div>
    </div>

    <!-- Add Modal -->
    <div id="modalAddLoai" style="display:none;position:fixed;inset:0;z-index:2000;align-items:center;justify-content:center;background:rgba(0,0,0,.6);backdrop-filter:blur(4px);">
        <div style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;width:100%;max-width:440px;box-shadow:0 24px 60px rgba(0,0,0,.5);">
            <div style="padding:20px 24px;border-bottom:1px solid rgba(255,255,255,.08);display:flex;align-items:center;justify-content:space-between;">
                <div style="font-weight:700;font-size:1rem;">➕ Thêm danh mục mới</div>
                <button type="button" onclick="document.getElementById('modalAddLoai').style.display='none'" style="background:none;border:none;color:rgba(255,255,255,.5);font-size:1.2rem;cursor:pointer;">✕</button>
            </div>
            <div style="padding:24px;">
                <asp:DetailsView ID="dvLoaiLaptop" runat="server" DataSourceID="sdsLoaiLaptop"
                    DefaultMode="Insert" AutoGenerateRows="false" CssClass="w-100"
                    OnItemInserted="dvLoaiLaptop_ItemInserted">
                    <Fields>
                        <asp:TemplateField>
                            <InsertItemTemplate>
                                <div class="adm-input-row">
                                    <div class="adm-form-label">Tên danh mục *</div>
                                    <asp:TextBox ID="txtTenLoai" runat="server" Text='<%# Bind("TenLoai") %>' CssClass="adm-form-control" placeholder="VD: Gaming, Văn phòng..." />
                                </div>
                                <div class="adm-input-row">
                                    <div class="adm-form-label">Mô tả</div>
                                    <asp:TextBox ID="txtMoTa" runat="server" Text='<%# Bind("MoTa") %>' CssClass="adm-form-control" TextMode="MultiLine" Rows="2" placeholder="Mô tả ngắn về danh mục..." />
                                </div>
                                <div class="adm-input-row d-flex align-items-center gap-2">
                                    <asp:CheckBox ID="chkTT" runat="server" Checked='<%# Bind("TrangThai") %>' />
                                    <span class="adm-form-label mb-0">Hiển thị danh mục</span>
                                </div>
                                <div class="d-flex gap-2 justify-content-end mt-3">
                                    <button type="button" class="adm-btn adm-btn-ghost" onclick="document.getElementById('modalAddLoai').style.display='none'">Hủy</button>
                                    <asp:LinkButton ID="btnInsert" runat="server" CommandName="Insert" CssClass="adm-btn adm-btn-primary">💾 Thêm</asp:LinkButton>
                                </div>
                            </InsertItemTemplate>
                        </asp:TemplateField>
                    </Fields>
                </asp:DetailsView>
            </div>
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

    <asp:SqlDataSource ID="sdsLoaiLaptop" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT MaLoai, TenLoai, MoTa, TrangThai FROM LoaiLaptop ORDER BY MaLoai DESC"
        InsertCommand="INSERT INTO LoaiLaptop(TenLoai, MoTa, TrangThai) VALUES (@TenLoai, @MoTa, @TrangThai)"
        UpdateCommand="UPDATE LoaiLaptop SET TenLoai=@TenLoai, MoTa=@MoTa, TrangThai=@TrangThai WHERE MaLoai=@MaLoai"
        DeleteCommand="DELETE FROM LoaiLaptop WHERE MaLoai=@MaLoai">
        <InsertParameters>
            <asp:Parameter Name="TenLoai" Type="String" />
            <asp:Parameter Name="MoTa" Type="String" />
            <asp:Parameter Name="TrangThai" Type="Boolean" DefaultValue="true" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="TenLoai" Type="String" />
            <asp:Parameter Name="MoTa" Type="String" />
            <asp:Parameter Name="TrangThai" Type="Boolean" />
            <asp:Parameter Name="MaLoai" Type="Int32" />
        </UpdateParameters>
        <DeleteParameters>
            <asp:Parameter Name="MaLoai" Type="Int32" />
        </DeleteParameters>
    </asp:SqlDataSource>
</asp:Content>
