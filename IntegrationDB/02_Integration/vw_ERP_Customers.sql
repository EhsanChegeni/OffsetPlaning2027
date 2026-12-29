-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_Customers
-- ستون‌های قدیمی حفظ شده‌اند + ستون‌های نهایی افست Section=2
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_Customers]
AS
SELECT
    CAST(CustomerId AS INT) AS CustomerId,
    CAST(CustomerName AS NVARCHAR(500)) AS CustomerName,
    CAST(CustomerDescription AS NVARCHAR(500)) AS CustomerDescription,
    CAST(IsActive AS BIT) AS IsActive
FROM [Tadvin].[vw_Customers];
GO
