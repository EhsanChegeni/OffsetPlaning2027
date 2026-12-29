-- ============================================================
-- IntegrationDB :: Tadvin.Sp_RemoveOrderPlanRequest
-- حذف درخواست برنامه‌ریزی تدوین از TFMIS.dbo.PlanRqstHeder و PlanRqstDetail
-- توجه: دسترسی مستقیم به TFMIS فقط در لایهٔ Tadvin داخل IntegrationDB انجام می‌شود.
-- ورودی: @SaleYear, @Section, @DocNumber و در صورت نیاز @Stores (لیست انبارها با کاما)
--        اگر @Stores خالی باشد، انبارها از سفارش در ویوی Tadvin.vw_Orders خوانده می‌شوند.
-- خروجی: ندارد؛ در صورت خطا RAISERROR می‌دهد.
-- اجرا با sqlcmd -f 65001 (به دلیل متن فارسی)
-- ============================================================
CREATE OR ALTER PROC [Tadvin].[Sp_RemoveOrderPlanRequest]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT,
    @Stores NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PlanTerm INT = CAST(SUBSTRING(CAST(@SaleYear AS VARCHAR(4)), 2, 3) + '12' AS INT);

    IF NULLIF(LTRIM(RTRIM(@Stores)), N'') IS NULL
    BEGIN
        SELECT @Stores = STUFF((
            SELECT N',' + CAST(Store AS NVARCHAR(10))
            FROM (SELECT DISTINCT Store
                  FROM [Tadvin].[vw_Orders]
                  WHERE DocumentType = 62 AND Store IN (6, 7)
                    AND OrderYear = @SaleYear AND SectionId = @Section AND OrderNo = @DocNumber) AS s
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 1, N'');
    END

    IF NULLIF(LTRIM(RTRIM(@Stores)), N'') IS NULL
        RETURN;

    CREATE TABLE #Stores (Store INT PRIMARY KEY);
    INSERT INTO #Stores (Store)
    SELECT DISTINCT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
    FROM STRING_SPLIT(@Stores, ',')
    WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;

    DELETE d FROM TFMIS.dbo.PlanRqstDetail AS d
    WHERE d.PlanTerm = @PlanTerm AND d.DocType = 62 AND d.FormType = 0
      AND d.DocNumber = @DocNumber
      AND d.Store IN (SELECT Store FROM #Stores);

    DELETE h FROM TFMIS.dbo.PlanRqstHeder AS h
    WHERE h.PlanTerm = @PlanTerm AND h.DocType = 62 AND h.FormType = 0
      AND h.DocNumber = @DocNumber
      AND h.Store IN (SELECT Store FROM #Stores);
END
GO
