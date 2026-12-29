-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_IngratTypes
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_IngratTypes]
AS
SELECT
    CAST(IdIngrat AS NVARCHAR(100)) AS IdIngrat,
    CAST(Geramaj AS INT) AS Geramaj
FROM [Tadvin].[vw_IngratTypes];
GO
