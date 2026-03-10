<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="InHoaDon.aspx.cs" Inherits="WebBanLaptop.InHoaDon" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Hoá đơn - TMT Store</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { background: #f0f4f8; font-family: 'Segoe UI', Arial, sans-serif; font-size: 14px; color: #1a1a2e; }

        /* ---- Toolbar ---- */
        .actions-bar {
            background: #0f172a;
            padding: 12px 0;
            position: sticky;
            top: 0;
            z-index: 100;
            box-shadow: 0 2px 12px rgba(0,0,0,.35);
        }
        .actions-bar .inner {
            max-width: 900px;
            margin: 0 auto;
            padding: 0 24px;
            display: flex;
            gap: 10px;
            align-items: center;
        }
        .actions-bar .brand {
            font-weight: 800;
            font-size: 1.1rem;
            color: #22d3ee;
            margin-right: auto;
        }
        .btn-act {
            padding: 8px 20px;
            border: none;
            border-radius: 7px;
            cursor: pointer;
            font-size: .875rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: opacity .15s;
        }
        .btn-act:hover { opacity: .85; }
        .btn-print { background: #22d3ee; color: #0d1117; }
        .btn-download { background: #10b981; color: #fff; }
        .btn-back { background: transparent; color: rgba(255,255,255,.7); border: 1px solid rgba(255,255,255,.2); }

        /* ---- Page wrapper ---- */
        .page-wrap {
            max-width: 900px;
            margin: 30px auto 50px;
            padding: 0 24px;
        }

        /* ---- Invoice box ---- */
        .invoice-box {
            background: #fff;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 24px rgba(0,0,0,.09);
        }

        /* Header */
        .inv-header {
            background: linear-gradient(135deg, #0d1117 0%, #1a2540 100%);
            color: #fff;
            padding: 32px 40px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 20px;
        }
        .company-logo { font-size: 2.2rem; font-weight: 900; color: #22d3ee; line-height: 1; }
        .company-name { font-size: 1.15rem; font-weight: 700; margin: 6px 0 4px; }
        .company-details { font-size: .78rem; color: rgba(255,255,255,.55); line-height: 1.7; }
        .inv-title-block { text-align: right; }
        .inv-title { font-size: 2rem; font-weight: 900; color: #22d3ee; letter-spacing: 3px; }
        .inv-sub { font-size: .78rem; color: rgba(255,255,255,.45); letter-spacing: 4px; text-transform: uppercase; margin-top: 2px; }

        /* Meta strip */
        .inv-meta {
            padding: 18px 40px;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            gap: 36px;
            flex-wrap: wrap;
        }
        .meta-item { display: flex; flex-direction: column; gap: 2px; }
        .meta-label { font-size: .7rem; color: #64748b; text-transform: uppercase; letter-spacing: .6px; font-weight: 600; }
        .meta-value { font-size: .9rem; font-weight: 700; color: #1e293b; }
        .meta-value.accent { color: #0ea5e9; font-size: 1rem; }
        .status-chip {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 20px;
            font-size: .78rem;
            font-weight: 700;
            background: #dcfce7;
            color: #15803d;
        }

        /* Info grid */
        .info-grid { display: grid; grid-template-columns: 1fr 1fr; }
        .info-block { padding: 24px 40px; border-bottom: 1px solid #e2e8f0; }
        .info-block:first-child { border-right: 1px solid #e2e8f0; }
        .info-block-title {
            font-size: .7rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 1.2px;
            color: #22d3ee;
            margin-bottom: 14px;
            padding-bottom: 8px;
            border-bottom: 2px solid #e0f2fe;
        }
        .info-row { display: flex; gap: 8px; margin-bottom: 7px; font-size: .87rem; line-height: 1.4; }
        .info-label { color: #64748b; min-width: 90px; flex-shrink: 0; font-size: .82rem; }

        /* Items table */
        .items-table { width: 100%; border-collapse: collapse; font-size: .88rem; }
        .items-table thead tr { background: #f1f5f9; }
        .items-table thead th {
            padding: 13px 16px;
            font-size: .72rem;
            text-transform: uppercase;
            letter-spacing: .6px;
            color: #475569;
            font-weight: 700;
            border-bottom: 2px solid #e2e8f0;
        }
        .items-table tbody tr { border-bottom: 1px solid #f1f5f9; }
        .items-table td { padding: 14px 16px; vertical-align: top; }
        .product-name { font-weight: 600; color: #1e293b; margin-bottom: 2px; }
        .product-brand { font-size: .77rem; color: #94a3b8; }
        .items-table tfoot td {
            padding: 16px;
            border-top: 2px solid #e2e8f0;
            background: #f8fafc;
        }
        .total-label { font-weight: 600; color: #475569; font-size: .9rem; }
        .total-amount { font-size: 1.3rem; font-weight: 900; color: #0ea5e9; }
        .tc { text-align: center; }
        .tr { text-align: right; }

        /* Footer */
        .inv-footer {
            padding: 24px 40px;
            text-align: center;
            background: #f8fafc;
        }
        .thank-you { font-size: 1rem; font-weight: 700; color: #1e293b; margin-bottom: 6px; }
        .footer-note { font-size: .8rem; color: #64748b; line-height: 1.7; }

        /* Loading overlay */
        #pdfOverlay {
            display: none;
            position: fixed; inset: 0;
            background: rgba(0,0,0,.6);
            z-index: 9999;
            justify-content: center;
            align-items: center;
            flex-direction: column;
            gap: 16px;
            color: #fff;
            font-size: 1rem;
            font-weight: 600;
        }
        .spinner {
            width: 44px; height: 44px;
            border: 4px solid rgba(255,255,255,.2);
            border-top-color: #22d3ee;
            border-radius: 50%;
            animation: spin .8s linear infinite;
        }
        @keyframes spin { to { transform: rotate(360deg); } }

        /* ---- Print styles ---- */
        @media print {
            .no-print { display: none !important; }
            body { background: #fff; }
            .page-wrap { max-width: 100%; margin: 0; padding: 0; }
            .invoice-box { border-radius: 0; box-shadow: none; }
            .inv-header { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
            .info-block-title { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
            .items-table thead tr { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
            @page { margin: 10mm; size: A4; }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:HiddenField ID="hfMaDH" runat="server" />

        <!-- Toolbar -->
        <div class="actions-bar no-print">
            <div class="inner">
                <span class="brand">TMT Store</span>
                <button type="button" class="btn-act btn-print" onclick="window.print()">🖨️ In hoá đơn</button>
                <button type="button" class="btn-act btn-download" id="btnDownload" onclick="downloadPDF()">📥 Tải PDF</button>
                <a href="javascript:history.back()" class="btn-act btn-back">← Quay lại</a>
            </div>
        </div>

        <!-- Invoice content -->
        <div class="page-wrap">
            <div class="invoice-box" id="invoiceContent">
                <asp:Literal ID="litInvoice" runat="server" />
            </div>
        </div>
    </form>

    <!-- PDF loading overlay -->
    <div id="pdfOverlay" class="no-print">
        <div class="spinner"></div>
        <div>Đang tạo file PDF, vui lòng chờ...</div>
    </div>

    <!-- CDN libraries for PDF generation -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"
            crossorigin="anonymous" referrerpolicy="no-referrer"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"
            crossorigin="anonymous" referrerpolicy="no-referrer"></script>
    <script>
        var _maDH = document.getElementById('<%= hfMaDH.ClientID %>').value;

        function downloadPDF() {
            var btn = document.getElementById('btnDownload');
            var overlay = document.getElementById('pdfOverlay');
            overlay.style.display = 'flex';
            btn.disabled = true;

            html2canvas(document.getElementById('invoiceContent'), {
                scale: 2,
                useCORS: true,
                logging: false,
                backgroundColor: '#ffffff',
                windowWidth: 900
            }).then(function (canvas) {
                var jspdf = window.jspdf;
                var pdf = new jspdf.jsPDF('p', 'mm', 'a4');
                var pdfW = pdf.internal.pageSize.getWidth();
                var pdfH = pdf.internal.pageSize.getHeight();
                var imgW = pdfW;
                var imgH = (canvas.height * imgW) / canvas.width;

                var heightLeft = imgH;
                var position = 0;

                pdf.addImage(canvas.toDataURL('image/png'), 'PNG', 0, position, imgW, imgH);
                heightLeft -= pdfH;

                while (heightLeft > 0) {
                    position = heightLeft - imgH;
                    pdf.addPage();
                    pdf.addImage(canvas.toDataURL('image/png'), 'PNG', 0, position, imgW, imgH);
                    heightLeft -= pdfH;
                }

                pdf.save('HoaDon_' + _maDH + '.pdf');
                overlay.style.display = 'none';
                btn.disabled = false;
            }).catch(function () {
                overlay.style.display = 'none';
                btn.disabled = false;
                alert('Không thể tạo PDF tự động.\nVui lòng dùng nút "In hoá đơn" (Ctrl+P) rồi chọn "Lưu dưới dạng PDF".');
            });
        }
    </script>
</body>
</html>
