-- ============================================================
-- OffsetPlaning :: تلورانس ساخت (سطح ورق) - تابع مشترک
-- معادل دقیق SP_GetAllowToleranceTemporary در WinForms:
--   @IdCustomer   = شناسه مشتری
--   @OrderQty     = تیراژ برگ (NetQty / MouldNo)
--   @HaveUV       = 1 اگر کارت چاپ LocalUV داشته باشد، وگرنه 0
-- خروجی: درصد تلورانس (0 اگر ردیفی پیدا نشود)
-- استفاده در همهٔ SPها/کوئری‌ها: dbo.fn_GetAllowTolerance(@CustomerId, @OrderQty, @HaveUV)
-- اجرا با sqlcmd -f 65001
-- ============================================================
USE [OffsetPlaning];
GO

CREATE OR ALTER FUNCTION [dbo].[fn_GetAllowTolerance]
(
    @CustomerId INT,
    @OrderQty INT,
    @HaveUV INT
)
RETURNS DECIMAL(3, 1)
AS
BEGIN
    DECLARE @AllowTolerance DECIMAL(3, 1) = 0;

    SELECT TOP (1)
        @AllowTolerance = CAST(t.AllowTolerance AS DECIMAL(3, 1))
    FROM dbo.PlanOffsetBuildToleranceTemporary AS t
    WHERE (t.CustomerId = @CustomerId OR t.CustomerId = 0)
      AND t.Active = 1
      AND (t.HaveUV = @HaveUV OR t.HaveUV = -1)
      AND (
            ((t.MinOrderQty <= @OrderQty AND t.MinOrderQty <> -1) OR t.MinOrderQty = -1)
            AND ((t.MaxOrderQty >= @OrderQty AND t.MaxOrderQty <> -1) OR t.MaxOrderQty = -1)
          )
    ORDER BY
        CASE WHEN t.CustomerId = @CustomerId THEN 0 ELSE 1 END,
        t.MaxOrderQty ASC;

    RETURN @AllowTolerance;
END
GO
