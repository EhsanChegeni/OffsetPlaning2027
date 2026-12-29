-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_JointTypes
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_JointTypes]
AS
SELECT
    CAST(JointTypeId AS NVARCHAR(10)) AS JointTypeId,
    CAST(JointTypeName AS NVARCHAR(100)) AS JointTypeName
FROM [Tadvin].[vw_JointTypes];
GO
