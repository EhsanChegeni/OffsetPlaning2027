-- ============================================================
-- OffsetPlaning :: تنظیمات تکنولوژی ساخت
-- جداول: PlanMTProcessSetting، PlanMTProcessCondition + تابع کمکی ارزیابی شرط
-- دادهٔ اولیه از سابقهٔ PlanMTItem و الگوریتم فعلی Sp_ReceiveOrder استخراج شده است.
-- اجرا روی سرور تست/اصلی با sqlcmd -f 65001 (به دلیل متن فارسی)
-- ============================================================
USE [OffsetPlaning];
GO

IF OBJECT_ID('dbo.PlanMTProcessSetting', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.PlanMTProcessSetting (
        Section SMALLINT NOT NULL CONSTRAINT DF_PlanMTProcessSetting_Section DEFAULT (2),
        ProductProcessId INT NOT NULL,
        Priority INT NOT NULL CONSTRAINT DF_PlanMTProcessSetting_Priority DEFAULT (1000),
        Active BIT NOT NULL CONSTRAINT DF_PlanMTProcessSetting_Active DEFAULT (1),
        UseAllMachines BIT NOT NULL CONSTRAINT DF_PlanMTProcessSetting_UseAllMachines DEFAULT (0),
        Notes NVARCHAR(300) NULL,
        CONSTRAINT PK_PlanMTProcessSetting PRIMARY KEY CLUSTERED (Section, ProductProcessId)
    );
END
GO

IF OBJECT_ID('dbo.PlanMTProcessCondition', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.PlanMTProcessCondition (
        ConditionId INT IDENTITY(1,1) NOT NULL,
        Section SMALLINT NOT NULL CONSTRAINT DF_PlanMTProcessCondition_Section DEFAULT (2),
        ProductProcessId INT NOT NULL,
        GroupNo INT NOT NULL CONSTRAINT DF_PlanMTProcessCondition_GroupNo DEFAULT (1),
        OrderField NVARCHAR(50) NOT NULL,
        Operator NVARCHAR(20) NOT NULL,
        Value NVARCHAR(100) NULL,
        CONSTRAINT PK_PlanMTProcessCondition PRIMARY KEY CLUSTERED (ConditionId)
    );
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PlanMTProcessCondition_Process' AND object_id = OBJECT_ID('dbo.PlanMTProcessCondition'))
    CREATE INDEX IX_PlanMTProcessCondition_Process ON dbo.PlanMTProcessCondition (Section, ProductProcessId, GroupNo);
GO

-- ------------------------------------------------------------
-- تابع ارزیابی یک شرط روی اطلاعات سفارش
-- فیلدها: Always, ColorQty, IdPrint, DownColor, LocalVarnished, Uv, UVPrint, LocalUV,
--          Inlay, Silver, FittingBox, Windowich, JointTypeId, OrderDot,
--          LengthSheet, CountItem, CountProduct
-- عملگرها: =, <>, >, >=, <, <=, hasValue, isNull, always
-- ------------------------------------------------------------
CREATE OR ALTER FUNCTION dbo.fn_PlanMTConditionMatch
(
    @Field NVARCHAR(50), @Op NVARCHAR(20), @Value NVARCHAR(100),
    @ColorQty INT, @IdPrint NVARCHAR(50), @DownColor DECIMAL(18, 4),
    @LocalVarnished BIT, @Uv BIT, @UVPrint BIT, @LocalUV BIT, @Inlay BIT, @Silver BIT,
    @FittingBox BIT, @Windowich BIT, @JointTypeId INT, @OrderDot NVARCHAR(100),
    @Length FLOAT, @CountItem INT, @CountProduct INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @actual NVARCHAR(200) = NULL;
    DECLARE @txt NVARCHAR(200), @n DECIMAL(18, 4), @v DECIMAL(18, 4);
    SET @Op = LOWER(LTRIM(RTRIM(ISNULL(@Op, N''))));
    SET @Field = LTRIM(RTRIM(ISNULL(@Field, N'')));
    SET @Value = LTRIM(RTRIM(ISNULL(@Value, N'')));

    IF @Field = N'Always'
    BEGIN
        IF @Op = N'always' RETURN 1;
        RETURN 0;
    END

    SET @actual = CASE @Field
        WHEN N'ColorQty' THEN CAST(ISNULL(@ColorQty, 0) AS NVARCHAR(50))
        WHEN N'IdPrint' THEN ISNULL(@IdPrint, N'')
        WHEN N'DownColor' THEN CAST(@DownColor AS NVARCHAR(50))
        WHEN N'LocalVarnished' THEN CAST(ISNULL(@LocalVarnished, 0) AS NVARCHAR(50))
        WHEN N'Uv' THEN CAST(ISNULL(@Uv, 0) AS NVARCHAR(50))
        WHEN N'UVPrint' THEN CAST(ISNULL(@UVPrint, 0) AS NVARCHAR(50))
        WHEN N'LocalUV' THEN CAST(ISNULL(@LocalUV, 0) AS NVARCHAR(50))
        WHEN N'Inlay' THEN CAST(ISNULL(@Inlay, 0) AS NVARCHAR(50))
        WHEN N'Silver' THEN CAST(ISNULL(@Silver, 0) AS NVARCHAR(50))
        WHEN N'FittingBox' THEN CAST(ISNULL(@FittingBox, 0) AS NVARCHAR(50))
        WHEN N'Windowich' THEN CAST(ISNULL(@Windowich, 0) AS NVARCHAR(50))
        WHEN N'JointTypeId' THEN CAST(ISNULL(@JointTypeId, 0) AS NVARCHAR(50))
        WHEN N'OrderDot' THEN ISNULL(@OrderDot, N'')
        WHEN N'LengthSheet' THEN CAST(ISNULL(@Length, 0) AS NVARCHAR(50))
        WHEN N'CountItem' THEN CAST(ISNULL(@CountItem, 0) AS NVARCHAR(50))
        WHEN N'CountProduct' THEN CAST(ISNULL(@CountProduct, 0) AS NVARCHAR(50))
        ELSE NULL
    END;

    IF @Field IN (N'IdPrint', N'OrderDot')
    BEGIN
        SET @txt = LTRIM(RTRIM(ISNULL(@actual, N'')));
        IF @Op = N'hasValue'
        BEGIN
            IF @txt <> N'' AND UPPER(@txt) <> N'NULL' RETURN 1;
            RETURN 0;
        END
        IF @Op = N'isNull'
        BEGIN
            IF @txt = N'' OR UPPER(@txt) = N'NULL' RETURN 1;
            RETURN 0;
        END
        IF @Op = N'='
        BEGIN
            IF @txt = @Value RETURN 1;
            RETURN 0;
        END
        IF @Op = N'<>'
        BEGIN
            IF @txt <> @Value RETURN 1;
            RETURN 0;
        END
        RETURN 0;
    END

    IF @Field IN (N'ColorQty', N'DownColor', N'LocalVarnished', N'Uv', N'UVPrint', N'LocalUV',
                  N'Inlay', N'Silver', N'FittingBox', N'Windowich', N'JointTypeId', N'LengthSheet',
                  N'CountItem', N'CountProduct')
    BEGIN
        IF @actual IS NULL RETURN 0;
        SET @n = TRY_CAST(@actual AS DECIMAL(18, 4));
        SET @v = TRY_CAST(@Value AS DECIMAL(18, 4));
        IF @n IS NULL OR @v IS NULL RETURN 0;
        IF @Op = N'='  BEGIN IF @n =  @v RETURN 1; RETURN 0; END
        IF @Op = N'<>' BEGIN IF @n <> @v RETURN 1; RETURN 0; END
        IF @Op = N'>'  BEGIN IF @n >  @v RETURN 1; RETURN 0; END
        IF @Op = N'>=' BEGIN IF @n >= @v RETURN 1; RETURN 0; END
        IF @Op = N'<'  BEGIN IF @n <  @v RETURN 1; RETURN 0; END
        IF @Op = N'<=' BEGIN IF @n <= @v RETURN 1; RETURN 0; END
        RETURN 0;
    END

    RETURN 0;
END
GO

-- ------------------------------------------------------------
-- دادهٔ اولیهٔ تنظیمات (فقط اگر خالی باشد؛ تغییرات کاربر بازنویسی نمی‌شود)
-- اولویت‌ها از ترتیب رایج مراحل در PlanMTItem و الگوریتم WinForms گرفته شده است
-- ------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.PlanMTProcessSetting WHERE Section = 2)
BEGIN
    INSERT INTO dbo.PlanMTProcessSetting (Section, ProductProcessId, Priority, Active, UseAllMachines, Notes)
    VALUES
        (2, 21, 10,  1, 1, N'برش - هر سه دستگاه برش به ترتیب اولویت'),
        (2, 22, 20,  1, 0, N'چاپ رو'),
        (2, 23, 25,  1, 0, N'چاپ پشت'),
        (2, 24, 30,  1, 0, N'ورنی موضعی'),
        (2, 25, 40,  1, 0, N'یووی'),
        (2, 30, 50,  1, 0, N'برجسته'),
        (2, 32, 55,  1, 0, N'یووی هایبرید'),
        (2, 26, 60,  1, 0, N'طلاکوب'),
        (2, 48, 70,  1, 0, N'نقره‌کوب'),
        (2, 27, 80,  1, 0, N'دایکات'),
        (2, 28, 90,  1, 0, N'ویندوپچ'),
        (2, 29, 100, 1, 0, N'چسب'),
        (2, 31, 110, 1, 0, N'پوشال و بسته‌بندی');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.PlanMTProcessCondition WHERE Section = 2)
BEGIN
    -- شرط‌های هر فرآیند: ردیف‌های یک GroupNo با هم AND و گروه‌های مختلف با هم OR هستند
    INSERT INTO dbo.PlanMTProcessCondition (Section, ProductProcessId, GroupNo, OrderField, Operator, Value)
    VALUES
        -- 21 برش: همیشه
        (2, 21, 1, N'Always', N'always', NULL),
        -- 22 چاپ رو: تعداد رنگ >= 1 یا کارت چاپ داشته باشد
        (2, 22, 1, N'ColorQty', N'>=', N'1'),
        (2, 22, 2, N'IdPrint', N'hasValue', NULL),
        -- 23 چاپ پشت: رنگ پشت داشته باشد
        (2, 23, 1, N'DownColor', N'<>', N'0'),
        -- 24 ورنی موضعی
        (2, 24, 1, N'LocalVarnished', N'=', N'1'),
        -- 25 یووی: یووی یا یووی موضعی
        (2, 25, 1, N'Uv', N'=', N'1'),
        (2, 25, 2, N'LocalUV', N'=', N'1'),
        -- 30 برجسته: طلاکوبی بدون یووی و ورنی موضعی
        (2, 30, 1, N'Inlay', N'=', N'1'),
        (2, 30, 1, N'Uv', N'=', N'0'),
        (2, 30, 1, N'LocalVarnished', N'=', N'0'),
        -- 32 یووی هایبرید
        (2, 32, 1, N'UVPrint', N'=', N'1'),
        -- 26 طلاکوب
        (2, 26, 1, N'Inlay', N'=', N'1'),
        -- 48 نقره‌کوب
        (2, 48, 1, N'Silver', N'=', N'1'),
        -- 27 دایکات: جعبه مونتاژی یا کد دایکات
        (2, 27, 1, N'FittingBox', N'=', N'1'),
        (2, 27, 2, N'OrderDot', N'hasValue', NULL),
        -- 28 ویندوپچ
        (2, 28, 1, N'Windowich', N'=', N'1'),
        -- 29 چسب: نوع اتصال > 3 و سفارش چندردیفی
        (2, 29, 1, N'JointTypeId', N'>', N'3'),
        (2, 29, 1, N'CountItem', N'<>', N'0'),
        -- 31 پوشال و بسته‌بندی: همیشه
        (2, 31, 1, N'Always', N'always', NULL);
END
GO

-- اولویت دستگاه‌های برش و بسته‌بندی که در جدول قدیمی NULL بوده‌اند
UPDATE ppm
SET Priority = v.Priority
FROM dbo.PlanProductionMachineProcess ppm
JOIN (VALUES
    (21, N'SHEETER', 1),
    (21, N'PolarEMC', 2),
    (21, N'polar1151', 3),
    (31, N'Sputtering|Packaging', 1)
) AS v(ProductProcessId, MachineId, Priority)
    ON ppm.ProductProcessId = v.ProductProcessId
   AND LTRIM(RTRIM(ppm.MachineId)) = LTRIM(RTRIM(v.MachineId))
WHERE ppm.Priority IS NULL;
GO
