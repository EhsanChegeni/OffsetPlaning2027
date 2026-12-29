-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_OrderItemSubject2
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_OrderItemSubject2]
AS
SELECT
    CAST(IdSubject2 AS INT) AS IdSubject2,
    CAST(PackageType AS NVARCHAR(50)) AS PackageType
FROM [Tadvin].[vw_OrderItemSubject2];
GO
