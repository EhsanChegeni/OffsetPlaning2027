-- ============================================================
-- IntegrationDB :: Tadvin.vw_OrderItems
-- منبع: TFMIS.dbo.SaleDetail
-- ستون‌های قدیمی ویو در DB حفظ شده‌اند:
--   OrderYear, CompanyId, DocumentType, OrderNo, OrderRow, ProductId, CustomerId,
--   SectionId, Quantity, AdaptedQuantity, OrderReferenceNo
-- ستون‌های مصرف‌شده در افست Section=2 (نام‌های تکراری با ستون قدیمی اضافه نشده‌اند):
--   Store، DocDate، RqstNo (شماره قرارداد داشبورد)، UnitPrice (ReturnOrderItemList/frmMTW1)،
--   Subject1، Subject2
-- OrderNo قدیمی برابر DocNumber است و OrderReferenceNo برابر SaleDetail.OrderNo.
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_OrderItems]
AS
SELECT
    CAST(d.SaleYear AS SMALLINT) AS OrderYear,            -- سال مالی (نام قدیمی)
    CAST(d.Compani AS SMALLINT) AS CompanyId,             -- کد شرکت
    CAST(d.DocType AS TINYINT) AS DocumentType,           -- نوع سند
    CAST(d.DocNumber AS INT) AS OrderNo,                  -- شماره سند/سفارش (نام قدیمی)
    CAST(d.DocRow AS INT) AS OrderRow,                    -- ردیف سند
    CAST(RTRIM(d.ItemNo) AS VARCHAR(20)) COLLATE DATABASE_DEFAULT AS ProductId, -- کد کالا
    CAST(d.Customer AS INT) AS CustomerId,                -- کد مشتری
    CAST(d.Section AS INT) AS SectionId,                  -- بخش (2 = افست)
    CAST(d.TotalQty AS DECIMAL(18, 4)) AS Quantity,       -- تیراژ سفارش
    CAST(d.AdaptQty AS DECIMAL(18, 4)) AS AdaptedQuantity,-- مقدار تعدیل‌شده ردیف
    CAST(d.OrderNo AS INT) AS OrderReferenceNo,           -- شماره سفارش مرجع (SaleDetail.OrderNo)
    CAST(d.Store AS INT) AS Store,                        -- کد انبار
    CAST(d.DocDate AS NVARCHAR(10)) AS DocDate, -- تاریخ سند
    CAST(d.RqstNo AS INT) AS RqstNo,                      -- شماره درخواست/قرارداد داشبورد
    CAST(d.UnitPrice AS DECIMAL(18, 4)) AS UnitPrice,     -- قیمت واحد (تشخیص محصول در frmMTW1)
    CAST(d.Subject1 AS INT) AS Subject1,                  -- کد موضوع ۱ (برند ورق/مقوا)
    CAST(d.Subject2 AS INT) AS Subject2                   -- کد موضوع ۲ (بسته‌بندی)
FROM TFMIS.dbo.SaleDetail AS d;
GO
