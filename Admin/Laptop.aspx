<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/AdminLayout.Master" AutoEventWireup="true" CodeBehind="Laptop.aspx.cs" Inherits="WebBanLaptop.Admin.Laptop" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

    <asp:Label ID="lblMsg" runat="server" Visible="false" />

    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h4 fw-bold mb-1">Sản phẩm Laptop</h1>
            <div class="text-secondary small">Quản lý danh sách sản phẩm laptop</div>
        </div>
        <button type="button" class="adm-btn adm-btn-primary" onclick="document.getElementById('modalAddLaptop').style.display='flex'">
            + Thêm laptop mới
        </button>
    </div>

    <!-- Product table card -->
    <div class="adm-card">
        <div class="adm-card-header">
            <span class="adm-card-title">Danh sách laptop</span>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvLaptop" runat="server" DataSourceID="sdsLaptop" DataKeyNames="MaLaptop"
                AutoGenerateColumns="false" CssClass="adm-gridview w-100"
                AllowPaging="true" PageSize="12"
                OnRowDeleted="gvLaptop_RowDeleted" OnRowUpdated="gvLaptop_RowUpdated">
                <Columns>
                    <asp:BoundField DataField="MaLaptop" HeaderText="#" ReadOnly="true" ItemStyle-Width="50" />
                    <asp:TemplateField HeaderText="Sản phẩm">
                        <ItemTemplate>
                            <div class="fw-semibold" style="font-size:.85rem;"><%# Eval("TenLaptop") %></div>
                            <div class="text-secondary" style="font-size:.75rem;"><%# Eval("Hang") %> · <%# Eval("TenLoai") %></div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtTenEdit" runat="server" Text='<%# Bind("TenLaptop") %>' CssClass="adm-form-control mb-1" placeholder="Tên laptop" />
                            <asp:TextBox ID="txtHangEdit" runat="server" Text='<%# Bind("Hang") %>' CssClass="adm-form-control" placeholder="Hãng" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Loại">
                        <ItemTemplate><%# Eval("TenLoai") %></ItemTemplate>
                        <EditItemTemplate>
                            <asp:DropDownList ID="ddlLoaiEdit" runat="server" CssClass="adm-form-control"
                                DataSourceID="sdsLoaiList" DataTextField="TenLoai" DataValueField="MaLoai"
                                SelectedValue='<%# Bind("MaLoai") %>' />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="CPU / RAM">
                        <ItemTemplate>
                            <div style="font-size:.8rem;"><%# Eval("CPU") %></div>
                            <div class="text-secondary" style="font-size:.75rem;"><%# Eval("RAM") %></div>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtCPUEdit" runat="server" Text='<%# Bind("CPU") %>' CssClass="adm-form-control mb-1" placeholder="CPU" />
                            <asp:TextBox ID="txtRAMEdit" runat="server" Text='<%# Bind("RAM") %>' CssClass="adm-form-control" placeholder="RAM" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Giá">
                        <ItemTemplate><span style="color:#22d3ee;font-weight:600;"><%# string.Format("{0:N0}đ", Eval("Gia")) %></span></ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtGiaEdit" runat="server" Text='<%# Bind("Gia") %>' CssClass="adm-form-control" placeholder="Giá" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tồn">
                        <ItemTemplate><%# Eval("SoLuongTon") %></ItemTemplate>
                        <EditItemTemplate>
                            <asp:TextBox ID="txtTonEdit" runat="server" Text='<%# Bind("SoLuongTon") %>' CssClass="adm-form-control" style="width:70px;" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái">
                        <ItemTemplate>
                            <span class='adm-badge <%# Convert.ToBoolean(Eval("TrangThai")) ? "adm-badge-active" : "adm-badge-inactive" %>'>
                                <%# Convert.ToBoolean(Eval("TrangThai")) ? "Hoạt động" : "Ẩn" %>
                            </span>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <asp:CheckBox ID="chkTTEdit" runat="server" Checked='<%# Bind("TrangThai") %>' Text="Hiện" />
                        </EditItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="160">
                        <ItemTemplate>
                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                <asp:LinkButton runat="server" CommandName="Edit" CssClass="adm-btn adm-btn-ghost adm-btn-sm">✏️ Sửa</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="Delete" CssClass="adm-btn adm-btn-danger adm-btn-sm"
                                    OnClientClick="return showConfirmModal('Xác nhận xóa laptop này? Thao tác không thể hoàn tác.', this)">🗑️</asp:LinkButton>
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
                <PagerStyle CssClass="adm-pager" />
            </asp:GridView>
        </div>
    </div>

    <!-- Add Modal (custom, pure HTML/JS) -->
    <div id="modalAddLaptop" style="display:none;position:fixed;inset:0;z-index:2000;align-items:center;justify-content:center;background:rgba(0,0,0,.6);backdrop-filter:blur(4px);">
        <div style="background:#131b2e;border:1px solid rgba(255,255,255,.1);border-radius:16px;width:100%;max-width:600px;max-height:90vh;overflow-y:auto;box-shadow:0 24px 60px rgba(0,0,0,.5);">
            <div style="padding:20px 24px;border-bottom:1px solid rgba(255,255,255,.08);display:flex;align-items:center;justify-content:space-between;">
                <div style="font-weight:700;font-size:1rem;">➕ Thêm laptop mới</div>
                <button type="button" onclick="document.getElementById('modalAddLaptop').style.display='none'" style="background:none;border:none;color:rgba(255,255,255,.5);font-size:1.2rem;cursor:pointer;">✕</button>
            </div>
            <div style="padding:24px;">
                <asp:DetailsView ID="dvLaptop" runat="server" DataSourceID="sdsLaptop"
                    DefaultMode="Insert" AutoGenerateRows="false" CssClass="w-100"
                    OnItemInserted="dvLaptop_ItemInserted" OnItemInserting="dvLaptop_ItemInserting">
                    <Fields>
                        <asp:TemplateField>
                            <InsertItemTemplate>
                                <div class="row g-3">
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Danh mục *</div>
                                            <asp:DropDownList ID="ddlLoaiInsert" runat="server" CssClass="adm-form-control"
                                                DataSourceID="sdsLoaiList" DataTextField="TenLoai" DataValueField="MaLoai"
                                                SelectedValue='<%# Bind("MaLoai") %>' />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Hãng *</div>
                                            <asp:TextBox ID="txtHang" runat="server" Text='<%# Bind("Hang") %>' CssClass="adm-form-control" placeholder="Dell, HP, ASUS..." />
                                        </div>
                                    </div>
                                    <div class="col-12">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Tên laptop *</div>
                                            <asp:TextBox ID="txtTen" runat="server" Text='<%# Bind("TenLaptop") %>' CssClass="adm-form-control" placeholder="VD: Dell XPS 15 9530" />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">CPU</div>
                                            <asp:TextBox ID="txtCPU" runat="server" Text='<%# Bind("CPU") %>' CssClass="adm-form-control" placeholder="Intel Core i7-13700H" />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">RAM</div>
                                            <asp:TextBox ID="txtRAM" runat="server" Text='<%# Bind("RAM") %>' CssClass="adm-form-control" placeholder="16GB DDR5" />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">SSD</div>
                                            <asp:TextBox ID="txtSSD" runat="server" Text='<%# Bind("SSD") %>' CssClass="adm-form-control" placeholder="512GB NVMe" />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">GPU</div>
                                            <asp:TextBox ID="txtGPU" runat="server" Text='<%# Bind("GPU") %>' CssClass="adm-form-control" placeholder="RTX 4060, Intel Iris..." />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Màn hình</div>
                                            <asp:TextBox ID="txtManHinh" runat="server" Text='<%# Bind("ManHinh") %>' CssClass="adm-form-control" placeholder='15.6" FHD IPS' />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Bảo hành (tháng)</div>
                                            <asp:TextBox ID="txtBH" runat="server" Text='<%# Bind("BaoHanhThang") %>' CssClass="adm-form-control" placeholder="12" />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Giá bán (VNĐ) *</div>
                                            <asp:TextBox ID="txtGia" runat="server" Text='<%# Bind("Gia") %>' CssClass="adm-form-control" placeholder="25000000" />
                                        </div>
                                    </div>
                                    <div class="col-12 col-md-6">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Số lượng tồn</div>
                                            <asp:TextBox ID="txtTon" runat="server" Text='<%# Bind("SoLuongTon") %>' CssClass="adm-form-control" placeholder="0" />
                                        </div>
                                    </div>
                                    <div class="col-12">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Ảnh sản phẩm</div>
                                            <asp:FileUpload ID="fuImg" runat="server" CssClass="form-control" />
                                            <small class="text-secondary">Chọn ảnh từ máy (.jpg, .png). Nếu bỏ trống sẽ dùng mặc định.</small>
                                        </div>
                                    </div>
                                    <div class="col-12">
                                        <div class="adm-input-row">
                                            <div class="adm-form-label">Mô tả</div>
                                            <asp:TextBox ID="txtMoTa" runat="server" Text='<%# Bind("MoTa") %>' CssClass="adm-form-control" TextMode="MultiLine" Rows="3" placeholder="Mô tả sản phẩm..." />
                                        </div>
                                    </div>
                                    <div class="col-12">
                                        <div class="d-flex align-items-center gap-2">
                                            <asp:CheckBox ID="chkTT" runat="server" Checked='<%# Bind("TrangThai") %>' />
                                            <span class="adm-form-label mb-0">Hiển thị sản phẩm</span>
                                        </div>
                                    </div>
                                    <div class="col-12 pt-2 d-flex gap-2 justify-content-end">
                                        <button type="button" class="adm-btn adm-btn-ghost" onclick="document.getElementById('modalAddLaptop').style.display='none'">Hủy</button>
                                        <asp:LinkButton ID="btnInsert" runat="server" CommandName="Insert" CssClass="adm-btn adm-btn-primary">💾 Thêm sản phẩm</asp:LinkButton>
                                    </div>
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

    <asp:SqlDataSource ID="sdsLoaiList" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT MaLoai, TenLoai FROM LoaiLaptop WHERE TrangThai = 1 ORDER BY TenLoai" />

    <asp:SqlDataSource ID="sdsLaptop" runat="server"
        ConnectionString="<%$ ConnectionStrings:WebBanLaptopDBConnectionString %>"
        SelectCommand="SELECT l.MaLaptop, l.MaLoai, c.TenLoai, l.TenLaptop, l.Hang, l.CPU, l.RAM, l.SSD, l.GPU, l.ManHinh, l.BaoHanhThang, l.Gia, l.SoLuongTon, l.ImageUrl, l.MoTa, l.TrangThai FROM Laptop l INNER JOIN LoaiLaptop c ON c.MaLoai = l.MaLoai ORDER BY l.MaLaptop DESC"
        InsertCommand="INSERT INTO Laptop(MaLoai, TenLaptop, Hang, CPU, RAM, SSD, GPU, ManHinh, BaoHanhThang, Gia, SoLuongTon, ImageUrl, MoTa, TrangThai) VALUES (@MaLoai, @TenLaptop, @Hang, @CPU, @RAM, @SSD, @GPU, @ManHinh, @BaoHanhThang, @Gia, @SoLuongTon, @ImageUrl, @MoTa, @TrangThai)"
        UpdateCommand="UPDATE Laptop SET MaLoai=@MaLoai, TenLaptop=@TenLaptop, Hang=@Hang, CPU=@CPU, RAM=@RAM, Gia=@Gia, SoLuongTon=@SoLuongTon, TrangThai=@TrangThai WHERE MaLaptop=@MaLaptop"
        DeleteCommand="DELETE FROM Laptop WHERE MaLaptop=@MaLaptop">
        <InsertParameters>
            <asp:Parameter Name="MaLoai" Type="Int32" />
            <asp:Parameter Name="TenLaptop" Type="String" />
            <asp:Parameter Name="Hang" Type="String" />
            <asp:Parameter Name="CPU" Type="String" />
            <asp:Parameter Name="RAM" Type="String" />
            <asp:Parameter Name="SSD" Type="String" />
            <asp:Parameter Name="GPU" Type="String" />
            <asp:Parameter Name="ManHinh" Type="String" />
            <asp:Parameter Name="BaoHanhThang" Type="Int32" DefaultValue="12" />
            <asp:Parameter Name="Gia" Type="Decimal" />
            <asp:Parameter Name="SoLuongTon" Type="Int32" DefaultValue="0" />
            <asp:Parameter Name="ImageUrl" Type="String" />
            <asp:Parameter Name="MoTa" Type="String" />
            <asp:Parameter Name="TrangThai" Type="Boolean" DefaultValue="true" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="MaLoai" Type="Int32" />
            <asp:Parameter Name="TenLaptop" Type="String" />
            <asp:Parameter Name="Hang" Type="String" />
            <asp:Parameter Name="CPU" Type="String" />
            <asp:Parameter Name="RAM" Type="String" />
            <asp:Parameter Name="Gia" Type="Decimal" />
            <asp:Parameter Name="SoLuongTon" Type="Int32" />
            <asp:Parameter Name="TrangThai" Type="Boolean" />
            <asp:Parameter Name="MaLaptop" Type="Int32" />
        </UpdateParameters>
        <DeleteParameters>
            <asp:Parameter Name="MaLaptop" Type="Int32" />
        </DeleteParameters>
    </asp:SqlDataSource>
</asp:Content>
