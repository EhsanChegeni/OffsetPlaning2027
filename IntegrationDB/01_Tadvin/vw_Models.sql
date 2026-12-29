-- ============================================================
-- IntegrationDB :: Tadvin.vw_Models
-- منبع: TFMIS.dbo.Model
-- مصرف: مقدار Fdesc در Sp_OffsetPrintOrder برای Color1..Color5 برگه کار
-- (frmJobTicket) و در ویوی ScheduleInfo؛ IdModel کلید JOIN با
-- SaleDetailCNSHeder.Color1..Color5 است.
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_Models]
AS
SELECT
    CAST(m.IdModel AS SMALLINT) AS IdModel,   -- کد مدل/رنگ
    CAST(m.Fdesc AS NVARCHAR(50)) AS Fdesc -- نام مدل/رنگ
FROM TFMIS.dbo.Model AS m;
GO
