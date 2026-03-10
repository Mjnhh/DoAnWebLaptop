<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="HoSo.aspx.cs" Inherits="WebBanLaptop.HoSo" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .profile-avatar {
            width: 80px; height: 80px; border-radius: 50%;
            background: linear-gradient(135deg, #3B82F6, #8B5CF6);
            display: flex; align-items: center; justify-content: center;
            font-size: 2rem; font-weight: 700; color: #fff;
            margin: 0 auto 16px;
        }
        .stat-card { border-radius: 12px; padding: 16px; text-align: center; background: rgba(255,255,255,.04); border: 1px solid rgba(255,255,255,.07); }
        .stat-value { font-size: 1.5rem; font-weight: 700; color: #22d3ee; }
        .nav-tabs .nav-link { color: rgba(255,255,255,.6); border: none; border-bottom: 2px solid transparent; padding: 10px 20px; }
        .nav-tabs .nav-link.active { color: #22d3ee; border-bottom-color: #22d3ee; background: transparent; }
        .nav-tabs { border-bottom: 1px solid rgba(255,255,255,.1); margin-bottom: 24px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h1 class="h3 fw-bold mb-1">H&#x1ED3; s&#x1A1; c&#xE1; nh&#xE2;n</h1>
            <div class="text-secondary">Qu&#x1EA3;n l&#xFD; th&#xF4;ng tin t&#xE0;i kho&#x1EA3;n c&#x1EE7;a b&#x1EA1;n</div>
        </div>
        <a href="DonHangCuaToi.aspx" class="btn btn-outline-light btn-sm">&#x110;&#x1A1;n h&#xE0;ng c&#x1EE7;a t&#xF4;i</a>
    </div>

    <div class="row g-4">
        <!-- Left sidebar: profile card -->
        <div class="col-12 col-lg-3">
            <div class="app-card p-4 text-center">
                <div class="profile-avatar">
                    <asp:Label ID="lblAvatar" runat="server" Text="A" />
                </div>
                <div class="fw-bold mb-1"><asp:Label ID="lblHoTen" runat="server" /></div>
                <div class="text-secondary small mb-3">@<asp:Label ID="lblTenDN" runat="server" /></div>

                <div class="row g-2 mt-2">
                    <div class="col-6">
                        <div class="stat-card">
                            <div class="stat-value"><asp:Label ID="lblTotalOrders" runat="server" Text="0" /></div>
                            <div class="text-secondary" style="font-size:.75rem;">&#x110;&#x1A1;n h&#xE0;ng</div>
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="stat-card">
                            <div class="stat-value"><asp:Label ID="lblCompletedOrders" runat="server" Text="0" /></div>
                            <div class="text-secondary" style="font-size:.75rem;">Ho&#xE0;n t&#x1EA5;t</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Right: edit tabs -->
        <div class="col-12 col-lg-9">
            <div class="app-card p-4">
                <ul class="nav nav-tabs" id="profileTabs">
                    <li class="nav-item">
                        <a class="nav-link active" data-bs-toggle="tab" href="#tabInfo">
                            Th&#xF4;ng tin c&#xE1; nh&#xE2;n
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" data-bs-toggle="tab" href="#tabPassword">
                            &#x110;&#x1ED5;i m&#x1EAD;t kh&#x1EA9;u
                        </a>
                    </li>
                </ul>

                <div class="tab-content">
                    <!-- Tab 1: Edit profile info -->
                    <div class="tab-pane fade show active" id="tabInfo">
                        <asp:Label ID="lblInfoMsg" runat="server" EnableViewState="false" Visible="false" CssClass="alert d-block mb-3" />
                        <div class="row g-3">
                            <div class="col-12 col-md-6">
                                <label class="form-label">H&#x1ECD; t&#xEA;n</label>
                                <asp:TextBox ID="txtHoTen" runat="server" CssClass="form-control bg-transparent text-white" />
                                <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                                    ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p h&#x1ECD; t&#xEA;n." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Info" />
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label">Email</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Email" />
                                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                                    ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p email." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Info" />
                                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Email kh&#xF4;ng h&#x1EE3;p l&#x1EC7;." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Info" />
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label">S&#x1ED1; &#x111;i&#x1EC7;n tho&#x1EA1;i</label>
                                <asp:TextBox ID="txtDienThoai" runat="server" CssClass="form-control bg-transparent text-white" />
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label">T&#xEA;n &#x111;&#x103;ng nh&#x1EAD;p</label>
                                <asp:TextBox ID="txtTenDNDisplay" runat="server" CssClass="form-control bg-secondary text-white" ReadOnly="true" />
                            </div>
                            <div class="col-12">
                                <label class="form-label">&#x110;&#x1ECB;a ch&#x1EC9;</label>
                                <asp:TextBox ID="txtDiaChi" runat="server" CssClass="form-control bg-transparent text-white" TextMode="MultiLine" Rows="2" />
                            </div>
                        </div>
                        <div class="mt-4">
                            <asp:Button ID="btnSaveInfo" runat="server" CssClass="btn btn-primary"
                                Text="L&#x01B0;u th&#xF4;ng tin" OnClick="btnSaveInfo_Click" ValidationGroup="Info" />
                        </div>
                    </div>

                    <!-- Tab 2: Change password -->
                    <div class="tab-pane fade" id="tabPassword">
                        <asp:Label ID="lblPwdMsg" runat="server" EnableViewState="false" Visible="false" CssClass="alert d-block mb-3" />
                        <div class="row g-3" style="max-width:480px;">
                            <div class="col-12">
                                <label class="form-label">M&#x1EAD;t kh&#x1EA9;u hi&#x1EC7;n t&#x1EA1;i</label>
                                <asp:TextBox ID="txtOldPassword" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                                <asp:RequiredFieldValidator ID="rfvOldPwd" runat="server" ControlToValidate="txtOldPassword"
                                    ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p m&#x1EAD;t kh&#x1EA9;u hi&#x1EC7;n t&#x1EA1;i." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Pwd" />
                            </div>
                            <div class="col-12">
                                <label class="form-label">M&#x1EAD;t kh&#x1EA9;u m&#x1EDB;i</label>
                                <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                                <asp:RequiredFieldValidator ID="rfvNewPwd" runat="server" ControlToValidate="txtNewPassword"
                                    ErrorMessage="Vui l&#xF2;ng nh&#x1EAD;p m&#x1EAD;t kh&#x1EA9;u m&#x1EDB;i." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Pwd" />
                            </div>
                            <div class="col-12">
                                <label class="form-label">X&#xE1;c nh&#x1EAD;n m&#x1EAD;t kh&#x1EA9;u m&#x1EDB;i</label>
                                <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control bg-transparent text-white" TextMode="Password" />
                                <asp:RequiredFieldValidator ID="rfvConfirmPwd" runat="server" ControlToValidate="txtConfirmPassword"
                                    ErrorMessage="Vui l&#xF2;ng x&#xE1;c nh&#x1EAD;n m&#x1EAD;t kh&#x1EA9;u." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Pwd" />
                                <asp:CompareValidator ID="cvPwd" runat="server" ControlToValidate="txtConfirmPassword" ControlToCompare="txtNewPassword"
                                    ErrorMessage="M&#x1EAD;t kh&#x1EA9;u x&#xE1;c nh&#x1EAD;n kh&#xF4;ng kh&#x1EDB;p." CssClass="text-danger small" Display="Dynamic" ValidationGroup="Pwd" />
                            </div>
                        </div>
                        <div class="mt-4">
                            <asp:Button ID="btnChangePassword" runat="server" CssClass="btn btn-primary"
                                Text="&#x110;&#x1ED5;i m&#x1EAD;t kh&#x1EA9;u" OnClick="btnChangePassword_Click" ValidationGroup="Pwd" />
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Toast notification -->
    <div class="position-fixed bottom-0 end-0 p-3" style="z-index:9999;">
        <div id="toastProfile" class="toast align-items-center text-white border-0" role="alert" aria-live="assertive" style="background:#1a2744;">
            <div class="d-flex">
                <div class="toast-body" id="toastMsg"></div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
            </div>
        </div>
    </div>

    <script>
        // Keep active tab after postback
        document.addEventListener('DOMContentLoaded', function () {
            var activeTab = '<%= ActiveTab %>';
            if (activeTab === 'pwd') {
                var tabEl = document.querySelector('[href="#tabPassword"]');
                if (tabEl && window.bootstrap) new bootstrap.Tab(tabEl).show();
            }
        });
    </script>
</asp:Content>
