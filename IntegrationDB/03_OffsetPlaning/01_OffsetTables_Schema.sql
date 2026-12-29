-- ============================================================
-- OffsetPlaning schema script (generated from MISTEST).
-- Run manually on test server 172.20.20.12 on an empty OffsetPlaning DB.
-- ============================================================
USE [OffsetPlaning];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- ---------- Accessories ----------
IF OBJECT_ID('dbo.Accessories', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[Accessories] (
    [AccessoriesId] int IDENTITY(1,1) NOT NULL,
    [Section] smallint NOT NULL,
    [Name] nvarchar(50) NOT NULL,
    [Priority] int NOT NULL CONSTRAINT [DF_Accessories_Priority] DEFAULT ((0)),
    [Active] bit NOT NULL CONSTRAINT [DF_Accessories_Active] DEFAULT ((1))
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_Accessories' AND object_id = OBJECT_ID('dbo.Accessories'))
    ALTER TABLE [dbo].[Accessories] ADD CONSTRAINT [PK_Accessories] PRIMARY KEY CLUSTERED ([AccessoriesId] ASC);
GO
-- ---------- MachineProcessWaste ----------
IF OBJECT_ID('dbo.MachineProcessWaste', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[MachineProcessWaste] (
    [MachineId] nvarchar(50) NOT NULL,
    [ProcessId] int NOT NULL,
    [WasteId] int NOT NULL,
    [Section] int NOT NULL,
    [Priority] int NOT NULL CONSTRAINT [DF_MachineProcessWaste_Priority] DEFAULT ((0)),
    [Active] bit NOT NULL CONSTRAINT [DF_MachineProcessWaste_Active] DEFAULT ((1)),
    [Unit] nvarchar(50) NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_MachineProcessWaste' AND object_id = OBJECT_ID('dbo.MachineProcessWaste'))
    ALTER TABLE [dbo].[MachineProcessWaste] ADD CONSTRAINT [PK_MachineProcessWaste] PRIMARY KEY CLUSTERED ([MachineId] ASC, [ProcessId] ASC, [WasteId] ASC);
GO
-- ---------- PlanCeaseLists ----------
IF OBJECT_ID('dbo.PlanCeaseLists', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanCeaseLists] (
    [CeaseID] int NOT NULL,
    [Fdesc] nvarchar(50) NULL,
    [Unit] nvarchar(50) NULL,
    [ProcessId] int NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [CeaseType] bit NOT NULL,
    [Section] int NOT NULL,
    [Enable] bit NOT NULL,
    [Priority] int NULL CONSTRAINT [DF__PlanCease__Prior__0F8D3381] DEFAULT ((0))
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanCeaseLists' AND object_id = OBJECT_ID('dbo.PlanCeaseLists'))
    ALTER TABLE [dbo].[PlanCeaseLists] ADD CONSTRAINT [PK_PlanCeaseLists] PRIMARY KEY CLUSTERED ([CeaseID] ASC, [ProcessId] ASC, [MachineId] ASC, [CeaseType] ASC, [Section] ASC);
GO
-- ---------- PlanConsumeList ----------
IF OBJECT_ID('dbo.PlanConsumeList', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanConsumeList] (
    [ConsumId] int NOT NULL,
    [Fdesc] nvarchar(50) NULL,
    [Unit] nvarchar(50) NULL,
    [ProcessId] int NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [ConsumType] bit NOT NULL,
    [Section] int NOT NULL,
    [Visable] bit NULL,
    [Priority] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanConsumeList' AND object_id = OBJECT_ID('dbo.PlanConsumeList'))
    ALTER TABLE [dbo].[PlanConsumeList] ADD CONSTRAINT [PK_PlanConsumeList] PRIMARY KEY CLUSTERED ([ConsumId] ASC, [ProcessId] ASC, [MachineId] ASC, [ConsumType] ASC, [Section] ASC);
GO
-- ---------- PlanCorrugatedBundle ----------
IF OBJECT_ID('dbo.PlanCorrugatedBundle', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanCorrugatedBundle] (
    [PlanYear] int NOT NULL,
    [CompoundId] int NOT NULL,
    [OrderNo] int NOT NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [ProductDate] nvarchar(10) NULL,
    [BundleId] int NOT NULL,
    [BundleQy] int NULL,
    [BundleState] bit NULL,
    [RePrint] nvarchar(50) NULL,
    [PrintDate] nvarchar(10) NULL,
    [PrintHour] nvarchar(5) NULL,
    [Consume] int NULL,
    [UserIdCreate] nvarchar(50) NULL,
    [UserIdPrint] nvarchar(50) NULL,
    [SchNo] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanCorrugatedBundle' AND object_id = OBJECT_ID('dbo.PlanCorrugatedBundle'))
    ALTER TABLE [dbo].[PlanCorrugatedBundle] ADD CONSTRAINT [PK_PlanCorrugatedBundle] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [CompoundId] ASC, [OrderNo] ASC, [ItemNo] ASC, [BundleId] ASC);
GO
-- ---------- PlanCorrugatedCompound ----------
IF OBJECT_ID('dbo.PlanCorrugatedCompound', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanCorrugatedCompound] (
    [PlanYear] int NOT NULL,
    [CompoundID] int NOT NULL,
    [CompoundWidth] int NULL,
    [CompoundIngratModel] int NULL,
    [CompoundFloat] nvarchar(3) NULL,
    [IngratType] nvarchar(100) NULL,
    [OrderNo] nvarchar(50) NOT NULL,
    [IdPrintClass] nvarchar(50) NULL,
    [OrderQty] int NULL,
    [WidthSheet] int NULL,
    [LengthSheet] int NULL,
    [MouldNo] numeric(6,1) NULL,
    [RepeatImpressive] int NULL,
    [SheetQty] int NULL,
    [CompoundLength] int NULL,
    [CompoundWeight] int NULL,
    [Trim] int NULL,
    [CompoundDate] nvarchar(10) NULL,
    [ProductQty] int NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [TrimEdited] int NULL,
    [WidthSheetEdited] int NULL,
    [Weight] numeric(8,2) NULL,
    [OrderSurface] numeric(12,4) NULL,
    [TopDoorSizeEdited] numeric(8,2) NULL,
    [BottomDoorSizeEdited] numeric(8,2) NULL,
    [HeightLineSizeEdited] numeric(8,2) NULL,
    [PrintQty] int NULL,
    [PrintUser] nvarchar(10) NULL,
    [SaveUser] nvarchar(10) NULL,
    [Comment] nvarchar(500) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanCorrugatedCompound_1' AND object_id = OBJECT_ID('dbo.PlanCorrugatedCompound'))
    ALTER TABLE [dbo].[PlanCorrugatedCompound] ADD CONSTRAINT [PK_PlanCorrugatedCompound_1] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [CompoundID] ASC, [OrderNo] ASC, [ItemNo] ASC);
GO
-- ---------- PlanItemImpactFactor ----------
IF OBJECT_ID('dbo.PlanItemImpactFactor', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanItemImpactFactor] (
    [ItemProdQty] int NOT NULL,
    [TwoLayout] bit NOT NULL,
    [ProductQty] int NOT NULL,
    [IsMainRow] bit NOT NULL,
    [PrePrintFactor] int NOT NULL,
    [PrintFactor] int NOT NULL,
    [AfterPrintFactor] int NOT NULL,
    [PackagingFactor] int NOT NULL,
    [Section] smallint NOT NULL,
    [Enable] bit NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanItemImpactFactor_1' AND object_id = OBJECT_ID('dbo.PlanItemImpactFactor'))
    ALTER TABLE [dbo].[PlanItemImpactFactor] ADD CONSTRAINT [PK_PlanItemImpactFactor_1] PRIMARY KEY CLUSTERED ([ItemProdQty] ASC, [TwoLayout] ASC, [ProductQty] ASC, [IsMainRow] ASC, [PrePrintFactor] ASC, [PrintFactor] ASC, [AfterPrintFactor] ASC, [PackagingFactor] ASC, [Section] ASC);
GO
-- ---------- PlanMTItem ----------
IF OBJECT_ID('dbo.PlanMTItem', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanMTItem] (
    [Priority] int NOT NULL,
    [ItemProd] nvarchar(50) NOT NULL,
    [ProductProcessId] int NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [NextProductProcessId] int NOT NULL,
    [Version] smallint NOT NULL,
    [Section] smallint NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanMtItem' AND object_id = OBJECT_ID('dbo.PlanMTItem'))
    ALTER TABLE [dbo].[PlanMTItem] ADD CONSTRAINT [PK_PlanMtItem] PRIMARY KEY CLUSTERED ([ItemProd] ASC, [ProductProcessId] ASC, [MachineId] ASC, [Version] ASC, [Section] ASC);
GO
-- ---------- PlanMTOrder ----------
IF OBJECT_ID('dbo.PlanMTOrder', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanMTOrder] (
    [PlanYear] int NOT NULL,
    [PeriodId] int NOT NULL,
    [ItemProd] nvarchar(50) NOT NULL,
    [OrderNo] nvarchar(50) NOT NULL,
    [Version] int NOT NULL,
    [CountItem] int NOT NULL,
    [CountProduct] int NOT NULL,
    [TwoPiece] bit NOT NULL,
    [IsProduct] bit NOT NULL,
    [Section] smallint NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanMTOrder' AND object_id = OBJECT_ID('dbo.PlanMTOrder'))
    ALTER TABLE [dbo].[PlanMTOrder] ADD CONSTRAINT [PK_PlanMTOrder] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [PeriodId] ASC, [ItemProd] ASC, [OrderNo] ASC, [Version] ASC, [Section] ASC);
GO
-- ---------- PlanOffsetBuildTolerance ----------
IF OBJECT_ID('dbo.PlanOffsetBuildTolerance', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanOffsetBuildTolerance] (
    [CustomerId] int NOT NULL,
    [AllowTolerance] decimal(3,1) NOT NULL,
    [Active] bit NOT NULL CONSTRAINT [DF_PlanOffsetBuildTolerance_Active_1] DEFAULT ((1))
);
END
GO
-- ---------- PlanOffsetBuildToleranceTemporary ----------
IF OBJECT_ID('dbo.PlanOffsetBuildToleranceTemporary', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanOffsetBuildToleranceTemporary] (
    [CustomerId] int NOT NULL,
    [AllowTolerance] decimal(3,1) NOT NULL,
    [Active] bit NOT NULL CONSTRAINT [DF_PlanOffsetBuildTolerance_Active] DEFAULT ((1)),
    [MinOrderQty] int NOT NULL CONSTRAINT [DF__PlanOffse__MinOr__45E94432] DEFAULT ((-1)),
    [MaxOrderQty] int NOT NULL CONSTRAINT [DF__PlanOffse__MaxOr__46DD686B] DEFAULT ((-1)),
    [HaveUV] int NOT NULL CONSTRAINT [DF__PlanOffse__HaveU__47D18CA4] DEFAULT ((-1))
);
END
GO
-- ---------- PlanOrderApprove ----------
IF OBJECT_ID('dbo.PlanOrderApprove', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanOrderApprove] (
    [PlanYear] int NOT NULL,
    [Store] int NOT NULL,
    [DocType] int NOT NULL,
    [DocNumber] int NOT NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [DocDate] nvarchar(50) NULL,
    [ReceiveDate] nvarchar(50) NULL,
    [OrderQty] int NULL,
    [Comment] nvarchar(1000) NULL,
    [Section] smallint NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanOrderApprove' AND object_id = OBJECT_ID('dbo.PlanOrderApprove'))
    ALTER TABLE [dbo].[PlanOrderApprove] ADD CONSTRAINT [PK_PlanOrderApprove] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [Store] ASC, [DocType] ASC, [DocNumber] ASC, [ItemNo] ASC, [Section] ASC);
GO
-- ---------- PlanOrderProcessed ----------
IF OBJECT_ID('dbo.PlanOrderProcessed', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanOrderProcessed] (
    [PlanYear] int NOT NULL,
    [GharardadId] int NOT NULL,
    [OrderNo] int NOT NULL,
    [Inv] int NOT NULL,
    [Section] int NOT NULL,
    [Production] int NULL,
    [ProdUserId] nvarchar(50) NULL,
    [ProdDate] nvarchar(10) NULL,
    [Sale] int NULL,
    [SaleUserId] nvarchar(50) NULL,
    [SaleDate] nvarchar(10) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanOrderProcessed' AND object_id = OBJECT_ID('dbo.PlanOrderProcessed'))
    ALTER TABLE [dbo].[PlanOrderProcessed] ADD CONSTRAINT [PK_PlanOrderProcessed] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [GharardadId] ASC, [OrderNo] ASC, [Inv] ASC, [Section] ASC);
GO
-- ---------- PlanPerformCorrugated ----------
IF OBJECT_ID('dbo.PlanPerformCorrugated', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformCorrugated] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [Part] smallint NOT NULL,
    [TurnWorkTimeId] int NOT NULL,
    [TurnId] int NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [CompoundId] int NOT NULL,
    [PerformId] int NULL,
    [PerformDate] nvarchar(10) NULL,
    [PerformQty] int NULL,
    [PerformWaste] int NULL,
    [StartTime] nvarchar(5) NULL,
    [EndTime] nvarchar(5) NULL,
    [OrderNo] int NOT NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [FinalConfirm] bit NULL,
    [UserConfirm] nvarchar(50) NULL,
    [DateConfirm] nvarchar(10) NULL,
    [PerformTime] time(7) NOT NULL CONSTRAINT [DF_PlanPerformCorrugated_PerformTime] DEFAULT (CONVERT([time],getdate(),(0))),
    [UserPerform] int NULL,
    [PcName] nvarchar(50) NULL,
    [IpAddress] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformCorrugated' AND object_id = OBJECT_ID('dbo.PlanPerformCorrugated'))
    ALTER TABLE [dbo].[PlanPerformCorrugated] ADD CONSTRAINT [PK_PlanPerformCorrugated] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [Part] ASC, [TurnWorkTimeId] ASC, [TurnId] ASC, [MachineId] ASC, [CompoundId] ASC, [OrderNo] ASC, [ItemNo] ASC);
GO
-- ---------- PlanPerformOffset ----------
IF OBJECT_ID('dbo.PlanPerformOffset', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformOffset] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [Part] smallint NOT NULL,
    [TurnWorkTimeId] int NOT NULL,
    [TurnId] int NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [CompoundId] int NOT NULL,
    [PerformId] int NOT NULL,
    [PerformDate] nvarchar(10) NULL,
    [PerformQty] int NULL,
    [PerformWaste] int NULL,
    [StartTime] nvarchar(5) NULL,
    [EndTime] nvarchar(5) NULL,
    [OrderNo] int NOT NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [FinalConfirm] bit NULL,
    [UserConfirm] nvarchar(50) NULL,
    [DateConfirm] nvarchar(10) NULL,
    [PreWaste] int NULL,
    [PerformTime] time(7) NOT NULL CONSTRAINT [DF_PlanPerformOffset_PerformTime] DEFAULT (CONVERT([time],getdate(),(0))),
    [UserPerform] int NULL,
    [PcName] nvarchar(50) NULL,
    [IpAddress] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformOffset_1' AND object_id = OBJECT_ID('dbo.PlanPerformOffset'))
    ALTER TABLE [dbo].[PlanPerformOffset] ADD CONSTRAINT [PK_PlanPerformOffset_1] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC);
GO
-- ---------- PlanPerformOffsetCease ----------
IF OBJECT_ID('dbo.PlanPerformOffsetCease', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformOffsetCease] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [PerformId] int NOT NULL,
    [CeaseID] int NOT NULL,
    [CeaseMin] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformOffsetCease' AND object_id = OBJECT_ID('dbo.PlanPerformOffsetCease'))
    ALTER TABLE [dbo].[PlanPerformOffsetCease] ADD CONSTRAINT [PK_PlanPerformOffsetCease] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [PerformId] ASC, [CeaseID] ASC);
GO
-- ---------- PlanPerformOffsetConsume ----------
IF OBJECT_ID('dbo.PlanPerformOffsetConsume', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformOffsetConsume] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [PerformId] int NOT NULL,
    [ConsumId] int NOT NULL,
    [ConsumValue] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformOffsetConsume' AND object_id = OBJECT_ID('dbo.PlanPerformOffsetConsume'))
    ALTER TABLE [dbo].[PlanPerformOffsetConsume] ADD CONSTRAINT [PK_PlanPerformOffsetConsume] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [PerformId] ASC, [ConsumId] ASC);
GO
-- ---------- PlanPerformPrintFinishing ----------
IF OBJECT_ID('dbo.PlanPerformPrintFinishing', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformPrintFinishing] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [Part] smallint NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [PerformId] int NULL,
    [PerformDate] nvarchar(10) NULL,
    [PerformQty] int NULL,
    [PerformWaste] int NULL,
    [StartTime] nvarchar(5) NULL,
    [EndTime] nvarchar(5) NULL,
    [OrderNo] int NOT NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [FinalConfirm] bit NULL,
    [UserConfirm] nvarchar(50) NULL,
    [DateConfirm] nvarchar(10) NULL,
    [PerformTime] time(7) NOT NULL CONSTRAINT [DF_PlanPerformPrintFinishing_PerformTime] DEFAULT (CONVERT([time],getdate(),(0))),
    [UserPerform] int NULL,
    [PcName] nvarchar(50) NULL,
    [IpAddress] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformPrintFinishing' AND object_id = OBJECT_ID('dbo.PlanPerformPrintFinishing'))
    ALTER TABLE [dbo].[PlanPerformPrintFinishing] ADD CONSTRAINT [PK_PlanPerformPrintFinishing] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [Part] ASC);
GO
-- ---------- PlanPerformPrintFinishingConsume ----------
IF OBJECT_ID('dbo.PlanPerformPrintFinishingConsume', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformPrintFinishingConsume] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [PerformId] int NOT NULL,
    [ConsumId] int NOT NULL,
    [ConsumValue] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformPrintFinishingConsume' AND object_id = OBJECT_ID('dbo.PlanPerformPrintFinishingConsume'))
    ALTER TABLE [dbo].[PlanPerformPrintFinishingConsume] ADD CONSTRAINT [PK_PlanPerformPrintFinishingConsume] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [PerformId] ASC, [ConsumId] ASC);
GO
-- ---------- PlanPerformWaste ----------
IF OBJECT_ID('dbo.PlanPerformWaste', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPerformWaste] (
    [PlanYear] int NOT NULL,
    [Schno] int NOT NULL,
    [PerformId] int NOT NULL,
    [WasteId] int NOT NULL,
    [WasteValue] int NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPerformWaste' AND object_id = OBJECT_ID('dbo.PlanPerformWaste'))
    ALTER TABLE [dbo].[PlanPerformWaste] ADD CONSTRAINT [PK_PlanPerformWaste] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [Schno] ASC, [PerformId] ASC, [WasteId] ASC);
GO
-- ---------- PlanPeriod ----------
IF OBJECT_ID('dbo.PlanPeriod', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanPeriod] (
    [PlanYear] int NOT NULL,
    [PeriodId] int NOT NULL,
    [PeriodName] nvarchar(50) NULL,
    [StartDate] nvarchar(10) NULL,
    [EndDate] nvarchar(10) NULL,
    [Section] smallint NOT NULL,
    [Active] bit NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanPeriod' AND object_id = OBJECT_ID('dbo.PlanPeriod'))
    ALTER TABLE [dbo].[PlanPeriod] ADD CONSTRAINT [PK_PlanPeriod] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [PeriodId] ASC, [Section] ASC);
GO
-- ---------- PlanProductionCapacity ----------
IF OBJECT_ID('dbo.PlanProductionCapacity', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanProductionCapacity] (
    [CapId] int IDENTITY(1,1) NOT NULL,
    [Description] nvarchar(150) NULL,
    [MachineId] nvarchar(50) NULL,
    [Capacity] int NULL,
    [PrepareTime] int NULL,
    [Section] smallint NULL,
    [Condition] nvarchar(150) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanCapacity' AND object_id = OBJECT_ID('dbo.PlanProductionCapacity'))
    ALTER TABLE [dbo].[PlanProductionCapacity] ADD CONSTRAINT [PK_PlanCapacity] PRIMARY KEY CLUSTERED ([CapId] ASC);
GO
-- ---------- PlanProductionMachine ----------
IF OBJECT_ID('dbo.PlanProductionMachine', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanProductionMachine] (
    [MachineId] nvarchar(50) NOT NULL,
    [MachineName] nvarchar(50) NOT NULL,
    [MachinePrepareTime] int NULL,
    [width] int NULL,
    [length] int NULL,
    [Capacity] int NULL,
    [Preparetime] int NULL,
    [Center] int NULL,
    [Priority] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanProductionMachine' AND object_id = OBJECT_ID('dbo.PlanProductionMachine'))
    ALTER TABLE [dbo].[PlanProductionMachine] ADD CONSTRAINT [PK_PlanProductionMachine] PRIMARY KEY CLUSTERED ([MachineId] ASC);
GO
-- ---------- PlanProductionMachineLimit ----------
IF OBJECT_ID('dbo.PlanProductionMachineLimit', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanProductionMachineLimit] (
    [id] int IDENTITY(1,1) NOT NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [MaxLength] int NULL,
    [MinLength] int NULL,
    [MaxWidth] int NULL,
    [MinWidth] int NULL,
    [JoinType] nvarchar(50) NULL,
    [ColorQty] int NULL,
    [DieCut] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanProductionMachineLimit' AND object_id = OBJECT_ID('dbo.PlanProductionMachineLimit'))
    ALTER TABLE [dbo].[PlanProductionMachineLimit] ADD CONSTRAINT [PK_PlanProductionMachineLimit] PRIMARY KEY CLUSTERED ([id] ASC, [MachineId] ASC);
GO
-- ---------- PlanProductionMachineProcess ----------
IF OBJECT_ID('dbo.PlanProductionMachineProcess', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanProductionMachineProcess] (
    [MachineId] nvarchar(50) NOT NULL,
    [ProductProcessId] int NOT NULL,
    [Priority] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanProductionMachineProcess' AND object_id = OBJECT_ID('dbo.PlanProductionMachineProcess'))
    ALTER TABLE [dbo].[PlanProductionMachineProcess] ADD CONSTRAINT [PK_PlanProductionMachineProcess] PRIMARY KEY CLUSTERED ([MachineId] ASC, [ProductProcessId] ASC);
GO
-- ---------- PlanProductionProcess ----------
IF OBJECT_ID('dbo.PlanProductionProcess', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanProductionProcess] (
    [ProductProcessId] int NOT NULL,
    [ProductProcessName] nvarchar(50) NOT NULL,
    [ProductProcessTypeId] int NOT NULL,
    [ProductStepId] int NOT NULL,
    [Active] bit NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanProductionProcess' AND object_id = OBJECT_ID('dbo.PlanProductionProcess'))
    ALTER TABLE [dbo].[PlanProductionProcess] ADD CONSTRAINT [PK_PlanProductionProcess] PRIMARY KEY CLUSTERED ([ProductProcessId] ASC, [ProductProcessTypeId] ASC, [ProductStepId] ASC);
GO
-- ---------- PlanProductionStep ----------
IF OBJECT_ID('dbo.PlanProductionStep', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanProductionStep] (
    [ProductStepId] int NOT NULL,
    [ProductStepName] nvarchar(50) NULL,
    [ProductStepParentId] int NULL,
    [Section] smallint NOT NULL,
    [Active] bit NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanProductionStep' AND object_id = OBJECT_ID('dbo.PlanProductionStep'))
    ALTER TABLE [dbo].[PlanProductionStep] ADD CONSTRAINT [PK_PlanProductionStep] PRIMARY KEY CLUSTERED ([ProductStepId] ASC, [Section] ASC);
GO
-- ---------- PlanScheduleDetail ----------
IF OBJECT_ID('dbo.PlanScheduleDetail', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanScheduleDetail] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [Part] smallint NOT NULL,
    [CompoundId] int NULL,
    [CompoundLength] int NULL,
    [OrderNo] int NOT NULL,
    [ItemNo] nvarchar(50) NOT NULL,
    [ProdQty] int NULL,
    [SheetWeight] nchar(10) NULL,
    [JobType] nvarchar(50) NULL,
    [MouldNo] numeric(6,1) NULL,
    [WidthRepeat] smallint NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanScheduleDetail_2' AND object_id = OBJECT_ID('dbo.PlanScheduleDetail'))
    ALTER TABLE [dbo].[PlanScheduleDetail] ADD CONSTRAINT [PK_PlanScheduleDetail_2] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [Part] ASC, [OrderNo] ASC, [ItemNo] ASC);
GO
-- ---------- PlanScheduleHeader ----------
IF OBJECT_ID('dbo.PlanScheduleHeader', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanScheduleHeader] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [Part] smallint NOT NULL,
    [SchDate] nvarchar(10) NULL,
    [Priority] nvarchar(2) NULL,
    [ProcessStep] int NULL,
    [ProdStep] int NOT NULL,
    [CompoundId] int NULL,
    [ContractStaus] smallint NULL,
    [TurnWorkTimeId] int NOT NULL,
    [TurnId] int NULL,
    [MachineId] nvarchar(50) NOT NULL,
    [WorkTime] int NULL,
    [StartTime] nvarchar(5) NULL,
    [EndTime] nvarchar(5) NULL,
    [ProdTime] int NULL,
    [ScheduleType] smallint NULL,
    [CeaseId] int NULL,
    [Capacity] int NULL,
    [Comment] nvarchar(300) NULL,
    [UserId] nvarchar(10) NULL,
    [Reserved] bit NULL,
    [Section] smallint NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanScheduleHeader_1' AND object_id = OBJECT_ID('dbo.PlanScheduleHeader'))
    ALTER TABLE [dbo].[PlanScheduleHeader] ADD CONSTRAINT [PK_PlanScheduleHeader_1] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [Part] ASC);
GO
-- ---------- PlanScheduleHeaderTemp ----------
IF OBJECT_ID('dbo.PlanScheduleHeaderTemp', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanScheduleHeaderTemp] (
    [PlanYear] int NOT NULL,
    [TempSchNo] int NOT NULL,
    [UserId] nvarchar(10) NOT NULL,
    [CompoundId] int NULL,
    [OrderNo] int NULL,
    [ItemNo] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanScheduleHeaderTemp_1' AND object_id = OBJECT_ID('dbo.PlanScheduleHeaderTemp'))
    ALTER TABLE [dbo].[PlanScheduleHeaderTemp] ADD CONSTRAINT [PK_PlanScheduleHeaderTemp_1] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [TempSchNo] ASC);
GO
-- ---------- PlanSchedulingCease ----------
IF OBJECT_ID('dbo.PlanSchedulingCease', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanSchedulingCease] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [CeaseID] int NOT NULL,
    [CeaseMin] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanOffsetSchedulingCease' AND object_id = OBJECT_ID('dbo.PlanSchedulingCease'))
    ALTER TABLE [dbo].[PlanSchedulingCease] ADD CONSTRAINT [PK_PlanOffsetSchedulingCease] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [CeaseID] ASC);
GO
-- ---------- PlanTools ----------
IF OBJECT_ID('dbo.PlanTools', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanTools] (
    [ToolsId] nvarchar(50) NOT NULL,
    [Qty] int NOT NULL,
    [TypeId] int NOT NULL,
    [StateId] int NULL,
    [Description] nvarchar(100) NULL,
    [RegisterDate] nvarchar(10) NULL,
    [HasLayout] bit NULL,
    [Comment] nvarchar(150) NULL,
    [Section] smallint NULL,
    [ExpQty] int NULL CONSTRAINT [DF_PlanTools_ExpQty] DEFAULT ((0)),
    [ExpYear] int NULL CONSTRAINT [DF_PlanTools_ExpYear] DEFAULT ((0)),
    [MachineId] nvarchar(50) NULL,
    [EnterDate] nvarchar(10) NULL,
    [ItemNo] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_Tools' AND object_id = OBJECT_ID('dbo.PlanTools'))
    ALTER TABLE [dbo].[PlanTools] ADD CONSTRAINT [PK_Tools] PRIMARY KEY CLUSTERED ([ToolsId] ASC, [Qty] ASC, [TypeId] ASC);
GO
-- ---------- PlanToolsAccessSteps ----------
IF OBJECT_ID('dbo.PlanToolsAccessSteps', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsAccessSteps] (
    [UserId] nvarchar(10) NOT NULL,
    [TStepId] int NOT NULL,
    [AccessType] smallint NOT NULL,
    [UserType] smallint NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsAccessSteps' AND object_id = OBJECT_ID('dbo.PlanToolsAccessSteps'))
    ALTER TABLE [dbo].[PlanToolsAccessSteps] ADD CONSTRAINT [PK_PlanToolsAccessSteps] PRIMARY KEY CLUSTERED ([UserId] ASC, [TStepId] ASC, [AccessType] ASC);
GO
-- ---------- PlanToolsAccessToolsType ----------
IF OBJECT_ID('dbo.PlanToolsAccessToolsType', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsAccessToolsType] (
    [UserdId] nvarchar(10) NOT NULL,
    [ToolsTypeId] int NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsAccessToolsType' AND object_id = OBJECT_ID('dbo.PlanToolsAccessToolsType'))
    ALTER TABLE [dbo].[PlanToolsAccessToolsType] ADD CONSTRAINT [PK_PlanToolsAccessToolsType] PRIMARY KEY CLUSTERED ([UserdId] ASC, [ToolsTypeId] ASC);
GO
-- ---------- PlanToolsEvent ----------
IF OBJECT_ID('dbo.PlanToolsEvent', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsEvent] (
    [EventId] int NOT NULL,
    [PlanYear] int NOT NULL,
    [TypeId] int NOT NULL,
    [ToolsId] nvarchar(50) NOT NULL,
    [Date] nvarchar(10) NULL,
    [LayNO] int NULL,
    [Qty] int NULL,
    [Description] nvarchar(150) NULL,
    [UserId] nvarchar(10) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsEvent' AND object_id = OBJECT_ID('dbo.PlanToolsEvent'))
    ALTER TABLE [dbo].[PlanToolsEvent] ADD CONSTRAINT [PK_PlanToolsEvent] PRIMARY KEY CLUSTERED ([EventId] ASC, [PlanYear] ASC);
GO
-- ---------- PlanToolsEventChecked ----------
IF OBJECT_ID('dbo.PlanToolsEventChecked', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsEventChecked] (
    [PlanYear] int NOT NULL,
    [EventId] int NOT NULL,
    [TStepId] int NOT NULL,
    [OptionId] int NOT NULL,
    [PrimaryUser] nvarchar(10) NULL,
    [PrimaryDate] nvarchar(10) NULL,
    [SecondaryUser] nvarchar(10) NULL,
    [SecondaryDate] nvarchar(10) NULL,
    [CheckState] bit NULL,
    [PrimaryHour] nvarchar(5) NULL,
    [SecondryHour] nvarchar(5) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsEventChecked' AND object_id = OBJECT_ID('dbo.PlanToolsEventChecked'))
    ALTER TABLE [dbo].[PlanToolsEventChecked] ADD CONSTRAINT [PK_PlanToolsEventChecked] PRIMARY KEY CLUSTERED ([OptionId] ASC, [EventId] ASC, [PlanYear] ASC, [TStepId] ASC);
GO
-- ---------- PlanToolsEventCheckedComment ----------
IF OBJECT_ID('dbo.PlanToolsEventCheckedComment', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsEventCheckedComment] (
    [PlanYear] int NOT NULL,
    [EventId] int NOT NULL,
    [TStepId] int NOT NULL,
    [Comment] nvarchar(120) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsEventCheckedComment_1' AND object_id = OBJECT_ID('dbo.PlanToolsEventCheckedComment'))
    ALTER TABLE [dbo].[PlanToolsEventCheckedComment] ADD CONSTRAINT [PK_PlanToolsEventCheckedComment_1] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [EventId] ASC, [TStepId] ASC);
GO
-- ---------- PlanToolsEventSchedule ----------
IF OBJECT_ID('dbo.PlanToolsEventSchedule', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsEventSchedule] (
    [PlanYear] int NOT NULL,
    [SchNo] int NOT NULL,
    [EventId] int NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsProductionUse' AND object_id = OBJECT_ID('dbo.PlanToolsEventSchedule'))
    ALTER TABLE [dbo].[PlanToolsEventSchedule] ADD CONSTRAINT [PK_PlanToolsProductionUse] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [SchNo] ASC, [EventId] ASC);
GO
-- ---------- PlanToolsLayout ----------
IF OBJECT_ID('dbo.PlanToolsLayout', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsLayout] (
    [ToolsId] nvarchar(50) NOT NULL,
    [Qty] int NOT NULL,
    [LayNO] int NOT NULL,
    [Description] nvarchar(100) NULL,
    [RegisterDate] nvarchar(10) NULL,
    [ExpQty] int NULL,
    [ExpYear] int NULL,
    [StateId] int NULL,
    [TypeId] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsLayout' AND object_id = OBJECT_ID('dbo.PlanToolsLayout'))
    ALTER TABLE [dbo].[PlanToolsLayout] ADD CONSTRAINT [PK_ToolsLayout] PRIMARY KEY CLUSTERED ([LayNO] ASC, [ToolsId] ASC, [Qty] ASC);
GO
-- ---------- PlanToolsLocation ----------
IF OBJECT_ID('dbo.PlanToolsLocation', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsLocation] (
    [LocationId] int NOT NULL,
    [ToolsId] nvarchar(50) NOT NULL,
    [Qty] int NOT NULL,
    [TypeId] int NOT NULL CONSTRAINT [DF_PlanToolsLocation_TypeId] DEFAULT ((0))
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsLocation' AND object_id = OBJECT_ID('dbo.PlanToolsLocation'))
    ALTER TABLE [dbo].[PlanToolsLocation] ADD CONSTRAINT [PK_ToolsLocation] PRIMARY KEY CLUSTERED ([LocationId] ASC, [ToolsId] ASC, [Qty] ASC, [TypeId] ASC);
GO
-- ---------- PlanToolsLocationList ----------
IF OBJECT_ID('dbo.PlanToolsLocationList', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsLocationList] (
    [LocationId] int IDENTITY(1,1) NOT NULL,
    [LocationName] nvarchar(50) NOT NULL,
    [Section] smallint NULL,
    [TypeId] int NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsLocationList' AND object_id = OBJECT_ID('dbo.PlanToolsLocationList'))
    ALTER TABLE [dbo].[PlanToolsLocationList] ADD CONSTRAINT [PK_ToolsLocationList] PRIMARY KEY CLUSTERED ([LocationId] ASC);
GO
-- ---------- PlanToolsState ----------
IF OBJECT_ID('dbo.PlanToolsState', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsState] (
    [StateId] int NOT NULL,
    [StateName] nvarchar(20) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsState' AND object_id = OBJECT_ID('dbo.PlanToolsState'))
    ALTER TABLE [dbo].[PlanToolsState] ADD CONSTRAINT [PK_ToolsState] PRIMARY KEY CLUSTERED ([StateId] ASC);
GO
-- ---------- PlanToolsStep ----------
IF OBJECT_ID('dbo.PlanToolsStep', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsStep] (
    [TStepId] int IDENTITY(1,1) NOT NULL,
    [Name] nvarchar(100) NULL,
    [TypeId] int NULL,
    [SecondryTitle] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsStep' AND object_id = OBJECT_ID('dbo.PlanToolsStep'))
    ALTER TABLE [dbo].[PlanToolsStep] ADD CONSTRAINT [PK_ToolsStep] PRIMARY KEY CLUSTERED ([TStepId] ASC);
GO
-- ---------- PlanToolsStepCheckList ----------
IF OBJECT_ID('dbo.PlanToolsStepCheckList', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsStepCheckList] (
    [TStepId] int NOT NULL,
    [OptionId] int NOT NULL,
    [Description] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsStepCheckList_1' AND object_id = OBJECT_ID('dbo.PlanToolsStepCheckList'))
    ALTER TABLE [dbo].[PlanToolsStepCheckList] ADD CONSTRAINT [PK_ToolsStepCheckList_1] PRIMARY KEY CLUSTERED ([TStepId] ASC, [OptionId] ASC);
GO
-- ---------- PlanToolsTemp ----------
IF OBJECT_ID('dbo.PlanToolsTemp', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsTemp] (
    [PlanYear] int NOT NULL,
    [TempEventId] int NOT NULL,
    [UserId] nvarchar(10) NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanToolsTemp' AND object_id = OBJECT_ID('dbo.PlanToolsTemp'))
    ALTER TABLE [dbo].[PlanToolsTemp] ADD CONSTRAINT [PK_PlanToolsTemp] PRIMARY KEY CLUSTERED ([PlanYear] ASC, [TempEventId] ASC);
GO
-- ---------- PlanToolsType ----------
IF OBJECT_ID('dbo.PlanToolsType', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanToolsType] (
    [TypeId] int NOT NULL,
    [TypeName] nvarchar(50) NULL,
    [LayoutTitle] nvarchar(50) NULL,
    [Section] smallint NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsType' AND object_id = OBJECT_ID('dbo.PlanToolsType'))
    ALTER TABLE [dbo].[PlanToolsType] ADD CONSTRAINT [PK_ToolsType] PRIMARY KEY CLUSTERED ([TypeId] ASC);
GO
-- ---------- PlanTurnWorks ----------
IF OBJECT_ID('dbo.PlanTurnWorks', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanTurnWorks] (
    [TurnId] int NOT NULL,
    [Description] nvarchar(50) NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanTurnWorks' AND object_id = OBJECT_ID('dbo.PlanTurnWorks'))
    ALTER TABLE [dbo].[PlanTurnWorks] ADD CONSTRAINT [PK_PlanTurnWorks] PRIMARY KEY CLUSTERED ([TurnId] ASC);
GO
-- ---------- PlanTurnWorkTime ----------
IF OBJECT_ID('dbo.PlanTurnWorkTime', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanTurnWorkTime] (
    [TurnWorkTimeId] int NOT NULL,
    [TurnWorkName] nvarchar(50) NOT NULL,
    [StartTime] nvarchar(10) NOT NULL,
    [EndTime] nvarchar(10) NOT NULL,
    [IsOverTime] bit NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanTurnWorkTime_1' AND object_id = OBJECT_ID('dbo.PlanTurnWorkTime'))
    ALTER TABLE [dbo].[PlanTurnWorkTime] ADD CONSTRAINT [PK_PlanTurnWorkTime_1] PRIMARY KEY CLUSTERED ([TurnWorkTimeId] ASC);
GO
-- ---------- PlanWaste ----------
IF OBJECT_ID('dbo.PlanWaste', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PlanWaste] (
    [WasteId] int IDENTITY(1,1) NOT NULL,
    [Title] nvarchar(250) NOT NULL,
    [Active] bit NOT NULL CONSTRAINT [DF_PlanWaste_Active] DEFAULT ((1))
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_PlanWaste' AND object_id = OBJECT_ID('dbo.PlanWaste'))
    ALTER TABLE [dbo].[PlanWaste] ADD CONSTRAINT [PK_PlanWaste] PRIMARY KEY CLUSTERED ([WasteId] ASC);
GO
-- ---------- ToolsAccessories ----------
IF OBJECT_ID('dbo.ToolsAccessories', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ToolsAccessories] (
    [ToolsId] nvarchar(50) NOT NULL,
    [AccessoriesId] int NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsAccessories' AND object_id = OBJECT_ID('dbo.ToolsAccessories'))
    ALTER TABLE [dbo].[ToolsAccessories] ADD CONSTRAINT [PK_ToolsAccessories] PRIMARY KEY CLUSTERED ([ToolsId] ASC, [AccessoriesId] ASC);
GO
-- ---------- ToolsMachine ----------
IF OBJECT_ID('dbo.ToolsMachine', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ToolsMachine] (
    [ToolsId] nvarchar(50) NOT NULL,
    [MachineId] nvarchar(50) NOT NULL
);
END
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'PK_ToolsMachine' AND object_id = OBJECT_ID('dbo.ToolsMachine'))
    ALTER TABLE [dbo].[ToolsMachine] ADD CONSTRAINT [PK_ToolsMachine] PRIMARY KEY CLUSTERED ([ToolsId] ASC, [MachineId] ASC);
GO
PRINT 'OffsetPlaning tables created.';
GO
