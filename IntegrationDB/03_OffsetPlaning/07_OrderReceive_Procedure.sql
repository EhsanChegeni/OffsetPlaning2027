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
--    تلورانس تولید: از تابع مشترک dbo.fn_GetAllowTolerance (منطق SP_GetAllowToleranceTemporary در WinForms)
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
        CAST(tol.AllowTolerance AS DECIMAL(5, 1)) AS AllowTolerance,
        CAST(c.NetQty * (1 + tol.AllowTolerance / 100.0) AS DECIMAL(18, 4)) AS ToleranceQty,
        c.LengthSheet,
        c.WidthSheet,
        c.ColorQty,
        c.PrintCartNo,
        c.IdPrint
    FROM Calculated AS c
    CROSS APPLY (
        SELECT dbo.fn_GetAllowTolerance(
            c.CustomerId,
            CAST(c.NetQty / CASE WHEN ISNULL(c.MouldNo, 0) = 0 THEN 1 ELSE c.MouldNo END AS INT),
            CASE WHEN c.LocalUV = 1 THEN 1 ELSE 0 END) AS AllowTolerance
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
                   CAST(NULL AS NVARCHAR(100)) AS MachineId,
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
                   CAST(NULL AS NVARCHAR(100)) AS MachineId,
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

        -- 3) تکنولوژی ساخت: PlanMTOrder + PlanMTItem بر اساس تنظیمات صفحهٔ «تنظیمات تکنولوژی ساخت»
        CREATE TABLE #Steps (
            Priority INT NOT NULL,
            ItemProd NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
            ProductProcessId INT NOT NULL,
            MachineId NVARCHAR(100) COLLATE DATABASE_DEFAULT NOT NULL,
            NextProductProcessId INT NOT NULL,
            Version SMALLINT NOT NULL,
            Section SMALLINT NOT NULL
        );

        DECLARE @Settings TABLE (
            ProductProcessId INT NOT NULL,
            Priority INT NOT NULL,
            Active BIT NOT NULL,
            UseAllMachines BIT NOT NULL
        );
        INSERT INTO @Settings (ProductProcessId, Priority, Active, UseAllMachines)
        SELECT ProductProcessId, Priority, Active, UseAllMachines
        FROM dbo.PlanMTProcessSetting
        WHERE Section = @Section AND Active = 1;

        DECLARE @Conds TABLE (
            ProductProcessId INT NOT NULL,
            GroupNo INT NOT NULL,
            OrderField NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
            Operator NVARCHAR(20) COLLATE DATABASE_DEFAULT NOT NULL,
            Value NVARCHAR(100) COLLATE DATABASE_DEFAULT NULL
        );
        INSERT INTO @Conds (ProductProcessId, GroupNo, OrderField, Operator, Value)
        SELECT ProductProcessId, GroupNo, OrderField, Operator, Value
        FROM dbo.PlanMTProcessCondition
        WHERE Section = @Section;

        DECLARE @Eval TABLE (ProductProcessId INT NOT NULL, Priority INT NOT NULL, UseAllMachines BIT NOT NULL, Triggered BIT NOT NULL);

        DECLARE @OrderRow INT, @Item NVARCHAR(50), @ProductName NVARCHAR(200), @Store INT,
                @Length FLOAT, @ColorQty INT, @IdPrint NVARCHAR(50), @DownColor DECIMAL(18, 4),
                @LocalVarnished BIT, @Uv BIT, @UVPrint BIT, @LocalUV BIT, @Inlay BIT, @Silver BIT,
                @FittingBox BIT, @Windowich BIT, @JointTypeId INT, @OrderDot NVARCHAR(100),
                @Version SMALLINT, @Priority INT, @M NVARCHAR(100), @Proc INT, @ProcPriority INT, @UseAll BIT;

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

            -- ارزیابی شرط‌های فرآیندها برای این محصول: گروه‌ها OR و شرط‌های هر گروه AND
            DELETE FROM @Eval;
            INSERT INTO @Eval (ProductProcessId, Priority, UseAllMachines, Triggered)
            SELECT s.ProductProcessId, s.Priority, s.UseAllMachines,
                   CASE WHEN EXISTS (
                       SELECT 1
                       FROM @Conds c
                       WHERE c.ProductProcessId = s.ProductProcessId
                       GROUP BY c.GroupNo
                       HAVING SUM(CASE WHEN dbo.fn_PlanMTConditionMatch(
                                           c.OrderField, c.Operator, c.Value,
                                           @ColorQty, @IdPrint, @DownColor,
                                           @LocalVarnished, @Uv, @UVPrint, @LocalUV,
                                           @Inlay, @Silver, @FittingBox, @Windowich,
                                           @JointTypeId, @OrderDot, @Length,
                                           @CountItem, @CountProduct) = 1 THEN 0 ELSE 1 END) = 0
                   ) THEN 1 ELSE 0 END
            FROM @Settings s;

            DECLARE procCur CURSOR LOCAL FAST_FORWARD FOR
                SELECT ProductProcessId, Priority, UseAllMachines
                FROM @Eval WHERE Triggered = 1
                ORDER BY Priority, ProductProcessId;
            OPEN procCur;
            FETCH NEXT FROM procCur INTO @Proc, @ProcPriority, @UseAll;

            WHILE @@FETCH_STATUS = 0
            BEGIN
                IF @UseAll = 1
                BEGIN
                    DECLARE machCur CURSOR LOCAL FAST_FORWARD FOR
                        SELECT MachineId
                        FROM dbo.PlanProductionMachineProcess
                        WHERE ProductProcessId = @Proc
                        ORDER BY ISNULL(Priority, 2147483647), MachineId;
                    OPEN machCur;
                    FETCH NEXT FROM machCur INTO @M;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, @Proc, @M, 0, @Version, @Section);
                        SET @Priority += 1;
                        FETCH NEXT FROM machCur INTO @M;
                    END
                    CLOSE machCur;
                    DEALLOCATE machCur;
                END
                ELSE
                BEGIN
                    SET @M = NULL;
                    SELECT TOP 1 @M = ppm.MachineId
                    FROM dbo.PlanProductionMachineProcess ppm
                    LEFT JOIN dbo.PlanProductionMachineLimit pml
                        ON LTRIM(RTRIM(pml.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
                    WHERE ppm.ProductProcessId = @Proc
                      AND (pml.id IS NULL
                           OR ((pml.MaxLength IS NULL OR pml.MaxLength >= @Length)
                               AND (pml.ColorQty IS NULL OR pml.ColorQty >= @ColorQty)
                               AND (pml.JoinType IS NULL
                                    OR LTRIM(RTRIM(pml.JoinType)) = N''
                                    OR LTRIM(RTRIM(pml.JoinType)) = CAST(@JointTypeId AS NVARCHAR(10)))))
                    ORDER BY ISNULL(ppm.Priority, 2147483647), ppm.MachineId;

                    IF @M IS NULL
                        SELECT TOP 1 @M = MachineId
                        FROM dbo.PlanProductionMachineProcess
                        WHERE ProductProcessId = @Proc
                        ORDER BY ISNULL(Priority, 2147483647), MachineId;

                    IF @M IS NOT NULL
                    BEGIN
                        INSERT INTO #Steps VALUES (@Priority, @Item, @Proc, @M, 0, @Version, @Section);
                        SET @Priority += 1;
                    END
                END

                FETCH NEXT FROM procCur INTO @Proc, @ProcPriority, @UseAll;
            END
            CLOSE procCur;
            DEALLOCATE procCur;

            -- زنجیرهٔ مرحلهٔ بعد برای سازگاری با WinForms/SPهای قدیمی
            UPDATE s
            SET NextProductProcessId = ISNULL((
                SELECT TOP 1 n.ProductProcessId
                FROM #Steps n
                WHERE n.ItemProd = s.ItemProd AND n.Version = s.Version AND n.Section = s.Section
                  AND n.Priority > s.Priority
                ORDER BY n.Priority), 0)
            FROM #Steps s
            WHERE s.ItemProd = @Item AND s.Version = @Version AND s.Section = @Section;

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
               CAST(NULL AS NVARCHAR(100)) AS MachineId,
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
