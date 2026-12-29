-- ============================================================
-- IntegrationDB :: Integration.Sp_ERP_RemoveOrderPlanRequest
-- واسط برنامه‌ها برای حذف درخواست برنامه‌ریزی تدوین؛ فقط لایهٔ Tadvin را صدا می‌زند.
-- ============================================================
CREATE OR ALTER PROC [Integration].[Sp_ERP_RemoveOrderPlanRequest]
    @SaleYear INT,
    @Section SMALLINT,
    @DocNumber INT,
    @Stores NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    EXEC [Tadvin].[Sp_RemoveOrderPlanRequest]
        @SaleYear = @SaleYear,
        @Section = @Section,
        @DocNumber = @DocNumber,
        @Stores = @Stores;
END
GO
