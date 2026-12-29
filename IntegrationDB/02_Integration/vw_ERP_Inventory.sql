-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_Inventory
-- ستون‌های قدیمی حفظ شده‌اند + ستون‌های نهایی افست Section=2
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_Inventory]
AS
SELECT
    CAST(InventoryYear AS SMALLINT) AS InventoryYear,
    CAST(CompanyId AS SMALLINT) AS CompanyId,
    CAST(StoreId AS INT) AS StoreId,
    CAST(DocumentType AS TINYINT) AS DocumentType,
    CAST(DocumentNo AS INT) AS DocumentNo,
    CAST(DocumentRow AS INT) AS DocumentRow,
    CAST(DocumentDate AS NVARCHAR(10)) AS DocumentDate,
    CAST(OrderNo AS INT) AS OrderNo,
    CAST(ProductId AS VARCHAR(20)) AS ProductId,
    CAST(Quantity AS DECIMAL(18, 4)) AS Quantity,
    CAST(DocFdesc AS NVARCHAR(50)) AS DocFdesc,
    CAST(FormType AS SMALLINT) AS FormType,
    CAST(RqstNo AS INT) AS RqstNo
FROM [Tadvin].[vw_Inventory];
GO
