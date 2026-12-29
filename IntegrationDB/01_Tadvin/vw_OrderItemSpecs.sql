-- ============================================================
-- IntegrationDB :: Tadvin.vw_OrderItemSpecs
-- منبع: TFMIS.dbo.SaleDetailCNSHeder
-- ستون‌های قدیمی ویو در DB حفظ شده‌اند:
--   OrderYear, CompanyId, DocumentType, OrderNo, OrderRow, MouldNo, WidthSheet,
--   LengthSheet, SurfaceSheet, JointTypeId
-- ستون‌های مصرف‌شده در افست Section=2 (برگه کار، انتخاب‌ها، شرط ظرفیت، گریدها):
--   کلیدها: ستون‌های قدیمی (OrderYear, CompanyId, DocumentType, OrderNo, OrderRow)
--   اتصال‌ها: IdPrint، JointTypeId (JointType)، IngratType، WindowPatchCount، CardBoardType،
--             Color1..Color5 (کد مدل رنگ؛ اتصال به vw_Models)
--   مقادیر نهایی: ColorQty، BargQty (Height)، BottomDoorSize، HeightLineSize، Edgesheet،
--                 ingratFact، NesbatBoresh (ColorPrice)، TirajMachine (SurfaceType)،
--                 MouldNoMakus (Vent)، PackageQty، PaletQty، MouldNo، WidthSheet، LengthSheet
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_OrderItemSpecs]
AS
SELECT
    CAST(s.SaleYear AS SMALLINT) AS OrderYear,                -- سال مالی (نام قدیمی)
    CAST(s.Compani AS SMALLINT) AS CompanyId,                 -- کد شرکت
    CAST(s.DocType AS TINYINT) AS DocumentType,               -- نوع سند
    CAST(s.DocNumber AS INT) AS OrderNo,                      -- شماره سند/سفارش
    CAST(s.DocRow AS INT) AS OrderRow,                        -- ردیف سند
    CAST(s.MouldNo AS DECIMAL(18, 4)) AS MouldNo,             -- مونتاژ/تعداد قالب
    CAST(s.WidthSheet AS FLOAT) AS WidthSheet,                -- عرض ورق
    CAST(s.LengthSheet AS FLOAT) AS LengthSheet,              -- طول ورق
    CAST(s.SurfaceSheet AS DECIMAL(18, 4)) AS SurfaceSheet,   -- سطح ورق (نام قدیمی)
    CAST(s.JointType AS NVARCHAR(10)) AS JointTypeId, -- کد نوع اتصال
    CAST(s.IdPrint AS NVARCHAR(50)) AS IdPrint, -- کارت چاپ (OrderMt/wizard)
    CAST(s.IngratType AS NVARCHAR(100)) AS IngratType, -- کد نوع ترکیب/ورق (به vw_IngratTypes)
    CAST(s.WindowPatchCount AS INT) AS WindowPatchCount,      -- کد چاپخانه (به vw_IngratModels)
    CAST(s.CardBoardType AS TINYINT) AS CardBoardType,        -- کد نوع مقوا (به vw_CardBoardTypes)
    CAST(s.Color1 AS NVARCHAR(50)) AS Color1, -- کد رنگ ۱ (به vw_Models)
    CAST(s.Color2 AS NVARCHAR(50)) AS Color2, -- کد رنگ ۲
    CAST(s.Color3 AS NVARCHAR(50)) AS Color3, -- کد رنگ ۳
    CAST(s.Color4 AS NVARCHAR(50)) AS Color4, -- کد رنگ ۴
    CAST(s.Color5 AS NVARCHAR(50)) AS Color5, -- کد رنگ ۵
    CAST((CASE WHEN LEN(s.Color1) > 0 THEN 1 ELSE 0 END) +
         (CASE WHEN LEN(s.Color2) > 0 THEN 1 ELSE 0 END) +
         (CASE WHEN LEN(s.Color3) > 0 THEN 1 ELSE 0 END) +
         (CASE WHEN LEN(s.Color4) > 0 THEN 1 ELSE 0 END) +
         (CASE WHEN LEN(s.Color5) > 0 THEN 1 ELSE 0 END) +
         (CASE WHEN LEN(s.Color6) > 0 THEN 1 ELSE 0 END) AS INT) AS ColorQty, -- تعداد رنگ
    CAST(s.Height AS DECIMAL(18, 4)) AS BargQty,              -- ارتفاع/تعداد برگ
    CAST(ISNULL(s.BottomDoorSize, 0) AS DECIMAL(18, 4)) AS BottomDoorSize, -- درب پایین
    CAST(ISNULL(s.HeightLineSize, 0) AS DECIMAL(18, 4)) AS HeightLineSize, -- خط ارتفاع
    CAST(ISNULL(s.Edgesheet, 0) AS DECIMAL(18, 4)) AS Edgesheet,           -- لبه ورق
    CAST(ISNULL(s.ingratFact, 0) AS DECIMAL(18, 4)) AS ingratFact,         -- ضریب ترکیب
    CAST(s.ColorPrice AS DECIMAL(18, 4)) AS NesbatBoresh,     -- نسبت برش
    CAST(s.SurfaceType AS DECIMAL(18, 4)) AS TirajMachine,    -- تیراژ ماشین
    CAST(s.Vent AS SMALLINT) AS MouldNoMakus,                 -- تعداد دهانه/ونتیل
    CAST(s.PackageQty AS DECIMAL(18, 4)) AS PackageQty,       -- تعداد در بسته
    CAST(s.PaletQty AS DECIMAL(18, 4)) AS PaletQty            -- تعداد در پالت
FROM TFMIS.dbo.SaleDetailCNSHeder AS s;
GO
