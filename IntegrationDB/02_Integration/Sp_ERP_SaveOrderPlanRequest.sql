-- ============================================================
-- IntegrationDB :: Integration.Sp_ERP_SaveOrderPlanRequest
-- واسط برنامه‌ها برای ثبت درخواست برنامه‌ریزی تدوین؛ فقط لایهٔ Tadvin را صدا می‌زند.
-- ============================================================
CREATE OR ALTER PROC [Integration].[Sp_ERP_SaveOrderPlanRequest]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT,
    @ReceiveDate NVARCHAR(10),
    @UserCode NVARCHAR(20) = N'6210'
AS
BEGIN
    SET NOCOUNT ON;

    EXEC [Tadvin].[Sp_SaveOrderPlanRequest]
        @SaleYear = @SaleYear,
        @Section = @Section,
        @DocNumber = @DocNumber,
        @ReceiveDate = @ReceiveDate,
        @UserCode = @UserCode;
END
GO
