-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_OrderItemSpecs
-- ستون‌های قدیمی حفظ شده‌اند + ستون‌های نهایی افست Section=2
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_OrderItemSpecs]
AS
SELECT
    CAST(OrderYear AS SMALLINT) AS OrderYear,
    CAST(CompanyId AS SMALLINT) AS CompanyId,
    CAST(DocumentType AS TINYINT) AS DocumentType,
    CAST(OrderNo AS INT) AS OrderNo,
    CAST(OrderRow AS INT) AS OrderRow,
    CAST(MouldNo AS DECIMAL(18, 4)) AS MouldNo,
    CAST(WidthSheet AS FLOAT) AS WidthSheet,
    CAST(LengthSheet AS FLOAT) AS LengthSheet,
    CAST(SurfaceSheet AS DECIMAL(18, 4)) AS SurfaceSheet,
    CAST(JointTypeId AS NVARCHAR(10)) AS JointTypeId,
    CAST(IdPrint AS NVARCHAR(50)) AS IdPrint,
    CAST(IngratType AS NVARCHAR(100)) AS IngratType,
    CAST(WindowPatchCount AS INT) AS WindowPatchCount,
    CAST(CardBoardType AS TINYINT) AS CardBoardType,
    CAST(Color1 AS NVARCHAR(50)) AS Color1,
    CAST(Color2 AS NVARCHAR(50)) AS Color2,
    CAST(Color3 AS NVARCHAR(50)) AS Color3,
    CAST(Color4 AS NVARCHAR(50)) AS Color4,
    CAST(Color5 AS NVARCHAR(50)) AS Color5,
    CAST(ColorQty AS INT) AS ColorQty,
    CAST(BargQty AS DECIMAL(18, 4)) AS BargQty,
    CAST(BottomDoorSize AS DECIMAL(18, 4)) AS BottomDoorSize,
    CAST(HeightLineSize AS DECIMAL(18, 4)) AS HeightLineSize,
    CAST(Edgesheet AS DECIMAL(18, 4)) AS Edgesheet,
    CAST(ingratFact AS DECIMAL(18, 4)) AS ingratFact,
    CAST(NesbatBoresh AS DECIMAL(18, 4)) AS NesbatBoresh,
    CAST(TirajMachine AS DECIMAL(18, 4)) AS TirajMachine,
    CAST(MouldNoMakus AS SMALLINT) AS MouldNoMakus,
    CAST(PackageQty AS DECIMAL(18, 4)) AS PackageQty,
    CAST(PaletQty AS DECIMAL(18, 4)) AS PaletQty
FROM [Tadvin].[vw_OrderItemSpecs];
GO
