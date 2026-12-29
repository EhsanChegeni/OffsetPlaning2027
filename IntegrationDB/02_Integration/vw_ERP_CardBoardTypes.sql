-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_CardBoardTypes
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_CardBoardTypes]
AS
SELECT
    CAST(IdCardBoardType AS TINYINT) AS IdCardBoardType,
    CAST(MoghvaMasrafi AS NVARCHAR(50)) AS MoghvaMasrafi
FROM [Tadvin].[vw_CardBoardTypes];
GO
