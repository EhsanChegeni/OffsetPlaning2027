-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_Users
-- لایهٔ سوییچ ERP (فعلاً Tadvin). برای راهکاران فقط این ویو عوض می‌شود.
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_Users]
AS
SELECT
    CAST(UserId AS BIGINT) AS UserId,
    CAST(FirstName AS NVARCHAR(100)) AS FirstName,
    CAST(LastName AS NVARCHAR(100)) AS LastName,
    CAST(CostCenterId AS INT) AS CostCenterId,
    CAST(BirthDate AS NVARCHAR(10)) AS BirthDate,
    CAST(ExitDate AS NVARCHAR(10)) AS ExitDate,
    CAST(SexId AS INT) AS SexId,
    CAST(SexName AS NVARCHAR(100)) AS SexName,
    CAST(JobId AS INT) AS JobId,
    CAST(JobName AS NVARCHAR(100)) AS JobName,
    CAST(CostCenterName AS NVARCHAR(200)) AS CostCenterName,
    CAST(IsActive AS BIT) AS IsActive
FROM [Tadvin].[vw_Users];
GO
