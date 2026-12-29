-- ============================================================
-- IntegrationDB :: Tadvin.vw_Products
-- منبع: TFMIS.dbo.ItemNo
-- ستون‌های قدیمی ویو در DB حفظ شده‌اند:
--   ProductId, ProductName, ProductDescription, MouldCode, ClicheCode, IsActive
-- ستون‌های مصرف‌شده در افست Section=2 (نام‌های تکراری با ستون قدیمی اضافه نشده‌اند):
--   ProductId     : کلید کالا (نام قدیمی؛ به جای IdItemNo)
--   ProductName   : شرح کالا (نام قدیمی؛ به جای ItemnoFdesc)
--   MouldCode     : شماره قالب (نام قدیمی؛ به جای QalebNo)
--   ItemGroup     : شرط ظرفیت Section=2 (ItemGroup like '8..%')
--   PrintCartNo   : Teknical (چاپ کارت و اتصال به PlanPrintColor/IdPrint)
--   DesignPackageNo : Subject10 (برگه کار frmJobTicket)
--   MapNo         : AvrageIssu (برگه کار frmJobTicket)
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_Products]
AS
SELECT
    CAST(RTRIM(p.IdItemNo) AS VARCHAR(20)) COLLATE DATABASE_DEFAULT AS ProductId, -- کد کالا (نام قدیمی)
    CAST(p.Fdesc AS NVARCHAR(200)) AS ProductName, -- شرح کالا
    CAST(p.Ldesc AS NVARCHAR(1000)) AS ProductDescription, -- توضیحات کالا
    CAST(p.OrderDot AS NVARCHAR(100)) AS MouldCode, -- شماره قالب (نام قدیمی)
    CAST(p.PrimeryCod AS NVARCHAR(20)) AS ClicheCode, -- کد کلیشه
    CAST(ISNULL(p.Active, 0) AS BIT) AS IsActive,                -- فعال است یا نه
    CAST(RTRIM(p.ItemGroup) AS NVARCHAR(6)) AS ItemGroup, -- گروه کالا
    CAST(RTRIM(p.Teknical) AS NVARCHAR(100)) AS PrintCartNo, -- کارت چاپ
    CAST(p.Subject10 AS NVARCHAR(100)) AS DesignPackageNo, -- شماره بسته طراحی
    CAST(p.AvrageIssu AS DECIMAL(18, 4)) AS MapNo                -- MapNo برگه کار
FROM TFMIS.dbo.ItemNo AS p;
GO
