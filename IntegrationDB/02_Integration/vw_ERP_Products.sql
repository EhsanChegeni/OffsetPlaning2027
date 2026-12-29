-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_Products
-- ستون‌های قدیمی حفظ شده‌اند + ستون‌های نهایی افست Section=2
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_Products]
AS
SELECT
    CAST(ProductId AS VARCHAR(20)) AS ProductId,
    CAST(ProductName AS NVARCHAR(200)) AS ProductName,
    CAST(ProductDescription AS NVARCHAR(1000)) AS ProductDescription,
    CAST(MouldCode AS NVARCHAR(100)) AS MouldCode,
    CAST(ClicheCode AS NVARCHAR(20)) AS ClicheCode,
    CAST(IsActive AS BIT) AS IsActive,
    CAST(ItemGroup AS NVARCHAR(6)) AS ItemGroup,
    CAST(PrintCartNo AS NVARCHAR(100)) AS PrintCartNo,
    CAST(DesignPackageNo AS NVARCHAR(100)) AS DesignPackageNo,
    CAST(MapNo AS DECIMAL(18, 4)) AS MapNo
FROM [Tadvin].[vw_Products];
GO
