-- ============================================================
-- OffsetPlaning :: جداول کنترل دسترسی کاربر (همان سیستم پروژه جانمایی)
-- جداول: Admin, Role, ActionType, Action, RoleAction
-- شناسهٔ هویت از Auth (OpenID Connect) می‌آید؛ نام کاربری AD در Admin.Username است.
-- اجرا روی سرور تست 172.20.20.12 و دیتابیس OffsetPlaning
-- اسکریپت idempotent است؛ ردیف‌های تکراری اضافه نمی‌شوند.
-- ============================================================
USE [OffsetPlaning];
GO

IF OBJECT_ID('dbo.Role', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Role] (
        [RoleId] NVARCHAR(100) NOT NULL,
        [Description] NVARCHAR(MAX) NULL,
        [CreateDate] DATETIME NOT NULL CONSTRAINT [DF_Role_CreateDate] DEFAULT (getdate()),
        [CreateDateShow] NVARCHAR(100) NOT NULL,
        [Active] BIT NOT NULL CONSTRAINT [DF_Role_Active] DEFAULT ((1)),
        CONSTRAINT [PK_Role] PRIMARY KEY CLUSTERED ([RoleId] ASC)
    );
END
GO

IF OBJECT_ID('dbo.Admin', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Admin] (
        [AdminId] INT NOT NULL,                            -- شمارهٔ پرسنلی
        [RoleId] NVARCHAR(100) NOT NULL,
        [Username] NVARCHAR(100) NOT NULL,                 -- نام کاربری AD (preferred_username از Auth)
        [Password] NVARCHAR(MAX) NOT NULL,
        [Name] NVARCHAR(100) NOT NULL,
        [Lastname] NVARCHAR(100) NOT NULL,
        [Mobile] NVARCHAR(100) NULL,
        [EnterDate] DATETIME NOT NULL CONSTRAINT [DF_Admin_EnterDate] DEFAULT (getdate()),
        [EnterDateShow] NVARCHAR(100) NOT NULL,
        [Active] BIT NULL CONSTRAINT [DF_Admin_Active] DEFAULT ((1)),
        CONSTRAINT [PK_Admin] PRIMARY KEY CLUSTERED ([AdminId] ASC),
        CONSTRAINT [FK_Admin_Role] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Role] ([RoleId])
    );
END
GO

IF OBJECT_ID('dbo.ActionType', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ActionType] (
        [ActionTypeId] INT NOT NULL,
        [Name] NVARCHAR(100) NOT NULL,
        [Active] BIT NOT NULL CONSTRAINT [DF_ActionType_Active] DEFAULT ((1)),
        CONSTRAINT [PK_ActionType] PRIMARY KEY CLUSTERED ([ActionTypeId] ASC)
    );
END
GO

IF OBJECT_ID('dbo.Action', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Action] (
        [ActionId] NVARCHAR(500) NOT NULL,                 -- مسیر صفحه یا شناسهٔ بخش/منو/دکمه
        [ActionTypeId] INT NOT NULL,
        [Name] NVARCHAR(1000) NOT NULL,
        [Link] NVARCHAR(MAX) NULL,
        [Active] BIT NOT NULL CONSTRAINT [DF_Action_Active] DEFAULT ((1)),
        CONSTRAINT [PK_Action] PRIMARY KEY CLUSTERED ([ActionId] ASC),
        CONSTRAINT [FK_Action_ActionType] FOREIGN KEY ([ActionTypeId]) REFERENCES [dbo].[ActionType] ([ActionTypeId])
    );
END
GO

IF OBJECT_ID('dbo.RoleAction', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RoleAction] (
        [RoleId] NVARCHAR(100) NOT NULL,
        [ActionId] NVARCHAR(500) NOT NULL,
        CONSTRAINT [PK_RoleAction] PRIMARY KEY CLUSTERED ([RoleId] ASC, [ActionId] ASC),
        CONSTRAINT [FK_RoleAction_Role] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Role] ([RoleId]),
        CONSTRAINT [FK_RoleAction_Action] FOREIGN KEY ([ActionId]) REFERENCES [dbo].[Action] ([ActionId])
    );
END
GO

-- ============================================================
-- ردیف‌های ActionType (کپی از جدول جانمایی)
-- ============================================================
INSERT INTO dbo.ActionType (ActionTypeId, Name, Active)
SELECT v.ActionTypeId, v.Name, 1
FROM (VALUES
    (1, N'صفحه'),
    (2, N'دکمه'),
    (3, N'بخش'),
    (4, N'منو')
) AS v(ActionTypeId, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.ActionType t WHERE t.ActionTypeId = v.ActionTypeId);

-- ============================================================
-- ردیف‌های Role (کپی از جدول جانمایی)
-- ============================================================
INSERT INTO dbo.Role (RoleId, Description, CreateDate, CreateDateShow, Active)
SELECT v.RoleId, v.Description, v.CreateDate, v.CreateDateShow, 1
FROM (VALUES
    (N'Expert-IT', N'کارشناس آی تی', CONVERT(DATETIME, '2025-09-29T10:17:50.863', 126), N'1404/07/07'),
    (N'Officer-IT', N'مسئول آی تی', CONVERT(DATETIME, '2025-09-29T10:22:14.710', 126), N'1404/07/07')
) AS v(RoleId, Description, CreateDate, CreateDateShow)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Role r WHERE r.RoleId = v.RoleId);

-- ============================================================
-- ردیف Admin شماره 7104 (کپی از جدول جانمایی)
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM dbo.Admin WHERE AdminId = 7104)
    INSERT INTO dbo.Admin (AdminId, RoleId, Username, Password, Name, Lastname, Mobile, EnterDate, EnterDateShow, Active)
    VALUES (7104, N'Officer-IT', N'e.babaei',
            N'c419d062269780456ef40e7811e97955a2e5cdef96c855e176a51d76636b93d47F248C66A4E5CE7B124853DEAA2ABC4C124A81563519A648164EAB0093B1F2FB7DF6598D34F2CAD07701F1EB1661C903',
            N'احسان', N'بابایی', N'09363925556',
            CONVERT(DATETIME, '2025-09-29T10:22:58.437', 126), N'1404/07/07', 1);

-- ============================================================
-- ردیف‌های Action (موارد ارجاع‌شده در RoleAction نقش Officer-IT + صفحات افست)
-- ============================================================
INSERT INTO dbo.Action (ActionId, ActionTypeId, Name, Link, Active)
SELECT v.ActionId, v.ActionTypeId, v.Name, v.Link, 1
FROM (VALUES
    -- کپی از جانمایی (صفحات)
    (N'/Admin/Detail', 1, N'صفحه جزییات کاربر', N'/Admin/Detail'),
    (N'/Admin/List', 1, N'صفحه لیست کاربران', N'/Admin/List'),
    (N'/Admin/Profile', 1, N'صفحه پروفایل کاربری', N'/Admin/Profile'),
    (N'/Divided/List', 1, N'صفحه لیست منقسم ها', N'/Divided/List'),
    (N'/Jack/List', 1, N'صفحه لیست جک ها', N'/Jack/List'),
    (N'/Locations/Detail', 1, N'جزییات مکان', N'/Locations/Detail'),
    (N'/Locations/List', 1, N'صفحه مکان ها', N'/Locations/List'),
    (N'/Palet/List', 1, N'صفحه لیست پالت ها', N'/Palet/List'),
    (N'/Pallet/Entry', 1, N'صفحه ورود پالت', N'/Pallet/Entry'),
    (N'/Pallet/Receipt', 1, N'صفحه رسید پالت', N'/Pallet/Receipt'),
    (N'/ReceiptLocations/Fill', 1, N'صفحه پر کردن جانمایی', N'/ReceiptLocations/Fill'),
    (N'/ReceiptLocations/Free', 1, N'صفحه برداشت پالت', N'/ReceiptLocations/Free'),
    (N'/ReceiptLocations/History', 1, N'صفحه تاریخچه جانمایی', N'/ReceiptLocations/History'),
    (N'/Report/CustomerOrders', 1, N'صفحه گزارش سفارشات مشتری', N'/Report/CustomerOrders'),
    (N'/Report/FillInv', 1, N'صفحه گزارش مغایرت انبار', N'/Report/FillInv'),
    (N'/Report/FillLocations', 1, N'صفحه گزارش قفسه های جانمایی', N'/Report/FillLocations'),
    (N'/Report/FreeLocations', 1, N'صفحه گزارش قفسه های خالی', N'/Report/FreeLocations'),
    (N'/Report/PrintOrder', 1, N'صفحه گزارش سفارشنامه', N'/Report/PrintOrder'),
    (N'/Report/Receipts', 1, N'صفحه گزارش پالت های رسیدی', N'/Report/Receipts'),
    (N'/Role/List', 1, N'صفحه لیست نقش ها', N'/Role/List'),
    (N'/ShiftWork/List', 1, N'صفحه شیفت کاری ها', N'/ShiftWork/List'),
    (N'/Straps/List', 1, N'صفحه تسمه ها', N'/Straps/List'),
    -- کپی از جانمایی (دکمه و منو)
    (N'Button-EditReceiptAfterDoc', 2, N'دکمه تغییر اطلاعات پالت رسیدی بعد از سند خوردن', NULL),
    (N'Menu-BaseInfo', 4, N'منوهای اطلاعات پایه', NULL),
    (N'Menu-ReceiptLocations', 4, N'منوی جانمایی', NULL),
    (N'Menu-Report', 4, N'منوی گزارشات', NULL),
    -- صفحات فعلی افست
    (N'/', 1, N'صفحه داشبورد', N'/'),
    (N'/Orders', 1, N'صفحه سفارش‌های فروش', N'/Orders'),
    (N'/Technology', 1, N'صفحه تکنولوژی ساخت', N'/Technology'),
    (N'/Settings/Technology', 1, N'صفحه تنظیمات تکنولوژی ساخت', N'/Settings/Technology'),
    (N'/Planning', 1, N'صفحه برنامه‌ریزی', N'/Planning'),
    (N'/Perform', 1, N'صفحه ثبت عملکرد', N'/Perform'),
    (N'/Tools', 1, N'صفحه قالب و ابزار', N'/Tools'),
    (N'/Reports', 1, N'صفحه گزارش‌ها', N'/Reports')
) AS v(ActionId, ActionTypeId, Name, Link)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Action a WHERE a.ActionId = v.ActionId);

-- ============================================================
-- ردیف‌های RoleAction نقش Officer-IT (کپی از جانمایی + صفحات فعلی افست)
-- ============================================================
INSERT INTO dbo.RoleAction (RoleId, ActionId)
SELECT N'Officer-IT', v.ActionId
FROM (VALUES
    (N'/Admin/Detail'),
    (N'/Admin/List'),
    (N'/Admin/Profile'),
    (N'/Divided/List'),
    (N'/Jack/List'),
    (N'/Locations/Detail'),
    (N'/Locations/List'),
    (N'/Palet/List'),
    (N'/Pallet/Entry'),
    (N'/Pallet/Receipt'),
    (N'/ReceiptLocations/Fill'),
    (N'/ReceiptLocations/Free'),
    (N'/ReceiptLocations/History'),
    (N'/Report/CustomerOrders'),
    (N'/Report/FillInv'),
    (N'/Report/FillLocations'),
    (N'/Report/FreeLocations'),
    (N'/Report/PrintOrder'),
    (N'/Report/Receipts'),
    (N'/Role/List'),
    (N'/ShiftWork/List'),
    (N'/Straps/List'),
    (N'Button-EditReceiptAfterDoc'),
    (N'Menu-BaseInfo'),
    (N'Menu-ReceiptLocations'),
    (N'Menu-Report'),
    (N'/'),
    (N'/Orders'),
    (N'/Technology'),
    (N'/Settings/Technology'),
    (N'/Planning'),
    (N'/Perform'),
    (N'/Tools'),
    (N'/Reports')
) AS v(ActionId)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.RoleAction ra WHERE ra.RoleId = N'Officer-IT' AND ra.ActionId = v.ActionId
);
GO

-- ============================================================
-- Stored Procedures کنترل دسترسی (همان تعریف پروژه جانمایی)
-- ============================================================
CREATE OR ALTER PROC [dbo].[Sp_GetAllowRoleAction]
    @RoleId NVARCHAR(50), @ActionId NVARCHAR(250)
AS
SELECT CASE WHEN COUNT(ra.RoleId) = 1 THEN 1 ELSE 0 END AS Allow
FROM dbo.RoleAction AS ra
INNER JOIN dbo.Action AS a ON a.ActionId = ra.ActionId AND a.Active = 1
INNER JOIN dbo.Role AS r ON r.RoleId = ra.RoleId AND r.Active = 1
WHERE ra.RoleId = @RoleId AND ra.ActionId = @ActionId;
GO

CREATE OR ALTER PROC [dbo].[SP_RoleActions]
    @RoleId NVARCHAR(50)
AS
SELECT
    a.ActionId, at.Name AS ActionTypeName, a.Name, a.Link,
    CASE WHEN ra.ActionId IS NULL THEN 0 ELSE 1 END AS Access
FROM dbo.Action AS a
LEFT JOIN dbo.RoleAction AS ra ON ra.ActionId = a.ActionId AND ra.RoleId = @RoleId
INNER JOIN dbo.ActionType AS at ON at.ActionTypeId = a.ActionTypeId
WHERE a.Active = 1
ORDER BY at.ActionTypeId, a.ActionId;
GO

CREATE OR ALTER PROC [dbo].[Sp_GetErpUser]
    @UserId INT
AS
SELECT
    UserId, FirstName, LastName, CostCenterId, BirthDate, ExitDate, SexId, SexName, JobId, JobName, CostCenterName, IsActive
FROM IntegrationDB.Integration.vw_ERP_Users
WHERE UserId = @UserId;
GO
