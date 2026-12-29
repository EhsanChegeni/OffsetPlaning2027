-- ============================================================
-- IntegrationDB :: Tadvin.vw_PrintCards
-- منبع: TFMIS.dbo.PlanPrintColor
-- فقط ستون‌های مصرف‌شده در افست Section=2 (برگه کار، OrderMt/گریدها):
--   IdPrint, UpColor, DownColor, Varnished, Lithography, QalebSazi (Mould)،
--   Gold (Inlay)، uv، Cellophane، FittingBox، Windowich، LocalUV، LocalVarnished،
--   DiCut، OutstandingDiCut، UVPrint، silver
-- FormCount فقط در SELECT قدیمی بود و در هیچ فرم/گزارش/شرطی خوانده نمی‌شود.
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_PrintCards]
AS
SELECT
    CAST(p.IdPrint AS NVARCHAR(50)) AS IdPrint, -- کد کارت چاپ
    CAST(p.UpColor AS DECIMAL(18, 4)) AS UpColor,                       -- تعداد رنگ رو
    CAST(p.DownColor AS DECIMAL(18, 4)) AS DownColor,                   -- تعداد رنگ پشت
    CAST(ISNULL(p.Varnished, 0) AS BIT) AS Varnished,                   -- ورنی
    CAST(ISNULL(p.Lithography, 0) AS BIT) AS Lithography,               -- لیتوگرافی
    CAST(ISNULL(p.Mould, 0) AS BIT) AS QalebSazi,                       -- قالب‌سازی
    CAST(ISNULL(p.Inlay, 0) AS BIT) AS Gold,                            -- طلاکوب
    CAST(ISNULL(p.Uv, 0) AS BIT) AS uv,                                 -- یووی
    CAST(ISNULL(p.Cellophane, 0) AS BIT) AS Cellophane,                 -- سلفون
    CAST(ISNULL(p.FittingBox, 0) AS BIT) AS FittingBox,                 -- فیتینگ باکس
    CAST(ISNULL(p.Windowich, 0) AS BIT) AS Windowich,                   -- پنجره
    CAST(ISNULL(p.LocalUV, 0) AS BIT) AS LocalUV,                       -- یووی موضعی
    CAST(ISNULL(p.LocalVarnished, 0) AS BIT) AS LocalVarnished,         -- ورنی موضعی
    CAST(ISNULL(p.DiCut, 0) AS BIT) AS DiCut,                           -- دایکات
    CAST(ISNULL(p.OutstandingDiCut, 0) AS BIT) AS OutstandingDiCut,     -- دایکات برجسته
    CAST(ISNULL(p.UVPrint, 0) AS BIT) AS UVPrint,                       -- یووی هایبرید
    CAST(ISNULL(p.silver, 0) AS BIT) AS silver                          -- نقره‌کوب
FROM TFMIS.dbo.PlanPrintColor AS p;
GO
