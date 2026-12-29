-- ============================================================
-- IntegrationDB :: Tadvin.vw_IngratModels
-- منبع: TFMIS.dbo.SaleIngratModel
-- مصرف در Sp_OffsetPrintOrder (برگه کار frmJobTicket):
--   IdIngratModel = SaleDetailCNSHeder.WindowPatchCount
--   Chapkhane     = FDesc (شرح چاپخانه/امانی)
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_IngratModels]
AS
SELECT
    CAST(m.IdIngratModel AS NVARCHAR(10)) AS IdIngratModel, -- کد مدل ترکیب/چاپ
    CAST(m.FDesc AS NVARCHAR(60)) AS Chapkhane -- نام چاپخانه
FROM TFMIS.dbo.SaleIngratModel AS m;
GO
