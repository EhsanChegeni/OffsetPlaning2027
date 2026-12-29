-- ============================================================
-- IntegrationDB :: Tadvin.vw_CardBoardTypes
-- منبع: TFMIS.dbo.SaleCardboardType
-- مصرف در Sp_OffsetPrintOrder (برگه کار frmJobTicket):
--   IdCardBoardType = SaleDetailCNSHeder.CardBoardType
--   MoghvaMasrafi   = Fdesc (نوع مقوای مصرفی)
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_CardBoardTypes]
AS
SELECT
    CAST(t.IdCardBoardType AS TINYINT) AS IdCardBoardType,  -- کد نوع مقوا
    CAST(t.Fdesc AS NVARCHAR(50)) AS MoghvaMasrafi -- مقوای مصرفی
FROM TFMIS.dbo.SaleCardboardType AS t;
GO
