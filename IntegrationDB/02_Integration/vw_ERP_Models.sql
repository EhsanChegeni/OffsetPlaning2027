-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_Models
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_Models]
AS
SELECT
    CAST(IdModel AS SMALLINT) AS IdModel,
    CAST(Fdesc AS NVARCHAR(50)) AS Fdesc
FROM [Tadvin].[vw_Models];
GO
