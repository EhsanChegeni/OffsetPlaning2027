-- ============================================================
-- OffsetPlaning :: دریافت و حذف دریافت سفارش + ساخت تکنولوژی ساخت
-- مبنا: frmMTWizardControl / frmMTW1 / frmOrders در WinForms افست
-- جداول تغییر یافته:
--   OffsetPlaning: PlanOrderApprove, PlanMTOrder, PlanMTItem
--   درخواست برنامه‌ریزی تدوین (TFMIS.dbo.PlanRqstHeder/PlanRqstDetail) فقط از طریق
--   IntegrationDB.Integration.Sp_ERP_SaveOrderPlanRequest / Sp_ERP_RemoveOrderPlanRequest
--   نوشته/حذف می‌شود (بدون دسترسی مستقیم به TFMIS در این اسکریپت).
-- پیش‌نیاز: اجرای Stored Procedureهای IntegrationDB در 01_Tadvin و 02_Integration
-- اجرا با sqlcmd -f 65001 (به دلیل متن فارسی)
-- ============================================================
USE [OffsetPlaning];
GO

-- ------------------------------------------------------------
-- 1) اطلاعات سفارش برای پنجرهٔ دریافت (سربرگ + ردیف‌های سفارش)
--    تشخیص پیش‌فرض «محصول»: UnitPrice <> 1  (مطابق frmMTW1؛ UnitPrice در خروجی برگردانده نمی‌شود)
--    مونتاژ (MouldNo): همان فرمول Sp_OrderList / TFV_Offset_ScheduleInfo
--    تعداد تعدیل (AdaptQty): از Integration.vw_ERP_OrderAdaptations
--    تلورانس تولید: از PlanOffsetBuildToleranceTemporary (منطق SP_GetAllowToleranceTemporary در WinForms)
--      درصد از مشتری/تیراژ برگ/داشتن LocalUV؛ مقدار مجاز = (تیراژ + تعدیل) × (1 + درصد/100)
-- ------------------------------------------------------------
CREATE OR ALTER PROC [dbo].[Sp_OrderReceiveInfo]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        CAST(h.OrderYear AS INT) AS SaleYear,
        CAST(h.SectionId AS SMALLINT) AS Section,
        CAST(h.OrderNo AS INT) AS DocNumber,
        CAST(h.DocumentDate AS NVARCHAR(10)) AS DocDate,
        CAST(h.IssueDate AS NVARCHAR(10)) AS IssuDate,
        CAST(h.CustomerId AS INT) AS CustomerId,
        CAST(CAST(c.CustomerName AS NVARCHAR(500)) AS NVARCHAR(500)) AS CustomerName,
        CAST(MAX(sd.OrderReferenceNo) AS INT) AS ContractNo,
        CAST(h.Store AS INT) AS Store,
        CAST(SUM(sd.Quantity) AS DECIMAL(18, 4)) AS TotalQty
    FROM IntegrationDB.Integration.vw_ERP_Orders AS h
    INNER JOIN IntegrationDB.Integration.vw_ERP_OrderItems AS sd
        ON sd.OrderYear = h.OrderYear
       AND sd.CompanyId = h.CompanyId
       AND sd.DocumentType = h.DocumentType
       AND sd.OrderNo = h.OrderNo
       AND sd.SectionId = h.SectionId
       AND sd.Store = h.Store
    LEFT JOIN IntegrationDB.Integration.vw_ERP_Customers AS c
        ON c.CustomerId = sd.CustomerId
    WHERE h.DocumentType = 62
      AND h.Store IN (6, 7)
      AND h.OrderYear = @SaleYear
      AND h.SectionId = @Section
      AND h.OrderNo = @DocNumber
    GROUP BY h.OrderYear, h.SectionId, h.OrderNo, h.DocumentDate, h.IssueDate,
             h.CustomerId, c.CustomerName, h.Store;

    ;WITH Base AS (
        SELECT
            ROW_NUMBER() OVER (ORDER BY sd.OrderRow) AS Seq,
            sd.OrderRow,
            RTRIM(CAST(sd.ProductId AS VARCHAR(20))) AS ProductId,
            CAST(p.ProductName AS NVARCHAR(200)) AS ProductName,
            CAST(sd.Quantity AS DECIMAL(18, 4)) AS Quantity,
            CAST(CASE WHEN ISNULL(sd.UnitPrice, 0) = 1 THEN 0 ELSE 1 END AS BIT) AS IsProduct,
            CAST(sd.Store AS INT) AS Store,
            CAST(sd.CustomerId AS INT) AS CustomerId,
            CAST(sdc.MouldNo AS DECIMAL(18, 4)) AS RawMouldNo,
            CAST(sdc.MouldNoMakus AS INT) AS MouldNoMakus,
            CAST(sdc.NesbatBoresh AS DECIMAL(18, 4)) AS NesbatBoresh,
            CAST(ISNULL(oa.AdaptQty, 0) AS DECIMAL(18, 4)) AS AdaptQty,
            CAST(ISNULL(pc.LocalUV, 0) AS BIT) AS LocalUV,
            CAST(sdc.LengthSheet AS FLOAT) AS LengthSheet,
            CAST(sdc.WidthSheet AS FLOAT) AS WidthSheet,
            CAST(sdc.ColorQty AS INT) AS ColorQty,
            CAST(p.PrintCartNo AS NVARCHAR(100)) AS PrintCartNo,
            CAST(sdc.IdPrint AS NVARCHAR(50)) AS IdPrint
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
        LEFT JOIN IntegrationDB.Integration.vw_ERP_OrderAdaptations AS oa
            ON oa.SaleYear = sd.OrderYear
           AND oa.SectionId = @Section
           AND oa.OrderNo = sd.OrderNo
           AND oa.ItemNo = sd.ProductId
           AND oa.RqstRow = sd.OrderRow
        OUTER APPLY (
            SELECT TOP (1) CAST(ISNULL(pc.LocalUV, 0) AS BIT) AS LocalUV
            FROM IntegrationDB.Integration.vw_ERP_PrintCards AS pc
            WHERE LTRIM(RTRIM(pc.IdPrint)) = LTRIM(RTRIM(p.PrintCartNo))
        ) AS pc
        WHERE h.DocumentType = 62
          AND h.Store IN (6, 7)
          AND h.OrderYear = @SaleYear
          AND h.SectionId = @Section
          AND h.OrderNo = @DocNumber
    ),
    Calculated AS (
        SELECT
            b.*,
            CAST((CASE WHEN ISNULL(b.MouldNoMakus, 0) = 0 THEN 1 ELSE b.MouldNoMakus END)
                 * (CASE WHEN ISNULL(b.NesbatBoresh, 0) = 0
                         THEN ISNULL(b.RawMouldNo, 1)
                         ELSE ISNULL(b.RawMouldNo, 1) / b.NesbatBoresh END)
                 AS DECIMAL(18, 4)) AS MouldNo,
            CAST(b.Quantity + b.AdaptQty AS DECIMAL(18, 4)) AS NetQty
        FROM Base AS b
    )
    SELECT
        c.Seq,
        c.OrderRow,
        c.ProductId,
        c.ProductName,
        c.Quantity,
        c.IsProduct,
        c.Store,
        c.MouldNo,
        c.AdaptQty,
        CAST(ISNULL(tol.AllowTolerance, 0) AS DECIMAL(5, 1)) AS AllowTolerance,
        CAST(c.NetQty * (1 + ISNULL(tol.AllowTolerance, 0) / 100.0) AS DECIMAL(18, 4)) AS ToleranceQty,
        c.LengthSheet,
        c.WidthSheet,
        c.ColorQty,
        c.PrintCartNo,
        c.IdPrint
    FROM Calculated AS c
    OUTER APPLY (
        SELECT TOP (1) t.AllowTolerance
        FROM dbo.PlanOffsetBuildToleranceTemporary AS t
        WHERE (t.CustomerId = c.CustomerId OR t.CustomerId = 0)
          AND t.Active = 1
          AND (t.HaveUV = CASE WHEN c.LocalUV = 1 THEN 1 ELSE 0 END OR t.HaveUV = -1)
          AND (
                ((t.MinOrderQty <= CAST(c.NetQty / CASE WHEN ISNULL(c.MouldNo, 0) = 0 THEN 1 ELSE c.MouldNo END AS INT)
                  AND t.MinOrderQty <> -1)
                 OR t.MinOrderQty = -1)
                AND ((t.MaxOrderQty >= CAST(c.NetQty / CASE WHEN ISNULL(c.MouldNo, 0) = 0 THEN 1 ELSE c.MouldNo END AS INT)
                      AND t.MaxOrderQty <> -1)
                     OR t.MaxOrderQty = -1)
              )
        ORDER BY CASE WHEN t.CustomerId = c.CustomerId THEN 0 ELSE 1 END, t.MaxOrderQty ASC
    ) AS tol
    ORDER BY c.Seq;
END
GO

-- ------------------------------------------------------------
-- 2) دریافت سفارش: درج در سه جدول افست + دو جدول تدوین + ساخت
--    مراحل تکنولوژی ساخت (مطابق frmMTWizardControl)
--    @ProductRows: لیست OrderRow های تیک‌خورده به‌صورت "1,2,3"
--                  اگر NULL باشد: UnitPrice <> 1
-- ------------------------------------------------------------
CREATE OR ALTER PROC [dbo].[Sp_ReceiveOrder]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT,
    @ReceiveDate NVARCHAR(10),
    @ProductRows NVARCHAR(MAX) = NULL,
    @UserCode NVARCHAR(20) = N'6210'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @DocNoN NVARCHAR(50) = CAST(@DocNumber AS NVARCHAR(50));

    BEGIN TRY
        BEGIN TRAN;

        IF EXISTS (SELECT 1 FROM dbo.PlanOrderApprove
                   WHERE PlanYear = @SaleYear AND Store IN (6, 7) AND DocType = 62
                     AND DocNumber = @DocNumber AND Section = @Section)
        BEGIN
            ROLLBACK TRAN;
            SELECT CAST(0 AS INT) AS Status, CAST(N'این سفارش قبلاً دریافت شده است.' AS NVARCHAR(500)) AS Message;
            SELECT CAST(NULL AS NVARCHAR(50)) AS ItemProd, CAST(NULL AS NVARCHAR(200)) AS ProductName,
                   CAST(NULL AS INT) AS Priority, CAST(NULL AS INT) AS ProductProcessId,
                   CAST(NULL AS NVARCHAR(200)) AS StepName, CAST(NULL AS NVARCHAR(200)) AS ProcessName,
                   CAST(NULL AS NVARCHAR(100)) AS MachineId, CAST(NULL AS INT) AS NextProductProcessId,
                   CAST(NULL AS SMALLINT) AS Version
            WHERE 1 = 0;
            RETURN;
        END

        CREATE TABLE #Items (
            Seq INT IDENTITY(1, 1) PRIMARY KEY,
            OrderRow INT NOT NULL,
            ItemProd NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
            ProductName NVARCHAR(200) COLLATE DATABASE_DEFAULT NULL,
            TotalQty INT NOT NULL,
            UnitPrice DECIMAL(18, 4) NULL,
            Store INT NOT NULL,
            OrderDocDate NVARCHAR(10) COLLATE DATABASE_DEFAULT NULL,
            LengthSheet FLOAT NOT NULL DEFAULT 0,
            ColorQty INT NOT NULL DEFAULT 0,
            IdPrint NVARCHAR(50) COLLATE DATABASE_DEFAULT NULL,
            DownColor DECIMAL(18, 4) NULL,
            LocalVarnished BIT NOT NULL DEFAULT 0,
            Uv BIT NOT NULL DEFAULT 0,
            UVPrint BIT NOT NULL DEFAULT 0,
            LocalUV BIT NOT NULL DEFAULT 0,
            Inlay BIT NOT NULL DEFAULT 0,
            Silver BIT NOT NULL DEFAULT 0,
            FittingBox BIT NOT NULL DEFAULT 0,
            Windowich BIT NOT NULL DEFAULT 0,
            JointTypeId NVARCHAR(10) COLLATE DATABASE_DEFAULT NULL,
            OrderDot NVARCHAR(100) COLLATE DATABASE_DEFAULT NULL
        );

        INSERT INTO #Items (OrderRow, ItemProd, ProductName, TotalQty, UnitPrice, Store, OrderDocDate,
                            LengthSheet, ColorQty, IdPrint, DownColor, LocalVarnished, Uv, UVPrint, LocalUV,
                            Inlay, Silver, FittingBox, Windowich, JointTypeId, OrderDot)
        SELECT
            CAST(sd.OrderRow AS INT),
            RTRIM(CAST(sd.ProductId AS VARCHAR(20))),
            CAST(p.ProductName AS NVARCHAR(200)),
            CAST(CAST(sd.Quantity AS INT) AS INT),
            CAST(sd.UnitPrice AS DECIMAL(18, 4)),
            CAST(sd.Store AS INT),
            CAST(h.DocumentDate AS NVARCHAR(10)),
            CAST(ISNULL(sdc.LengthSheet, 0) AS FLOAT),
            CAST(ISNULL(sdc.ColorQty, 0) AS INT),
            CAST(sdc.IdPrint AS NVARCHAR(50)),
            CAST(pc.DownColor AS DECIMAL(18, 4)),
            CAST(ISNULL(pc.LocalVarnished, 0) AS BIT),
            CAST(ISNULL(pc.uv, 0) AS BIT),
            CAST(ISNULL(pc.UVPrint, 0) AS BIT),
            CAST(ISNULL(pc.LocalUV, 0) AS BIT),
            CAST(ISNULL(pc.Gold, 0) AS BIT),
            CAST(ISNULL(pc.silver, 0) AS BIT),
            CAST(ISNULL(pc.FittingBox, 0) AS BIT),
            CAST(ISNULL(pc.Windowich, 0) AS BIT),
            CAST(sdc.JointTypeId AS NVARCHAR(10)),
            CAST(p.MouldCode AS NVARCHAR(100))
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
        LEFT JOIN IntegrationDB.Integration.vw_ERP_PrintCards AS pc
            ON LTRIM(RTRIM(pc.IdPrint)) = LTRIM(RTRIM(p.PrintCartNo))
        WHERE h.DocumentType = 62
          AND h.Store IN (6, 7)
          AND h.OrderYear = @SaleYear
          AND h.SectionId = @Section
          AND h.OrderNo = @DocNumber
        ORDER BY sd.OrderRow;

        IF NOT EXISTS (SELECT 1 FROM #Items)
        BEGIN
            ROLLBACK TRAN;
            SELECT CAST(0 AS INT) AS Status, CAST(N'ردیفی برای این سفارش پیدا نشد.' AS NVARCHAR(500)) AS Message;
            SELECT CAST(NULL AS NVARCHAR(50)) AS ItemProd, CAST(NULL AS NVARCHAR(200)) AS ProductName,
                   CAST(NULL AS INT) AS Priority, CAST(NULL AS INT) AS ProductProcessId,
                   CAST(NULL AS NVARCHAR(200)) AS StepName, CAST(NULL AS NVARCHAR(200)) AS ProcessName,
                   CAST(NULL AS NVARCHAR(100)) AS MachineId, CAST(NULL AS INT) AS NextProductProcessId,
                   CAST(NULL AS SMALLINT) AS Version
            WHERE 1 = 0;
            RETURN;
        END

        CREATE TABLE #ProductRows (OrderRow INT PRIMARY KEY);
        IF @ProductRows IS NOT NULL AND LTRIM(RTRIM(@ProductRows)) <> N''
            INSERT INTO #ProductRows (OrderRow)
            SELECT DISTINCT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
            FROM STRING_SPLIT(@ProductRows, ',')
            WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) > 0;
        ELSE
            INSERT INTO #ProductRows (OrderRow)
            SELECT OrderRow FROM #Items WHERE ISNULL(UnitPrice, 0) <> 1;

        DECLARE @CountItem INT = (SELECT COUNT(*) FROM #Items);
        DECLARE @CountProduct INT = (SELECT COUNT(*) FROM #ProductRows pr
                                     WHERE EXISTS (SELECT 1 FROM #Items i WHERE i.OrderRow = pr.OrderRow));

        -- 1) تاییدیه دریافت سفارش (OffsetPlaning)
        INSERT INTO dbo.PlanOrderApprove
            (PlanYear, Store, DocType, DocNumber, ItemNo, DocDate, ReceiveDate, OrderQty, Comment, Section)
        SELECT @SaleYear, Store, 62, @DocNumber, ItemProd, OrderDocDate, @ReceiveDate, TotalQty, NULL, @Section
        FROM #Items;

        -- 2) ثبت درخواست برنامه‌ریزی تدوین از طریق IntegrationDB (بدون دسترسی مستقیم به TFMIS)
        EXEC IntegrationDB.Integration.Sp_ERP_SaveOrderPlanRequest
            @SaleYear = @SaleYear,
            @Section = @Section,
            @DocNumber = @DocNumber,
            @ReceiveDate = @ReceiveDate,
            @UserCode = @UserCode;

        -- 3) تکنولوژی ساخت: PlanMTOrder + PlanMTItem
        CREATE TABLE #Steps (
            Priority INT NOT NULL,
            ItemProd NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
            ProductProcessId INT NOT NULL,
            MachineId NVARCHAR(100) COLLATE DATABASE_DEFAULT NOT NULL,
            NextProductProcessId INT NOT NULL,
            Version SMALLINT NOT NULL,
            Section SMALLINT NOT NULL
        );

        DECLARE @OrderRow INT, @Item NVARCHAR(50), @ProductName NVARCHAR(200), @Store INT,
                @Length FLOAT, @ColorQty INT, @IdPrint NVARCHAR(50), @DownColor DECIMAL(18, 4),
                @LocalVarnished BIT, @Uv BIT, @UVPrint BIT, @LocalUV BIT, @Inlay BIT, @Silver BIT,
                @FittingBox BIT, @Windowich BIT, @JointTypeId INT, @OrderDot NVARCHAR(100),
                @Version SMALLINT, @Priority INT, @M NVARCHAR(100), @Next INT, @LimitLen FLOAT, @LimitCol INT;

        DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
            SELECT OrderRow, ItemProd, ProductName, Store, LengthSheet, ColorQty, IdPrint, DownColor,
                   LocalVarnished, Uv, UVPrint, LocalUV, Inlay, Silver, FittingBox, Windowich,
                   TRY_CAST(LTRIM(RTRIM(JointTypeId)) AS INT), OrderDot
            FROM #Items ORDER BY Seq;

        OPEN cur;
        FETCH NEXT FROM cur INTO @OrderRow, @Item, @ProductName, @Store, @Length, @ColorQty, @IdPrint,
            @DownColor, @LocalVarnished, @Uv, @UVPrint, @LocalUV, @Inlay, @Silver, @FittingBox,
            @Windowich, @JointTypeId, @OrderDot;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @Version = CAST(ISNULL((SELECT MAX(Version) FROM dbo.PlanMTItem
                                        WHERE ItemProd = @Item AND Section = @Section), 0) + 1 AS SMALLINT);

            DELETE FROM dbo.PlanMTOrder
            WHERE PlanYear = @SaleYear AND Section = @Section AND OrderNo = @DocNoN AND ItemProd = @Item;

            INSERT INTO dbo.PlanMTOrder
                (PlanYear, PeriodId, ItemProd, OrderNo, Version, CountItem, CountProduct, TwoPiece, IsProduct, Section)
            VALUES
                (@SaleYear, 0, @Item, @DocNoN, @Version, @CountItem, @CountProduct, 0,
                 CASE WHEN EXISTS (SELECT 1 FROM #ProductRows pr
                                   JOIN #Items i2 ON i2.OrderRow = pr.OrderRow
                                   WHERE i2.ItemProd = @Item) THEN 1 ELSE 0 END, @Section);

            SET @Priority = 0;

            -- برش (ثابت مطابق WinForms)
            INSERT INTO #Steps VALUES (@Priority, @Item, 21, N'SHEETER', 8, @Version, @Section); SET @Priority += 1;
            INSERT INTO #Steps VALUES (@Priority, @Item, 21, N'PolarEMC', 8, @Version, @Section); SET @Priority += 1;
            INSERT INTO #Steps VALUES (@Priority, @Item, 21, N'polar1151', 8, @Version, @Section); SET @Priority += 1;

            -- چاپ
            IF @ColorQty >= 1 OR (NULLIF(LTRIM(RTRIM(ISNULL(@IdPrint, N''))), N'') IS NOT NULL
                                  AND LTRIM(RTRIM(@IdPrint)) <> N'NULL')
            BEGIN
                SET @M = NULL;
                SELECT TOP 1 @M = pml.MachineId
                FROM dbo.PlanProductionMachineProcess ppm
                INNER JOIN dbo.PlanProductionMachineLimit pml
                    ON LTRIM(RTRIM(pml.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
                WHERE ppm.ProductProcessId = 22 AND pml.MaxLength >= @Length AND pml.ColorQty >= @ColorQty
                ORDER BY ppm.Priority;
                IF @M IS NULL
                    SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                    WHERE ProductProcessId = 22 ORDER BY Priority;

                IF @M IS NOT NULL
                BEGIN
                    IF @DownColor IS NOT NULL AND @DownColor <> 0
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 23, @Version, @Section);
                        SET @Priority += 1;

                        SET @M = NULL;
                        SELECT TOP 1 @M = pml.MachineId
                        FROM dbo.PlanProductionMachineProcess ppm
                        INNER JOIN dbo.PlanProductionMachineLimit pml
                            ON LTRIM(RTRIM(pml.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
                        WHERE ppm.ProductProcessId = 23 AND pml.MaxLength >= @Length AND pml.ColorQty >= @ColorQty
                        ORDER BY ppm.Priority;
                        IF @M IS NULL
                            SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                            WHERE ProductProcessId = 23 ORDER BY Priority;

                        IF @M IS NOT NULL
                        BEGIN
                            IF @LocalVarnished = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 24, @Version, @Section);
                                SET @Priority += 1;
                            END
                            IF @Uv = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 25, @Version, @Section);
                                SET @Priority += 1;
                            END
                            ELSE IF @UVPrint = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 32, @Version, @Section);
                                SET @Priority += 1;
                            END
                            ELSE IF @LocalUV = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 25, @Version, @Section);
                                SET @Priority += 1;
                            END
                            ELSE IF @Inlay = 1
                            BEGIN
                                IF @LocalVarnished = 0 AND @Uv = 0
                                BEGIN
                                    INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 26, @Version, @Section);
                                    SET @Priority += 1;
                                END
                            END
                            ELSE IF @Silver = 1
                            BEGIN
                                IF @LocalVarnished = 0 AND @Uv = 0
                                BEGIN
                                    INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 48, @Version, @Section);
                                    SET @Priority += 1;
                                END
                            END
                            ELSE IF @LocalVarnished = 0 AND @Uv = 0
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 23, @M, 27, @Version, @Section);
                                SET @Priority += 1;
                            END
                        END
                    END
                    ELSE
                    BEGIN
                        -- @M همان دستگاه چاپ رو (فرآیند 22) است
                        IF @LocalVarnished = 1
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 24, @Version, @Section);
                            SET @Priority += 1;
                        END
                        ELSE IF @Uv = 1
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 25, @Version, @Section);
                            SET @Priority += 1;
                        END
                        ELSE IF @UVPrint = 1
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 32, @Version, @Section);
                            SET @Priority += 1;
                        END
                        ELSE IF @LocalUV = 1
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 25, @Version, @Section);
                            SET @Priority += 1;
                        END
                        ELSE IF @Inlay = 1
                        BEGIN
                            IF @LocalVarnished = 0 AND @Uv = 0
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 26, @Version, @Section);
                                SET @Priority += 1;
                            END
                        END
                        ELSE IF @Silver = 1
                        BEGIN
                            IF @LocalVarnished = 0 AND @Uv = 0
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 48, @Version, @Section);
                                SET @Priority += 1;
                            END
                        END
                        ELSE IF @LocalVarnished = 0 AND @Uv = 0
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 22, @M, 27, @Version, @Section);
                            SET @Priority += 1;
                        END
                    END
                END

                -- پس از چاپ: ورنی موضعی
                IF @LocalVarnished = 1
                BEGIN
                    SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                    WHERE ProductProcessId = 24 ORDER BY Priority;
                    IF @M IS NOT NULL
                    BEGIN
                        IF @Inlay = 1 OR @Silver = 1
                        BEGIN
                            IF @Uv = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 24, @M, 25, @Version, @Section);
                                SET @Priority += 1;
                            END
                            ELSE IF @Inlay = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 24, @M, 26, @Version, @Section);
                                SET @Priority += 1;
                            END
                            ELSE IF @Silver = 1
                            BEGIN
                                INSERT INTO #Steps VALUES (@Priority, @Item, 24, @M, 48, @Version, @Section);
                                SET @Priority += 1;
                            END
                        END
                        ELSE
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 24, @M, 27, @Version, @Section);
                            SET @Priority += 1;
                        END
                    END
                END

                -- پس از چاپ: یووی
                IF @Uv = 1
                BEGIN
                    SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                    WHERE ProductProcessId = 25 ORDER BY Priority;
                    IF @M IS NOT NULL
                    BEGIN
                        IF @Inlay = 1
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 25, @M, 26, @Version, @Section);
                            SET @Priority += 1;
                        END
                        ELSE IF @Silver = 1
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 25, @M, 48, @Version, @Section);
                            SET @Priority += 1;
                        END
                        ELSE
                        BEGIN
                            INSERT INTO #Steps VALUES (@Priority, @Item, 25, @M, 27, @Version, @Section);
                            SET @Priority += 1;
                        END
                    END
                END

                IF @Uv = 0 AND @LocalVarnished = 0 AND @Inlay = 1
                BEGIN
                    SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                    WHERE ProductProcessId = 30 ORDER BY Priority;
                    IF @M IS NOT NULL
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 30, @M, 30, @Version, @Section);
                        SET @Priority += 1;
                    END
                END
            END

            -- مراحل تکمیلی
            IF @UVPrint = 1
            BEGIN
                SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                WHERE ProductProcessId = 32 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    SET @Next = 29;
                    IF @LocalUV = 1 SET @Next = 25;
                    ELSE IF @FittingBox = 1 SET @Next = 27;
                    ELSE IF @Windowich = 1 SET @Next = 28;
                    INSERT INTO #Steps VALUES (@Priority, @Item, 32, @M, @Next, @Version, @Section);
                    SET @Priority += 1;
                END
            END

            IF @LocalUV = 1
            BEGIN
                SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                WHERE ProductProcessId = 25 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    SET @Next = 29;
                    IF @FittingBox = 1 SET @Next = 27;
                    ELSE IF @Windowich = 1 SET @Next = 28;
                    INSERT INTO #Steps VALUES (@Priority, @Item, 25, @M, @Next, @Version, @Section);
                    SET @Priority += 1;
                END
            END

            IF @Inlay = 1
            BEGIN
                SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                WHERE ProductProcessId = 26 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    IF @Silver = 1
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 26, @M, 48, @Version, @Section);
                        SET @Priority += 1;
                    END
                    SET @Next = 29;
                    IF @FittingBox = 1 SET @Next = 27;
                    ELSE IF @Windowich = 1 SET @Next = 28;
                    INSERT INTO #Steps VALUES (@Priority, @Item, 26, @M, @Next, @Version, @Section);
                    SET @Priority += 1;
                END
            END

            IF @Silver = 1
            BEGIN
                SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                WHERE ProductProcessId = 48 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    SET @Next = 29;
                    IF @FittingBox = 1 SET @Next = 27;
                    ELSE IF @Windowich = 1 SET @Next = 28;
                    INSERT INTO #Steps VALUES (@Priority, @Item, 48, @M, @Next, @Version, @Section);
                    SET @Priority += 1;
                END
            END

            -- دایکات
            IF @FittingBox = 1 OR (NULLIF(LTRIM(RTRIM(ISNULL(@OrderDot, N''))), N'') IS NOT NULL
                                   AND LTRIM(RTRIM(@OrderDot)) <> N'NULL')
            BEGIN
                SET @LimitLen = CASE WHEN @Length > 240 THEN 241 ELSE 810 END;
                SET @LimitCol = CASE WHEN @Length > 240 THEN 1421 ELSE 240 END;
                SET @M = NULL;
                SELECT TOP 1 @M = pml.MachineId
                FROM dbo.PlanProductionMachineProcess ppm
                INNER JOIN dbo.PlanProductionMachineLimit pml
                    ON LTRIM(RTRIM(pml.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
                WHERE ppm.ProductProcessId = 27 AND pml.MaxLength >= @LimitLen AND pml.ColorQty >= @LimitCol
                ORDER BY ppm.Priority;
                IF @M IS NULL
                    SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                    WHERE ProductProcessId = 27 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    IF @Windowich = 1
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 27, @M, 28, @Version, @Section);
                        SET @Priority += 1;
                    END
                    ELSE IF ISNULL(@JointTypeId, 0) > 3
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 27, @M, 29, @Version, @Section);
                        SET @Priority += 1;
                    END
                    ELSE IF @Windowich = 0 AND NOT (ISNULL(@JointTypeId, 0) >= 1 AND @CountItem <> 0)
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 27, @M, 30, @Version, @Section);
                        SET @Priority += 1;
                    END
                    ELSE IF NOT (ISNULL(@JointTypeId, 0) < 1)
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 27, @M, 0, @Version, @Section);
                        SET @Priority += 1;
                    END
                END
            END

            -- پنجره (ویندوپچ)
            IF @Windowich = 1
            BEGIN
                SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                WHERE ProductProcessId = 28 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    IF ISNULL(@JointTypeId, 0) > 0
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 28, @M, 29, @Version, @Section);
                        SET @Priority += 1;
                    END
                    ELSE IF NOT (ISNULL(@JointTypeId, 0) >= 1 AND @CountItem <> 0)
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 28, @M, 30, @Version, @Section);
                        SET @Priority += 1;
                    END
                END
            END

            -- نوع اتصال > 3
            IF ISNULL(@JointTypeId, 0) > 3 AND @CountItem <> 0
            BEGIN
                SET @M = NULL;
                SELECT TOP 1 @M = pml.MachineId
                FROM dbo.PlanProductionMachineProcess ppm
                INNER JOIN dbo.PlanProductionMachineLimit pml
                    ON LTRIM(RTRIM(pml.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
                WHERE ppm.ProductProcessId = 29
                  AND LTRIM(RTRIM(ISNULL(pml.JoinType, N''))) = CAST(@JointTypeId AS NVARCHAR(10))
                ORDER BY ppm.Priority;
                IF @M IS NULL
                    SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
                    WHERE ProductProcessId = 29 ORDER BY Priority;
                IF @M IS NOT NULL
                BEGIN
                    IF ISNULL(@JointTypeId, 0) < 1
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 29, @M, 30, @Version, @Section);
                        SET @Priority += 1;
                    END
                    ELSE
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, 29, @M, 0, @Version, @Section);
                        SET @Priority += 1;
                    END
                END
            END

            -- پوشال و بسته‌بندی
            SELECT TOP 1 @M = MachineId FROM dbo.PlanProductionMachineProcess
            WHERE ProductProcessId = 31 ORDER BY Priority;
            IF @M IS NOT NULL
            BEGIN
                INSERT INTO #Steps VALUES (@Priority, @Item, 31, @M, 0, @Version, @Section);
                SET @Priority += 1;
            END

            FETCH NEXT FROM cur INTO @OrderRow, @Item, @ProductName, @Store, @Length, @ColorQty, @IdPrint,
                @DownColor, @LocalVarnished, @Uv, @UVPrint, @LocalUV, @Inlay, @Silver, @FittingBox,
                @Windowich, @JointTypeId, @OrderDot;
        END
        CLOSE cur;
        DEALLOCATE cur;

        ;WITH UniqueSteps AS (
            SELECT
                s.Priority, s.ItemProd, s.ProductProcessId, s.MachineId,
                s.NextProductProcessId, s.Version, s.Section,
                ROW_NUMBER() OVER (
                    PARTITION BY s.ItemProd, s.ProductProcessId, s.MachineId, s.Version, s.Section
                    ORDER BY s.Priority
                ) AS Rn
            FROM #Steps s
        )
        INSERT INTO dbo.PlanMTItem
            (Priority, ItemProd, ProductProcessId, MachineId, NextProductProcessId, Version, Section)
        SELECT s.Priority, s.ItemProd, s.ProductProcessId, s.MachineId, s.NextProductProcessId, s.Version, s.Section
        FROM UniqueSteps s
        WHERE s.Rn = 1
          AND NOT EXISTS (
            SELECT 1 FROM dbo.PlanMTItem i
            WHERE i.ItemProd = s.ItemProd
              AND i.ProductProcessId = s.ProductProcessId
              AND i.MachineId = s.MachineId
              AND i.Version = s.Version
              AND i.Section = s.Section
        )
        ORDER BY s.Version, s.ItemProd, s.Priority;

        COMMIT TRAN;

        SELECT CAST(1 AS INT) AS Status,
               CAST(N'دریافت سفارش و ایجاد تکنولوژی ساخت با موفقیت انجام شد.' AS NVARCHAR(500)) AS Message;

        ;WITH UniqueSteps AS (
            SELECT
                s.*,
                ROW_NUMBER() OVER (
                    PARTITION BY s.ItemProd, s.ProductProcessId, s.MachineId, s.NextProductProcessId, s.Version, s.Section
                    ORDER BY s.Priority
                ) AS Rn
            FROM #Steps s
        )
        SELECT
            CAST(s.ItemProd AS NVARCHAR(50)) AS ItemProd,
            CAST(i.ProductName AS NVARCHAR(200)) AS ProductName,
            CAST(s.Priority AS INT) AS Priority,
            CAST(s.ProductProcessId AS INT) AS ProductProcessId,
            CAST(ps.ProductStepName AS NVARCHAR(200)) AS StepName,
            CAST(pp.ProductProcessName AS NVARCHAR(200)) AS ProcessName,
            CAST(s.MachineId AS NVARCHAR(100)) AS MachineId,
            CAST(s.NextProductProcessId AS INT) AS NextProductProcessId,
            CAST(s.Version AS SMALLINT) AS Version
        FROM UniqueSteps s
        OUTER APPLY (SELECT TOP 1 i2.ProductName FROM #Items i2 WHERE i2.ItemProd = s.ItemProd) i
        LEFT JOIN dbo.PlanProductionProcess pp ON pp.ProductProcessId = s.ProductProcessId
        LEFT JOIN dbo.PlanProductionStep ps ON ps.ProductStepId = pp.ProductStepId
        WHERE s.Rn = 1
        ORDER BY s.Version, s.ItemProd, s.Priority;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        SELECT CAST(0 AS INT) AS Status, CAST(N'خطا در دریافت سفارش: ' + ERROR_MESSAGE() AS NVARCHAR(500)) AS Message;
        SELECT CAST(NULL AS NVARCHAR(50)) AS ItemProd, CAST(NULL AS NVARCHAR(200)) AS ProductName,
               CAST(NULL AS INT) AS Priority, CAST(NULL AS INT) AS ProductProcessId,
               CAST(NULL AS NVARCHAR(200)) AS StepName, CAST(NULL AS NVARCHAR(200)) AS ProcessName,
               CAST(NULL AS NVARCHAR(100)) AS MachineId, CAST(NULL AS INT) AS NextProductProcessId,
               CAST(NULL AS SMALLINT) AS Version
        WHERE 1 = 0;
    END CATCH
END
GO

-- ------------------------------------------------------------
-- 3) حذف دریافت سفارش (برگشت هر پنج جدول)
--    شرط: دریافت شده باشد و برنامه‌ریزی نشده باشد
-- ------------------------------------------------------------
CREATE OR ALTER PROC [dbo].[Sp_RemoveOrderReceive]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @DocNoN NVARCHAR(50) = CAST(@DocNumber AS NVARCHAR(50));

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.PlanOrderApprove
                       WHERE PlanYear = @SaleYear AND Store IN (6, 7) AND DocType = 62
                         AND DocNumber = @DocNumber AND Section = @Section)
        BEGIN
            SELECT CAST(0 AS INT) AS Status, CAST(N'سفارش مذکور دریافت نشده، لذا قابل حذف نیست.' AS NVARCHAR(500)) AS Message;
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.PlanScheduleDetail WHERE PlanYear = @SaleYear AND OrderNo = @DocNumber)
        BEGIN
            SELECT CAST(0 AS INT) AS Status, CAST(N'سفارش برنامه‌ریزی شده و قابلیت حذف ندارد.' AS NVARCHAR(500)) AS Message;
            RETURN;
        END

        BEGIN TRAN;

        DECLARE @Stores NVARCHAR(100) = STUFF((
            SELECT N',' + CAST(s.Store AS NVARCHAR(10))
            FROM (SELECT DISTINCT Store FROM dbo.PlanOrderApprove
                  WHERE PlanYear = @SaleYear AND DocType = 62 AND DocNumber = @DocNumber AND Section = @Section) AS s
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(100)'), 1, 1, N'');

        -- حذف درخواست برنامه‌ریزی تدوین از طریق IntegrationDB (بدون دسترسی مستقیم به TFMIS)
        EXEC IntegrationDB.Integration.Sp_ERP_RemoveOrderPlanRequest
            @SaleYear = @SaleYear,
            @Section = @Section,
            @DocNumber = @DocNumber,
            @Stores = @Stores;

        DELETE i FROM dbo.PlanMTItem i
        WHERE i.Section = @Section
          AND EXISTS (SELECT 1 FROM dbo.PlanMTOrder m
                      WHERE m.PlanYear = @SaleYear AND m.Section = @Section
                        AND m.OrderNo = @DocNoN AND m.ItemProd = i.ItemProd AND m.Version = i.Version)
          AND NOT EXISTS (SELECT 1 FROM dbo.PlanMTOrder m2
                          WHERE m2.PlanYear = @SaleYear AND m2.Section = @Section
                            AND m2.OrderNo <> @DocNoN AND m2.ItemProd = i.ItemProd AND m2.Version = i.Version);

        DELETE FROM dbo.PlanMTOrder
        WHERE PlanYear = @SaleYear AND Section = @Section AND OrderNo = @DocNoN;

        DELETE FROM dbo.PlanOrderApprove
        WHERE PlanYear = @SaleYear AND DocType = 62 AND DocNumber = @DocNumber AND Section = @Section;

        COMMIT TRAN;

        SELECT CAST(1 AS INT) AS Status, CAST(N'دریافت سفارش حذف گردید.' AS NVARCHAR(500)) AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        SELECT CAST(0 AS INT) AS Status, CAST(N'خطا در حذف دریافت سفارش: ' + ERROR_MESSAGE() AS NVARCHAR(500)) AS Message;
    END CATCH
END
GO
