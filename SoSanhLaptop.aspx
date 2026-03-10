<%@ Page Title="" Language="C#" MasterPageFile="~/Layout.Master" AutoEventWireup="true" CodeBehind="SoSanhLaptop.aspx.cs" Inherits="WebBanLaptop.SoSanhLaptop" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .compare-table { width: 100%; border-collapse: separate; border-spacing: 0; }
        .compare-table th { background: rgba(59,130,246,.1); color: #22d3ee; font-weight: 600; padding: 10px 14px; font-size: .85rem; text-transform: uppercase; letter-spacing: .03em; border-bottom: 1px solid rgba(255,255,255,.08); white-space: nowrap; width: 140px; }
        .compare-table td { padding: 10px 14px; border-bottom: 1px solid rgba(255,255,255,.06); font-size: .9rem; vertical-align: middle; }
        .compare-table tr:hover td { background: rgba(255,255,255,.03); }
        .compare-img { width: 100%; max-width: 160px; border-radius: 8px; }
        .compare-name { font-weight: 700; font-size: 1rem; }
        .compare-price { color: #22d3ee; font-weight: 700; font-size: 1.1rem; }
        .compare-highlight { background: rgba(34,211,238,.08) !important; }
        .compare-search { max-width: 350px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb mb-0">
            <li class="breadcrumb-item"><a class="text-decoration-none" href="Default.aspx">Trang chủ</a></li>
            <li class="breadcrumb-item active" aria-current="page">So sánh laptop</li>
        </ol>
    </nav>

    <div class="d-flex align-items-end justify-content-between flex-wrap gap-2 mb-4">
        <div>
            <h3 class="fw-bold mb-1">So sánh Laptop</h3>
            <div class="text-secondary small">Chọn 2-3 laptop để so sánh thông số kỹ thuật</div>
        </div>
        <asp:LinkButton ID="btnClear" runat="server" CssClass="btn btn-outline-danger btn-sm" OnClick="btnClear_Click" CausesValidation="false">Xóa tất cả</asp:LinkButton>
    </div>

    <!-- Add laptop section -->
    <div class="app-card p-3 mb-4">
        <div class="d-flex flex-wrap align-items-end gap-2">
            <div class="compare-search flex-grow-1">
                <label class="form-label small text-secondary">Thêm laptop vào so sánh</label>
                <asp:DropDownList ID="ddlLaptop" runat="server" CssClass="form-select bg-transparent text-white" />
            </div>
            <asp:Button ID="btnAdd" runat="server" CssClass="btn btn-primary" Text="+ Thêm" OnClick="btnAdd_Click" CausesValidation="false" />
        </div>
        <asp:Label ID="lblMsg" runat="server" CssClass="text-warning small mt-2 d-block" Visible="false" />
    </div>

    <!-- Comparison table -->
    <asp:PlaceHolder ID="phEmpty" runat="server">
        <div class="app-card p-4 text-center">
            <div style="font-size:3rem;margin-bottom:12px;">⚖️</div>
            <div class="fw-semibold mb-2">Chưa có laptop nào để so sánh</div>
            <div class="text-secondary">Hãy thêm ít nhất 2 laptop bằng dropdown ở trên, hoặc nhấn nút "So sánh" từ trang sản phẩm.</div>
        </div>
    </asp:PlaceHolder>

    <asp:PlaceHolder ID="phCompare" runat="server" Visible="false">
        <div class="app-card">
            <div class="table-responsive">
                <asp:Literal ID="litTable" runat="server" />
            </div>
        </div>
    </asp:PlaceHolder>
</asp:Content>
