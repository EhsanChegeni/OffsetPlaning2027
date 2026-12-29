-- ============================================================
-- IntegrationDB :: Tadvin.vw_IngratTypes
-- منبع: TFMIS.dbo.PrdIngratType
-- مصرف در افست Section=2:
--   IdIngrat : کلید اتصال (SaleDetailCNSHeder.IngratType)
--   Geramaj  : مقدار LayerType (نام نهایی در Sp_OffsetPrintOrder و frmJobTicket)
-- Fdesc، Ldesc، EXterLayer، InterLayer، FloatType و IngratModel در کد/فرم/فیلتر/گزارش افست مصرفی ندارند.
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_IngratTypes]
AS
SELECT
    CAST(t.IdIngrat AS NVARCHAR(100)) AS IdIngrat, -- کد نوع ترکیب/ورق
    CAST(t.LayerType AS INT) AS Geramaj             -- گرماژ ورق
FROM TFMIS.dbo.PrdIngratType AS t;
GO
