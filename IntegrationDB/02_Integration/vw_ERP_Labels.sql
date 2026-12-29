-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_Labels
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_Labels]
AS
SELECT
    CAST(LabelId AS INT) AS LabelId,
    CAST(OrderNo AS INT) AS OrderNo,
    CAST(OrderRow AS INT) AS OrderRow,
    CAST(PackageQty AS INT) AS PackageQty,
    CAST(PalletQty AS INT) AS PalletQty,
    CAST(LabelQty AS INT) AS LabelQty,
    CAST(SectionId AS INT) AS SectionId,
    CAST(SavedDate AS DATE) AS SavedDate,
    CAST(IsRevoked AS BIT) AS IsRevoked
FROM [Tadvin].[vw_Labels];
GO
