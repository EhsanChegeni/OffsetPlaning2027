-- ============================================================
-- IntegrationDB :: Tadvin.vw_Orders
-- منبع: TFMIS.dbo.SaleHeder
-- ستون‌های قدیمی ویو در DB حفظ شده‌اند:
--   OrderYear, CompanyId, DocumentType, OrderNo, CustomerId, SectionId, IssueDate, DocumentDate
-- ستون‌های مصرف‌شده در افست Section=2 (نام‌های تکراری با ستون قدیمی اضافه نشده‌اند):
--   Store، AdersIssu، Organ، OrganNo، BillNo، VendorSite (WeightOff)، MaterialNo (TimeIn)
-- (نام‌های VendorSite/MaterialNo/AdersIssu نام‌های نهایی Sp_OffsetPrintOrder و frmJobTicket هستند.)
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_Orders]
AS
SELECT
    CAST(h.SaleYear AS SMALLINT) AS OrderYear,            -- سال مالی (نام قدیمی)
    CAST(h.Compani AS SMALLINT) AS CompanyId,             -- کد شرکت
    CAST(h.DocType AS TINYINT) AS DocumentType,           -- نوع سند
    CAST(h.DocNumber AS INT) AS OrderNo,                  -- شماره سند/سفارش (نام قدیمی)
    CAST(h.Customer AS INT) AS CustomerId,                -- کد مشتری
    CAST(h.Section AS INT) AS SectionId,                  -- بخش (2 = افست)
    CAST(h.IssuDate AS NVARCHAR(10)) AS IssueDate, -- تاریخ صدور/تحویل
    CAST(h.DocDate AS NVARCHAR(10)) AS DocumentDate, -- تاریخ سند
    CAST(h.Store AS INT) AS Store,                        -- کد انبار
    CAST(h.AdersIssu AS NVARCHAR(1000)) AS AdersIssu, -- آدرس صدور
    CAST(h.Organ AS NVARCHAR(100)) AS Organ, -- کد/نوع سازمان
    CAST(h.OrganNo AS NVARCHAR(50)) AS OrganNo, -- شماره مجوز سازمان
    CAST(h.BillNo AS NVARCHAR(20)) AS BillNo, -- شماره بارنامه/صورتحساب
    CAST(h.WeightOff AS FLOAT) AS VendorSite,             -- وزن (VendorSite برگه کار)
    CAST(h.TimeIn AS NVARCHAR(10)) AS MaterialNo -- زمان ورود (MaterialNo برگه کار)
FROM TFMIS.dbo.SaleHeder AS h;
GO
