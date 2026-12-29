-- ============================================================
-- IntegrationDB :: Tadvin.vw_OrderItemSubject2
-- منبع: TFMIS.dbo.SaleDetailSubject2
-- مصرف در افست Section=2 (روی SaleDetail.Subject2):
--   IdSubject2  : کلید JOIN با SaleDetail.Subject2
--   PackageType : Fdesc در برگه کار frmJobTicket
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_OrderItemSubject2]
AS
SELECT
    CAST(s.IdSubject2 AS INT) AS IdSubject2,        -- کد موضوع ۲
    CAST(s.Fdesc AS NVARCHAR(50)) AS PackageType -- نوع بسته‌بندی
FROM TFMIS.dbo.SaleDetailSubject2 AS s;
GO
