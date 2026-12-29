-- ============================================================
-- IntegrationDB :: Tadvin.vw_OrderItemSubject1
-- منبع: TFMIS.dbo.SaleDetailSubject1
-- مصرف در افست Section=2 (روی SaleDetail.Subject1):
--   IdSubject1  : کلید JOIN با SaleDetail.Subject1
--   MoghvaBrand : Fdesc (نام نهایی برگه کار frmJobTicket؛ ستون Fdesc فقط یک بار می‌آید)
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_OrderItemSubject1]
AS
SELECT
    CAST(s.IdSubject1 AS INT) AS IdSubject1,           -- کد موضوع ۱
    CAST(s.Fdesc AS NVARCHAR(40)) AS MoghvaBrand -- برند ورق/مقوا
FROM TFMIS.dbo.SaleDetailSubject1 AS s;
GO
