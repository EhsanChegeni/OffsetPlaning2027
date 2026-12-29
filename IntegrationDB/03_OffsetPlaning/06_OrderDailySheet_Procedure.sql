-- ============================================================
-- OffsetPlaning :: Stored Procedure تعداد برگ روز جاری (KPI بالای /Orders)
-- مبنا: SelectDailySheet در frmOrders افست (جمع MoghavaQty برای تاریخ امروز)
-- برای بخش افست: Section = @Section و Store IN (6,7) و DocumentType = 62
-- خروجی: یک ستون TodaySheet (جمع تعداد برگ)
-- ============================================================
USE [OffsetPlaning];
GO

CREATE OR ALTER PROC [dbo].[Sp_OrderDailySheet]
    @SaleYear INT,
    @Section INT,
    @Date NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH RowsToday AS (
        SELECT DISTINCT
            CAST(h.OrderNo AS INT) AS DocNumber,
            CAST(sd.ProductId AS VARCHAR(20)) AS ItemNo,
            CAST(sd.OrderRow AS INT) AS OrderRow,
            CAST(CAST(sd.Quantity + ISNULL(oa.AdaptQty, 0) AS INT)
                / ISNULL(NULLIF(ISNULL(sdc.MouldNo, 1)
                / ISNULL(CASE WHEN ISNULL(sdc.NesbatBoresh, 0) = 0 THEN 1 ELSE CAST(sdc.NesbatBoresh AS INT) END, 1), 0), 1)
                AS DECIMAL(18, 4)) AS MoghavaQty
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
        LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderAdaptations AS oa
            ON oa.SaleYear = sd.OrderYear
           AND oa.SectionId = @Section
           AND oa.OrderNo = sd.OrderNo
           AND oa.ItemNo = sd.ProductId
           AND oa.RqstRow = sd.OrderRow
        WHERE h.DocumentType = 62
          AND h.Store IN (6, 7)
          AND h.OrderYear = @SaleYear
          AND h.SectionId = @Section
          AND h.DocumentDate = @Date
    )
    SELECT CAST(ISNULL(SUM(MoghavaQty), 0) AS INT) AS TodaySheet
    FROM RowsToday;
END
GO
