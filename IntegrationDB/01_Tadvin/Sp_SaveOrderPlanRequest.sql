-- ============================================================
-- IntegrationDB :: Tadvin.Sp_SaveOrderPlanRequest
-- ثبت/به‌روزرسانی درخواست برنامه‌ریزی تدوین در TFMIS.dbo.PlanRqstHeder و PlanRqstDetail
-- توجه: دسترسی مستقیم به TFMIS فقط در لایهٔ Tadvin داخل IntegrationDB انجام می‌شود؛
--       برنامه‌ها فقط از لایهٔ Integration (Sp_ERP_* / vw_ERP_*) استفاده می‌کنند.
-- ورودی: مشخصات سفارش + تاریخ دریافت + کد کاربر (پیش‌فرض WinForms: 6210)
-- خروجی: ندارد؛ در صورت خطا RAISERROR می‌دهد تا ترنزکشن فراخوان برگردد.
-- اجرا با sqlcmd -f 65001 (به دلیل متن فارسی)
-- ============================================================
CREATE OR ALTER PROC [Tadvin].[Sp_SaveOrderPlanRequest]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT,
    @ReceiveDate NVARCHAR(10),
    @UserCode NVARCHAR(20) = N'6210'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PlanTerm INT = CAST(SUBSTRING(CAST(@SaleYear AS VARCHAR(4)), 2, 3) + '12' AS INT);
    DECLARE @DocNoC CHAR(10) = CAST(@DocNumber AS CHAR(10));

    CREATE TABLE #Rows (
        Seq INT IDENTITY(1, 1) PRIMARY KEY,
        OrderRow INT NOT NULL,
        ItemProd VARCHAR(20) COLLATE DATABASE_DEFAULT NOT NULL,
        Store INT NOT NULL,
        TotalQty INT NOT NULL
    );

    INSERT INTO #Rows (OrderRow, ItemProd, Store, TotalQty)
    SELECT
        CAST(sd.OrderRow AS INT),
        RTRIM(CAST(sd.ProductId AS VARCHAR(20))),
        CAST(sd.Store AS INT),
        CAST(sd.Quantity AS INT)
    FROM [Tadvin].[vw_Orders] AS h
    INNER JOIN [Tadvin].[vw_OrderItems] AS sd
        ON sd.OrderYear = h.OrderYear
       AND sd.CompanyId = h.CompanyId
       AND sd.DocumentType = h.DocumentType
       AND sd.OrderNo = h.OrderNo
       AND sd.SectionId = h.SectionId
       AND sd.Store = h.Store
    WHERE h.DocumentType = 62
      AND h.Store IN (6, 7)
      AND h.OrderYear = @SaleYear
      AND h.SectionId = @Section
      AND h.OrderNo = @DocNumber
    ORDER BY sd.OrderRow;

    IF NOT EXISTS (SELECT 1 FROM #Rows)
    BEGIN
        RAISERROR(N'ردیفی برای ثبت درخواست برنامه‌ریزی تدوین پیدا نشد.', 16, 1);
        RETURN;
    END

    -- حذف رکوردهای قبلی همان سفارش (ثبت مجدد/ایمن)
    DELETE d FROM TFMIS.dbo.PlanRqstDetail AS d
    WHERE d.PlanTerm = @PlanTerm AND d.DocType = 62 AND d.FormType = 0
      AND d.DocNumber = @DocNumber
      AND d.Store IN (SELECT DISTINCT Store FROM #Rows);

    DELETE h FROM TFMIS.dbo.PlanRqstHeder AS h
    WHERE h.PlanTerm = @PlanTerm AND h.DocType = 62 AND h.FormType = 0
      AND h.DocNumber = @DocNumber
      AND h.Store IN (SELECT DISTINCT Store FROM #Rows);

    INSERT INTO TFMIS.dbo.PlanRqstHeder
        (PlanTerm, Compani, Store, DocType, FormType, DocNumber, DocRow, DocDate, ItemNo,
         ProdRqstQty, InvUnit, AccesQty, AccesUnit, OrderNo, DemanDate, AdaptQty, UserCode,
         Subject1, Subject2, Subject3, Subject4, Subject5, ProdStep, ProdSerial, IssuItemNo,
         IssuStep, RqstType, RecDate, Precedence, PrintCnt)
    SELECT @PlanTerm, 1, Store, 62, 0, @DocNumber, CAST(Seq AS SMALLINT), @ReceiveDate,
           CAST(ItemProd AS CHAR(20)), TotalQty, '0', 0, '0', @DocNoC, @ReceiveDate, 0,
           CAST(@UserCode AS CHAR(10)), 0, 0, N'0', N'0', N'0', 0, N'0', '0', 0, 0, '0', 0, 0
    FROM #Rows;

    INSERT INTO TFMIS.dbo.PlanRqstDetail
        (PlanTerm, Compani, Store, DocType, FormType, DocNumber, DocRow, Batch, DocDate, ItemNo,
         ProdStep, ProdSerial, Serial, BatchRqstQty, InvUnit, AccesQty, AccesUnit, OrderNo,
         DemanDate, AdaptQty, Subject1, Subject2, Subject3, LengthSheet, WidthSheet, Status,
         IngratType, MaterialQTY, IngratModel, SetDate, BomId, Precedence, SetBomDate,
         BomSetDate, FactoryStore)
    SELECT @PlanTerm, 1, Store, 62, 0, @DocNumber, CAST(Seq AS SMALLINT), 1, @ReceiveDate,
           CAST(ItemProd AS CHAR(20)), 0, N'0', '0', TotalQty, NULL, 0, '0', @DocNoC,
           '0', 0, 0, 0, N'0', 0, 0, 0, '0', 0, '0', @ReceiveDate, 0, 0, @ReceiveDate, '0', 0
    FROM #Rows;
END
GO
