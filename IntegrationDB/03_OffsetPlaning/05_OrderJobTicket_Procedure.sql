-- ============================================================
-- OffsetPlaning :: Stored Procedure برگه کار سفارشنامه (پرینت سفارشنامه)
-- مبنا: frmJobTicket WinForms افست + Sp_OffsetPrintOrder در MISTEST
-- فقط خواندنی؛ خروجی یک ردیف برای (سال مالی، شماره سفارش، کد محصول).
-- منبع: ویوهای IntegrationDB.Integration.vw_ERP_* (بخش ۲ = افست)
-- اجرا روی سرور تست 172.20.20.12 و دیتابیس OffsetPlaning
-- ============================================================
USE [OffsetPlaning];
GO

CREATE OR ALTER PROC [dbo].[Sp_OrderJobTicket]
    @SaleYear INT,
    @DocNumber INT,
    @ItemNo NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET @ItemNo = LTRIM(RTRIM(@ItemNo));

    SELECT TOP (1)
        CAST(h.OrderYear AS INT) AS SaleYear,
        CAST(sd.OrderNo AS INT) AS DocNumber,
        CAST(sd.OrderRow AS INT) AS DocRow,
        CAST(sd.DocDate AS NVARCHAR(10)) AS DocDate,
        CAST(sd.CustomerId AS INT) AS Customer,
        CAST(sd.ProductId AS NVARCHAR(50)) AS ItemNo,
        CAST(sd.Quantity AS DECIMAL(18, 4)) AS TotalQty,
        CAST(sd.OrderReferenceNo AS INT) AS OrderNo,
        CAST(sd.OrderRow AS INT) AS OrderRow,
        CAST(sd.RqstNo AS INT) AS RqstNo,
        CAST(ISNULL(sd.AdaptedQuantity, 0) AS DECIMAL(18, 4)) AS AdaptQty,
        CAST(h.DocumentDate AS NVARCHAR(10)) AS OrderDate,
        CAST(p.ProductName AS NVARCHAR(200)) AS ProductName,
        CAST(p.MouldCode AS NVARCHAR(100)) AS QalebNo,
        CAST(p.PrintCartNo AS NVARCHAR(100)) AS PrintCartNo,
        CAST(p.DesignPackageNo AS NVARCHAR(100)) AS DesignPackageNo,
        CAST(p.MapNo AS FLOAT) AS MapNo,
        CAST(s2.PackageType AS NVARCHAR(200)) AS PackageType,
        CAST(s1.MoghvaBrand AS NVARCHAR(200)) AS MoghvaBrand,
        CAST(sdc.PackageQty AS FLOAT) AS PackageQty,
        CAST(sdc.PaletQty AS FLOAT) AS PaletQty,
        CAST(sdc.LengthSheet AS FLOAT) AS LengthSheet,
        CAST(sdc.WidthSheet AS FLOAT) AS WidthSheet,
        CAST(sdc.MouldNo AS DECIMAL(18, 4)) AS MouldNo,
        CAST(sdc.BargQty AS DECIMAL(18, 4)) AS BargQty,
        CAST(sdc.NesbatBoresh AS DECIMAL(18, 4)) AS NesbatBoresh,
        CAST(sdc.TirajMachine AS DECIMAL(18, 4)) AS TirajMachine,
        CAST(sdc.MouldNoMakus AS INT) AS MouldNoMakus,
        CAST(sdc.BottomDoorSize AS DECIMAL(18, 4)) AS BottomDoorSize,
        CAST(sdc.HeightLineSize AS DECIMAL(18, 4)) AS HeightLineSize,
        CAST(sdc.Edgesheet AS DECIMAL(18, 4)) AS Edgesheet,
        CAST(sdc.ingratFact AS FLOAT) AS ingratFact,
        CAST(c.CustomerName AS NVARCHAR(500)) AS CustomerName,
        CAST(h.IssueDate AS NVARCHAR(10)) AS IssuDate,
        CAST(h.AdersIssu AS NVARCHAR(1000)) AS AdersIssu,
        CAST(CASE WHEN ISNULL(h.Organ, '') = '2' THEN N'دارد' ELSE N'ندارد' END AS NVARCHAR(20)) AS Nezarat,
        CAST(h.BillNo AS NVARCHAR(20)) AS BillNo,
        CAST(ISNULL(h.VendorSite, 0) AS FLOAT) AS VendorSite,
        CAST(h.MaterialNo AS NVARCHAR(10)) AS MaterialNo,
        CAST(h.OrganNo AS NVARCHAR(50)) AS OrganNo,
        CAST(CASE
                 WHEN ISNULL(st.PrintCount, 0) = 1 THEN N'جدید'
                 WHEN ISNULL(st.PrintCount, 0) > 1 THEN N'تکراری بدون اصلاح'
                 ELSE N''
             END AS NVARCHAR(50)) AS StatusProduct,
        CAST(cbt.MoghvaMasrafi AS NVARCHAR(200)) AS MoghvaMasrafi,
        CAST(im.Chapkhane AS NVARCHAR(200)) AS Chapkhane,
        CAST(it.Geramaj AS INT) AS Geramaj,
        CAST(ISNULL(pc.UpColor, 0) AS DECIMAL(18, 4)) AS UpColor,
        CAST(ISNULL(pc.DownColor, 0) AS DECIMAL(18, 4)) AS DownColor,
        CAST(ISNULL(pc.Varnished, 0) AS BIT) AS Varnished,
        CAST(ISNULL(pc.Lithography, 0) AS BIT) AS Lithography,
        CAST(ISNULL(pc.FittingBox, 0) AS BIT) AS FittingBox,
        CAST(ISNULL(pc.Gold, 0) AS BIT) AS Gold,
        CAST(ISNULL(pc.silver, 0) AS BIT) AS silver,
        CAST(ISNULL(pc.LocalVarnished, 0) AS BIT) AS LocalVarnished,
        CAST(ISNULL(pc.DiCut, 0) AS BIT) AS DiCut,
        CAST(ISNULL(pc.uv, 0) AS BIT) AS uv,
        CAST(ISNULL(pc.LocalUV, 0) AS BIT) AS LocalUV,
        CAST(ISNULL(pc.Cellophane, 0) AS BIT) AS Cellophane,
        CAST(ISNULL(pc.Windowich, 0) AS BIT) AS Windowich,
        CAST(ISNULL(pc.QalebSazi, 0) AS BIT) AS QalebSazi,
        CAST(ISNULL(pc.OutstandingDiCut, 0) AS BIT) AS OutstandingDiCut,
        CAST(jt.JointTypeName AS NVARCHAR(200)) AS JoinType,
        CAST(m1.Fdesc AS NVARCHAR(50)) AS Color1,
        CAST(m2.Fdesc AS NVARCHAR(50)) AS Color2,
        CAST(m3.Fdesc AS NVARCHAR(50)) AS Color3,
        CAST(m4.Fdesc AS NVARCHAR(50)) AS Color4,
        CAST(m5.Fdesc AS NVARCHAR(50)) AS Color5,
        CAST(m5.Fdesc AS NVARCHAR(50)) AS Color6
    FROM IntegrationDB.Integration.vw_ERP_Orders AS h
    INNER JOIN IntegrationDB.Integration.vw_ERP_OrderItems AS sd
        ON sd.OrderYear = h.OrderYear
       AND sd.CompanyId = h.CompanyId
       AND sd.DocumentType = h.DocumentType
       AND sd.OrderNo = h.OrderNo
       AND sd.SectionId = h.SectionId
       AND sd.Store = h.Store
    LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderItemSpecs AS sdc
        ON sdc.OrderYear = sd.OrderYear
       AND sdc.CompanyId = sd.CompanyId
       AND sdc.DocumentType = sd.DocumentType
       AND sdc.OrderNo = sd.OrderNo
       AND sdc.OrderRow = sd.OrderRow
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Products AS p
        ON p.ProductId = sd.ProductId
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Customers AS c
        ON c.CustomerId = sd.CustomerId
    LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderItemSubject1 AS s1
        ON s1.IdSubject1 = sd.Subject1
    LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderItemSubject2 AS s2
        ON s2.IdSubject2 = sd.Subject2
    LEFT JOIN IntegrationDB.Integration.vw_ERP_CardBoardTypes AS cbt
        ON cbt.IdCardBoardType = sdc.CardBoardType
    LEFT JOIN IntegrationDB.Integration.vw_ERP_IngratTypes AS it
        ON it.IdIngrat = sdc.IngratType
    LEFT JOIN IntegrationDB.Integration.vw_ERP_IngratModels AS im
        ON im.IdIngratModel = sdc.WindowPatchCount
    LEFT JOIN IntegrationDB.Integration.vw_ERP_PrintCards AS pc
        ON pc.IdPrint = p.PrintCartNo
    LEFT JOIN IntegrationDB.Integration.vw_ERP_JointTypes AS jt
        ON LTRIM(RTRIM(jt.JointTypeId)) = LTRIM(RTRIM(sdc.JointTypeId))
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Models AS m1
        ON m1.IdModel = TRY_CAST(LTRIM(RTRIM(sdc.Color1)) AS SMALLINT)
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Models AS m2
        ON m2.IdModel = TRY_CAST(LTRIM(RTRIM(sdc.Color2)) AS SMALLINT)
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Models AS m3
        ON m3.IdModel = TRY_CAST(LTRIM(RTRIM(sdc.Color3)) AS SMALLINT)
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Models AS m4
        ON m4.IdModel = TRY_CAST(LTRIM(RTRIM(sdc.Color4)) AS SMALLINT)
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Models AS m5
        ON m5.IdModel = TRY_CAST(LTRIM(RTRIM(sdc.Color5)) AS SMALLINT)
    OUTER APPLY (
        SELECT COUNT(*) AS PrintCount
        FROM IntegrationDB.Integration.vw_ERP_OrderItems AS i2
        WHERE i2.DocumentType = 62
          AND i2.ProductId = sd.ProductId
          AND i2.OrderRow = sd.OrderRow
          AND ISNULL(i2.DocDate, '') NOT LIKE '%/01/01'
    ) AS st
    WHERE h.DocumentType = 62
      AND h.SectionId = 2
      AND h.OrderYear = @SaleYear
      AND h.OrderNo = @DocNumber
      AND sd.ProductId = @ItemNo;
END
GO
