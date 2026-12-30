-- ============================================================
-- OffsetPlaning :: Stored Procedure فهرست سفارش‌های فروش صفحهٔ /Orders
-- صفحهٔ frmOrders (افست) در WinForms مبنا است.
-- صفحه‌بندی سمت سرور است: @CurrentRow (offset، از صفر) و @PageSize.
-- هر ردیف خروجی ستون TotalItem (تعداد کل ردیف‌ها بعد از فیلتر و بدون صفحه‌بندی) را دارد.
-- مرتب‌سازی و فیلتر سمت سرور است:
--   @SortColumn فقط یکی از نام‌های مجاز: DocNumber، ItemNo، ItemnoFdesc، RemainDays
--   @SortDirection: asc یا desc
--   @FilterDocNumber، @FilterItemNo، @FilterItemnoFdesc: جستجوی «شامل باشد»
-- اجرا روی سرور تست 172.20.20.12 و دیتابیس OffsetPlaning (پس از ویوهای IntegrationDB)
-- اسکریپت idempotent است (CREATE OR ALTER).
-- ============================================================
USE [OffsetPlaning];
GO

CREATE OR ALTER PROC [dbo].[Sp_OrderList]
    @SaleYear INT,
    @Section INT,
    @StartDate NVARCHAR(10),
    @EndDate NVARCHAR(10),
    @CurrentRow INT = 0,
    @PageSize INT = 20,
    @SortColumn NVARCHAR(30) = NULL,
    @SortDirection NVARCHAR(4) = 'asc',
    @FilterDocNumber NVARCHAR(50) = NULL,
    @FilterItemNo NVARCHAR(50) = NULL,
    @FilterItemnoFdesc NVARCHAR(200) = NULL,
    @FilterStatus NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @CurrentRow < 0 SET @CurrentRow = 0;
    IF @PageSize <= 0 SET @PageSize = 20;
    IF @SortDirection IS NULL OR @SortDirection <> 'desc' SET @SortDirection = 'asc';
    SET @FilterDocNumber = NULLIF(LTRIM(RTRIM(@FilterDocNumber)), '');
    SET @FilterStatus = NULLIF(LOWER(LTRIM(RTRIM(@FilterStatus))), '');
    SET @FilterItemNo = NULLIF(LTRIM(RTRIM(@FilterItemNo)), '');
    SET @FilterItemnoFdesc = NULLIF(LTRIM(RTRIM(@FilterItemnoFdesc)), '');

    ;WITH OrderRows AS (
        SELECT DISTINCT
            CAST(h.OrderYear AS INT) AS SaleYear,
            CAST(h.SectionId AS INT) AS Section,
            CAST(h.Store AS INT) AS Store,
            CAST(h.DocumentType AS INT) AS DocType,
            CAST(h.OrderNo AS INT) AS DocNumber,
            CAST(p.ProductName AS NVARCHAR(200)) AS ItemnoFdesc,
            CAST(h.DocumentDate AS NVARCHAR(10)) AS DocDate,
            CAST(sd.ProductId AS VARCHAR(20)) AS ItemNo,
            CAST(sd.Quantity AS DECIMAL(18, 4)) AS OrderQty,
            CAST(h.IssueDate AS NVARCHAR(10)) AS IssuDate,
            CAST(c.CustomerName AS NVARCHAR(500)) AS CustomerName,
            CAST(sdc.LengthSheet AS FLOAT) AS LengthSheet,
            CAST(sdc.WidthSheet AS FLOAT) AS WidthSheet,
            CAST(p.MouldCode AS NVARCHAR(100)) AS QalebNo,
            CAST(p.PrintCartNo AS NVARCHAR(100)) AS IdPrint,
            CAST(CAST(sd.Quantity + ISNULL(oa.AdaptQty, 0) AS INT)
                / ISNULL(NULLIF(ISNULL(sdc.MouldNo, 1)
                / ISNULL(CASE WHEN ISNULL(sdc.NesbatBoresh, 0) = 0 THEN 1 ELSE CAST(sdc.NesbatBoresh AS INT) END, 1), 0), 1)
                AS DECIMAL(18, 4)) AS MoghavaQty,
            CAST(sdc.ColorQty AS INT) AS ColorQty,
            CAST(ISNULL(oa.AdaptQty, 0) AS DECIMAL(18, 4)) AS AdaptQty,
            CAST((CASE WHEN sdc.MouldNoMakus IS NULL THEN 1 WHEN sdc.MouldNoMakus = 0 THEN 1 ELSE sdc.MouldNoMakus END)
                * (CASE WHEN sdc.NesbatBoresh IS NULL THEN sdc.MouldNo ELSE sdc.MouldNo / sdc.NesbatBoresh END)
                AS DECIMAL(18, 4)) AS MouldNo,
            CAST(ISNULL(inv.TotalQty, 0) AS INT) AS InvQty,
            CAST(apv.ReceiveDate AS NVARCHAR(50)) AS ReceiveDate,
            CAST(CASE WHEN apv.DocNumber IS NULL THEN 0 ELSE 1 END AS BIT) AS Approved,
            CAST(CASE WHEN mto.OrderNo IS NULL THEN 0 ELSE 1 END AS BIT) AS MTOed,
            CAST(CASE WHEN scd.OrderNo IS NULL THEN 0 ELSE 1 END AS BIT) AS SCHed,
            CAST(CASE WHEN CAST(sd.Quantity + ISNULL(oa.AdaptQty, 0) - ISNULL(inv.TotalQty, 0) AS INT) <> 0
                      THEN CAST(sd.Quantity + ISNULL(oa.AdaptQty, 0) - ISNULL(inv.TotalQty, 0) AS INT)
                      ELSE 0 END AS INT) AS CloseValue
        FROM IntegrationDB.Integration.vw_ERP_Orders AS h
        INNER JOIN IntegrationDB.Integration.vw_ERP_OrderItems AS sd
            ON h.OrderYear = sd.OrderYear
           AND h.CompanyId = sd.CompanyId
           AND h.DocumentType = sd.DocumentType
           AND h.OrderNo = sd.OrderNo
        LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderItemSpecs AS sdc
            ON sdc.OrderYear = sd.OrderYear
           AND sdc.CompanyId = sd.CompanyId
           AND sdc.DocumentType = sd.DocumentType
           AND sdc.OrderNo = sd.OrderNo
           AND sdc.OrderRow = sd.OrderRow
        LEFT JOIN IntegrationDB.Integration.vw_ERP_Products AS p
            ON p.ProductId = sd.ProductId
        LEFT JOIN IntegrationDB.Integration.vw_ERP_Customers AS c
            ON c.CustomerId = h.CustomerId
        LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderAdaptations AS oa
            ON oa.SaleYear = sd.OrderYear
           AND oa.SectionId = @Section
           AND oa.OrderNo = sd.OrderNo
           AND oa.ItemNo = sd.ProductId
           AND oa.RqstRow = sd.OrderRow
        OUTER APPLY (
            SELECT CAST(SUM(CAST(i.Quantity AS INT)) AS INT) AS TotalQty
            FROM IntegrationDB.Integration.vw_ERP_Inventory AS i
            WHERE i.DocumentType IN (12, 10)
              AND i.InventoryYear = sd.OrderYear
              AND i.StoreId = sd.Store
              AND i.OrderNo = sd.OrderNo
              AND i.ProductId = sd.ProductId
        ) AS inv
        LEFT JOIN dbo.PlanOrderApprove AS apv
            ON apv.PlanYear = h.OrderYear
           AND apv.Store = h.Store
           AND apv.DocType = h.DocumentType
           AND apv.Section = h.SectionId
           AND apv.DocNumber = h.OrderNo
           AND LTRIM(RTRIM(apv.ItemNo)) = LTRIM(RTRIM(CAST(sd.ProductId AS NVARCHAR(50))))
        LEFT JOIN dbo.PlanMTOrder AS mto
            ON mto.PlanYear = sd.OrderYear
           AND mto.Section = sd.SectionId
           AND mto.OrderNo = sd.OrderNo
           AND mto.ItemProd = sd.ProductId
        LEFT JOIN dbo.PlanScheduleDetail AS scd
            ON scd.PlanYear = h.OrderYear
           AND scd.OrderNo = h.OrderNo
           AND LTRIM(RTRIM(scd.ItemNo)) = LTRIM(RTRIM(CAST(sd.ProductId AS NVARCHAR(50))))
        WHERE h.DocumentType = 62
          AND h.Store IN (6, 7)
          AND h.OrderYear = @SaleYear
          AND h.SectionId = @Section
          AND h.DocumentDate >= @StartDate
          AND h.DocumentDate <= @EndDate
    ),
    Filtered AS (
        SELECT *
        FROM OrderRows
        WHERE (@FilterDocNumber IS NULL
               OR CAST(DocNumber AS NVARCHAR(20)) LIKE N'%' + REPLACE(REPLACE(REPLACE(@FilterDocNumber, N'[', N'[[]'), N'%', N'[%]'), N'_', N'[_]') + N'%')
          AND (@FilterItemNo IS NULL
               OR ItemNo LIKE N'%' + REPLACE(REPLACE(REPLACE(@FilterItemNo, N'[', N'[[]'), N'%', N'[%]'), N'_', N'[_]') + N'%')
          AND (@FilterItemnoFdesc IS NULL
               OR ItemnoFdesc LIKE N'%' + REPLACE(REPLACE(REPLACE(@FilterItemnoFdesc, N'[', N'[[]'), N'%', N'[%]'), N'_', N'[_]') + N'%')
          AND (@FilterStatus IS NULL
               OR (@FilterStatus = 'closed' AND CloseValue <= 1)
               OR (@FilterStatus = 'scheduled' AND CloseValue > 1 AND SCHed = 1)
               OR (@FilterStatus = 'mto' AND CloseValue > 1 AND SCHed = 0 AND MTOed = 1)
               OR (@FilterStatus = 'approved' AND CloseValue > 1 AND SCHed = 0 AND MTOed = 0 AND Approved = 1)
               OR (@FilterStatus = 'new' AND CloseValue > 1 AND SCHed = 0 AND MTOed = 0 AND Approved = 0))
    )
    SELECT *, COUNT(*) OVER() AS TotalItem
    FROM Filtered
    ORDER BY
        CASE WHEN @SortColumn = 'DocNumber' AND @SortDirection = 'asc' THEN DocNumber END ASC,
        CASE WHEN @SortColumn = 'DocNumber' AND @SortDirection = 'desc' THEN DocNumber END DESC,
        CASE WHEN @SortColumn = 'ItemNo' AND @SortDirection = 'asc' THEN ItemNo END ASC,
        CASE WHEN @SortColumn = 'ItemNo' AND @SortDirection = 'desc' THEN ItemNo END DESC,
        CASE WHEN @SortColumn = 'ItemnoFdesc' AND @SortDirection = 'asc' THEN ItemnoFdesc END ASC,
        CASE WHEN @SortColumn = 'ItemnoFdesc' AND @SortDirection = 'desc' THEN ItemnoFdesc END DESC,
        CASE WHEN @SortColumn = 'RemainDays' THEN CASE WHEN NULLIF(LTRIM(RTRIM(IssuDate)), '') IS NULL THEN 1 ELSE 0 END END ASC,
        CASE WHEN @SortColumn = 'RemainDays' AND @SortDirection = 'asc' THEN IssuDate END ASC,
        CASE WHEN @SortColumn = 'RemainDays' AND @SortDirection = 'desc' THEN IssuDate END DESC,
        DocDate DESC, DocNumber DESC, ItemNo
    OFFSET @CurrentRow ROWS FETCH NEXT @PageSize ROWS ONLY;
END
GO
