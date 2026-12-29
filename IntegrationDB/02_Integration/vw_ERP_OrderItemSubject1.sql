-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_OrderItemSubject1
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_OrderItemSubject1]
AS
SELECT
    CAST(IdSubject1 AS INT) AS IdSubject1,
    CAST(MoghvaBrand AS NVARCHAR(40)) AS MoghvaBrand
FROM [Tadvin].[vw_OrderItemSubject1];
GO
