-- ============================================================
-- IntegrationDB :: Tadvin.vw_Inventory
-- منبع: TFMIS.dbo.InvDetail
-- ستون‌های قدیمی ویو در DB حفظ شده‌اند:
--   InventoryYear, CompanyId, StoreId, DocumentType, DocumentNo, DocumentRow,
--   DocumentDate, OrderNo, ProductId, Quantity
-- ستون‌های مصرف‌شده در افست Section=2:
--   ستون‌های قدیمی ویو همان نام‌های مصرفی افست هستند (InventoryYear, StoreId, DocumentType,
--   DocumentNo, DocumentRow, DocumentDate, ProductId, Quantity). ستون‌های جدید فقط DocFdesc،
--   FormType و RqstNo هستند.
--   DocFdesc نام نهایی ستون نوع سند در داشبورد/گرید ردیابی است (CASE روی DocType).
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_Inventory]
AS
SELECT
    CAST(v.InvYear AS SMALLINT) AS InventoryYear,         -- سال مالی (نام قدیمی)
    CAST(v.Compani AS SMALLINT) AS CompanyId,             -- کد شرکت
    CAST(v.Store AS INT) AS StoreId,                      -- کد انبار
    CAST(v.DocType AS TINYINT) AS DocumentType,           -- نوع سند انبار
    CAST(v.DocNumber AS INT) AS DocumentNo,               -- شماره سند
    CAST(v.DocRow AS INT) AS DocumentRow,                 -- ردیف سند
    CAST(v.DocDate AS NVARCHAR(10)) AS DocumentDate, -- تاریخ سند
    CAST(TRY_CAST(v.OrderNo AS INT) AS INT) AS OrderNo,   -- شماره سفارش
    CAST(RTRIM(v.ItemNo) AS VARCHAR(20)) COLLATE DATABASE_DEFAULT AS ProductId, -- کد کالا
    CAST(v.TotalQty AS DECIMAL(18, 4)) AS Quantity,       -- مقدار
    CAST(CASE
             WHEN v.DocType = 12 THEN N'رسید'
             WHEN v.DocType = 10 THEN N'اول دوره'
             WHEN v.DocType = 30 THEN N'حواله'
             WHEN v.DocType = 32 THEN N'برگشت از رسید'
             WHEN v.DocType = 18 THEN N'برگشت به انبار '
             ELSE N'ناشناخته'
         END AS NVARCHAR(50)) AS DocFdesc,                -- شرح نوع سند
    CAST(v.FormType AS SMALLINT) AS FormType,             -- نوع فرم
    CAST(v.RqstNo AS INT) AS RqstNo                       -- شماره درخواست/سفارش مرجع
FROM TFMIS.dbo.InvDetail AS v;
GO
