-- ============================================================
-- OffsetPlaning data copy script (from MISTEST).
-- Run 01_OffsetTables_Schema.sql first. Run once on empty DB.
-- ============================================================
USE [OffsetPlaning];
GO
SET NOCOUNT ON;
GO
-- ---------- Accessories ----------
INSERT INTO [dbo].[Accessories] ([AccessoriesId], [Section], [Name], [Priority], [Active])
SELECT [AccessoriesId], [Section], [Name], [Priority], [Active] FROM [MISTEST].[dbo].[Accessories];
GO
-- ---------- MachineProcessWaste ----------
INSERT INTO [dbo].[MachineProcessWaste] ([MachineId], [ProcessId], [WasteId], [Section], [Priority], [Active], [Unit])
SELECT [MachineId], [ProcessId], [WasteId], [Section], [Priority], [Active], [Unit] FROM [MISTEST].[dbo].[MachineProcessWaste];
GO
-- ---------- PlanCeaseLists ----------
INSERT INTO [dbo].[PlanCeaseLists] ([CeaseID], [Fdesc], [Unit], [ProcessId], [MachineId], [CeaseType], [Section], [Enable], [Priority])
SELECT [CeaseID], [Fdesc], [Unit], [ProcessId], [MachineId], [CeaseType], [Section], [Enable], [Priority] FROM [MISTEST].[dbo].[PlanCeaseLists];
GO
-- ---------- PlanConsumeList ----------
INSERT INTO [dbo].[PlanConsumeList] ([ConsumId], [Fdesc], [Unit], [ProcessId], [MachineId], [ConsumType], [Section], [Visable], [Priority])
SELECT [ConsumId], [Fdesc], [Unit], [ProcessId], [MachineId], [ConsumType], [Section], [Visable], [Priority] FROM [MISTEST].[dbo].[PlanConsumeList];
GO
-- ---------- PlanCorrugatedBundle ----------
INSERT INTO [dbo].[PlanCorrugatedBundle] ([PlanYear], [CompoundId], [OrderNo], [ItemNo], [ProductDate], [BundleId], [BundleQy], [BundleState], [RePrint], [PrintDate], [PrintHour], [Consume], [UserIdCreate], [UserIdPrint], [SchNo])
SELECT [PlanYear], [CompoundId], [OrderNo], [ItemNo], [ProductDate], [BundleId], [BundleQy], [BundleState], [RePrint], [PrintDate], [PrintHour], [Consume], [UserIdCreate], [UserIdPrint], [SchNo] FROM [MISTEST].[dbo].[PlanCorrugatedBundle];
GO
-- ---------- PlanCorrugatedCompound ----------
INSERT INTO [dbo].[PlanCorrugatedCompound] ([PlanYear], [CompoundID], [CompoundWidth], [CompoundIngratModel], [CompoundFloat], [IngratType], [OrderNo], [IdPrintClass], [OrderQty], [WidthSheet], [LengthSheet], [MouldNo], [RepeatImpressive], [SheetQty], [CompoundLength], [CompoundWeight], [Trim], [CompoundDate], [ProductQty], [ItemNo], [TrimEdited], [WidthSheetEdited], [Weight], [OrderSurface], [TopDoorSizeEdited], [BottomDoorSizeEdited], [HeightLineSizeEdited], [PrintQty], [PrintUser], [SaveUser], [Comment])
SELECT [PlanYear], [CompoundID], [CompoundWidth], [CompoundIngratModel], [CompoundFloat], [IngratType], [OrderNo], [IdPrintClass], [OrderQty], [WidthSheet], [LengthSheet], [MouldNo], [RepeatImpressive], [SheetQty], [CompoundLength], [CompoundWeight], [Trim], [CompoundDate], [ProductQty], [ItemNo], [TrimEdited], [WidthSheetEdited], [Weight], [OrderSurface], [TopDoorSizeEdited], [BottomDoorSizeEdited], [HeightLineSizeEdited], [PrintQty], [PrintUser], [SaveUser], [Comment] FROM [MISTEST].[dbo].[PlanCorrugatedCompound];
GO
-- ---------- PlanItemImpactFactor ----------
INSERT INTO [dbo].[PlanItemImpactFactor] ([ItemProdQty], [TwoLayout], [ProductQty], [IsMainRow], [PrePrintFactor], [PrintFactor], [AfterPrintFactor], [PackagingFactor], [Section], [Enable])
SELECT [ItemProdQty], [TwoLayout], [ProductQty], [IsMainRow], [PrePrintFactor], [PrintFactor], [AfterPrintFactor], [PackagingFactor], [Section], [Enable] FROM [MISTEST].[dbo].[PlanItemImpactFactor];
GO
-- ---------- PlanMTItem ----------
INSERT INTO [dbo].[PlanMTItem] ([Priority], [ItemProd], [ProductProcessId], [MachineId], [NextProductProcessId], [Version], [Section])
SELECT [Priority], [ItemProd], [ProductProcessId], [MachineId], [NextProductProcessId], [Version], [Section] FROM [MISTEST].[dbo].[PlanMTItem];
GO
-- ---------- PlanMTOrder ----------
INSERT INTO [dbo].[PlanMTOrder] ([PlanYear], [PeriodId], [ItemProd], [OrderNo], [Version], [CountItem], [CountProduct], [TwoPiece], [IsProduct], [Section])
SELECT [PlanYear], [PeriodId], [ItemProd], [OrderNo], [Version], [CountItem], [CountProduct], [TwoPiece], [IsProduct], [Section] FROM [MISTEST].[dbo].[PlanMTOrder];
GO
-- ---------- PlanOffsetBuildTolerance ----------
INSERT INTO [dbo].[PlanOffsetBuildTolerance] ([CustomerId], [AllowTolerance], [Active])
SELECT [CustomerId], [AllowTolerance], [Active] FROM [MISTEST].[dbo].[PlanOffsetBuildTolerance];
GO
-- ---------- PlanOffsetBuildToleranceTemporary ----------
INSERT INTO [dbo].[PlanOffsetBuildToleranceTemporary] ([CustomerId], [AllowTolerance], [Active], [MinOrderQty], [MaxOrderQty], [HaveUV])
SELECT [CustomerId], [AllowTolerance], [Active], [MinOrderQty], [MaxOrderQty], [HaveUV] FROM [MISTEST].[dbo].[PlanOffsetBuildToleranceTemporary];
GO
-- ---------- PlanOrderApprove ----------
INSERT INTO [dbo].[PlanOrderApprove] ([PlanYear], [Store], [DocType], [DocNumber], [ItemNo], [DocDate], [ReceiveDate], [OrderQty], [Comment], [Section])
SELECT [PlanYear], [Store], [DocType], [DocNumber], [ItemNo], [DocDate], [ReceiveDate], [OrderQty], [Comment], [Section] FROM [MISTEST].[dbo].[PlanOrderApprove];
GO
-- ---------- PlanOrderProcessed ----------
INSERT INTO [dbo].[PlanOrderProcessed] ([PlanYear], [GharardadId], [OrderNo], [Inv], [Section], [Production], [ProdUserId], [ProdDate], [Sale], [SaleUserId], [SaleDate])
SELECT [PlanYear], [GharardadId], [OrderNo], [Inv], [Section], [Production], [ProdUserId], [ProdDate], [Sale], [SaleUserId], [SaleDate] FROM [MISTEST].[dbo].[PlanOrderProcessed];
GO
-- ---------- PlanPerformCorrugated ----------
INSERT INTO [dbo].[PlanPerformCorrugated] ([PlanYear], [SchNo], [Part], [TurnWorkTimeId], [TurnId], [MachineId], [CompoundId], [PerformId], [PerformDate], [PerformQty], [PerformWaste], [StartTime], [EndTime], [OrderNo], [ItemNo], [FinalConfirm], [UserConfirm], [DateConfirm], [PerformTime], [UserPerform], [PcName], [IpAddress])
SELECT [PlanYear], [SchNo], [Part], [TurnWorkTimeId], [TurnId], [MachineId], [CompoundId], [PerformId], [PerformDate], [PerformQty], [PerformWaste], [StartTime], [EndTime], [OrderNo], [ItemNo], [FinalConfirm], [UserConfirm], [DateConfirm], [PerformTime], [UserPerform], [PcName], [IpAddress] FROM [MISTEST].[dbo].[PlanPerformCorrugated];
GO
-- ---------- PlanPerformOffset ----------
INSERT INTO [dbo].[PlanPerformOffset] ([PlanYear], [SchNo], [Part], [TurnWorkTimeId], [TurnId], [MachineId], [CompoundId], [PerformId], [PerformDate], [PerformQty], [PerformWaste], [StartTime], [EndTime], [OrderNo], [ItemNo], [FinalConfirm], [UserConfirm], [DateConfirm], [PreWaste], [PerformTime], [UserPerform], [PcName], [IpAddress])
SELECT [PlanYear], [SchNo], [Part], [TurnWorkTimeId], [TurnId], [MachineId], [CompoundId], [PerformId], [PerformDate], [PerformQty], [PerformWaste], [StartTime], [EndTime], [OrderNo], [ItemNo], [FinalConfirm], [UserConfirm], [DateConfirm], [PreWaste], [PerformTime], [UserPerform], [PcName], [IpAddress] FROM [MISTEST].[dbo].[PlanPerformOffset];
GO
-- ---------- PlanPerformOffsetCease ----------
INSERT INTO [dbo].[PlanPerformOffsetCease] ([PlanYear], [SchNo], [PerformId], [CeaseID], [CeaseMin])
SELECT [PlanYear], [SchNo], [PerformId], [CeaseID], [CeaseMin] FROM [MISTEST].[dbo].[PlanPerformOffsetCease];
GO
-- ---------- PlanPerformOffsetConsume ----------
INSERT INTO [dbo].[PlanPerformOffsetConsume] ([PlanYear], [SchNo], [PerformId], [ConsumId], [ConsumValue])
SELECT [PlanYear], [SchNo], [PerformId], [ConsumId], [ConsumValue] FROM [MISTEST].[dbo].[PlanPerformOffsetConsume];
GO
-- ---------- PlanPerformPrintFinishing ----------
INSERT INTO [dbo].[PlanPerformPrintFinishing] ([PlanYear], [SchNo], [Part], [MachineId], [PerformId], [PerformDate], [PerformQty], [PerformWaste], [StartTime], [EndTime], [OrderNo], [ItemNo], [FinalConfirm], [UserConfirm], [DateConfirm], [PerformTime], [UserPerform], [PcName], [IpAddress])
SELECT [PlanYear], [SchNo], [Part], [MachineId], [PerformId], [PerformDate], [PerformQty], [PerformWaste], [StartTime], [EndTime], [OrderNo], [ItemNo], [FinalConfirm], [UserConfirm], [DateConfirm], [PerformTime], [UserPerform], [PcName], [IpAddress] FROM [MISTEST].[dbo].[PlanPerformPrintFinishing];
GO
-- ---------- PlanPerformPrintFinishingConsume ----------
INSERT INTO [dbo].[PlanPerformPrintFinishingConsume] ([PlanYear], [SchNo], [PerformId], [ConsumId], [ConsumValue])
SELECT [PlanYear], [SchNo], [PerformId], [ConsumId], [ConsumValue] FROM [MISTEST].[dbo].[PlanPerformPrintFinishingConsume];
GO
-- ---------- PlanPerformWaste ----------
INSERT INTO [dbo].[PlanPerformWaste] ([PlanYear], [Schno], [PerformId], [WasteId], [WasteValue])
SELECT [PlanYear], [Schno], [PerformId], [WasteId], [WasteValue] FROM [MISTEST].[dbo].[PlanPerformWaste];
GO
-- ---------- PlanPeriod ----------
INSERT INTO [dbo].[PlanPeriod] ([PlanYear], [PeriodId], [PeriodName], [StartDate], [EndDate], [Section], [Active])
SELECT [PlanYear], [PeriodId], [PeriodName], [StartDate], [EndDate], [Section], [Active] FROM [MISTEST].[dbo].[PlanPeriod];
GO
-- ---------- PlanProductionCapacity ----------
INSERT INTO [dbo].[PlanProductionCapacity] ([CapId], [Description], [MachineId], [Capacity], [PrepareTime], [Section], [Condition])
SELECT [CapId], [Description], [MachineId], [Capacity], [PrepareTime], [Section], [Condition] FROM [MISTEST].[dbo].[PlanProductionCapacity];
GO
-- ---------- PlanProductionMachine ----------
INSERT INTO [dbo].[PlanProductionMachine] ([MachineId], [MachineName], [MachinePrepareTime], [width], [length], [Capacity], [Preparetime], [Center], [Priority])
SELECT [MachineId], [MachineName], [MachinePrepareTime], [width], [length], [Capacity], [Preparetime], [Center], [Priority] FROM [MISTEST].[dbo].[PlanProductionMachine];
GO
-- ---------- PlanProductionMachineLimit ----------
INSERT INTO [dbo].[PlanProductionMachineLimit] ([id], [MachineId], [MaxLength], [MinLength], [MaxWidth], [MinWidth], [JoinType], [ColorQty], [DieCut])
SELECT [id], [MachineId], [MaxLength], [MinLength], [MaxWidth], [MinWidth], [JoinType], [ColorQty], [DieCut] FROM [MISTEST].[dbo].[PlanProductionMachineLimit];
GO
-- ---------- PlanProductionMachineProcess ----------
INSERT INTO [dbo].[PlanProductionMachineProcess] ([MachineId], [ProductProcessId], [Priority])
SELECT [MachineId], [ProductProcessId], [Priority] FROM [MISTEST].[dbo].[PlanProductionMachineProcess];
GO
-- ---------- PlanProductionProcess ----------
INSERT INTO [dbo].[PlanProductionProcess] ([ProductProcessId], [ProductProcessName], [ProductProcessTypeId], [ProductStepId], [Active])
SELECT [ProductProcessId], [ProductProcessName], [ProductProcessTypeId], [ProductStepId], [Active] FROM [MISTEST].[dbo].[PlanProductionProcess];
GO
-- ---------- PlanProductionStep ----------
INSERT INTO [dbo].[PlanProductionStep] ([ProductStepId], [ProductStepName], [ProductStepParentId], [Section], [Active])
SELECT [ProductStepId], [ProductStepName], [ProductStepParentId], [Section], [Active] FROM [MISTEST].[dbo].[PlanProductionStep];
GO
-- ---------- PlanScheduleDetail ----------
INSERT INTO [dbo].[PlanScheduleDetail] ([PlanYear], [SchNo], [Part], [CompoundId], [CompoundLength], [OrderNo], [ItemNo], [ProdQty], [SheetWeight], [JobType], [MouldNo], [WidthRepeat])
SELECT [PlanYear], [SchNo], [Part], [CompoundId], [CompoundLength], [OrderNo], [ItemNo], [ProdQty], [SheetWeight], [JobType], [MouldNo], [WidthRepeat] FROM [MISTEST].[dbo].[PlanScheduleDetail];
GO
-- ---------- PlanScheduleHeader ----------
INSERT INTO [dbo].[PlanScheduleHeader] ([PlanYear], [SchNo], [Part], [SchDate], [Priority], [ProcessStep], [ProdStep], [CompoundId], [ContractStaus], [TurnWorkTimeId], [TurnId], [MachineId], [WorkTime], [StartTime], [EndTime], [ProdTime], [ScheduleType], [CeaseId], [Capacity], [Comment], [UserId], [Reserved], [Section])
SELECT [PlanYear], [SchNo], [Part], [SchDate], [Priority], [ProcessStep], [ProdStep], [CompoundId], [ContractStaus], [TurnWorkTimeId], [TurnId], [MachineId], [WorkTime], [StartTime], [EndTime], [ProdTime], [ScheduleType], [CeaseId], [Capacity], [Comment], [UserId], [Reserved], [Section] FROM [MISTEST].[dbo].[PlanScheduleHeader];
GO
-- ---------- PlanScheduleHeaderTemp ----------
INSERT INTO [dbo].[PlanScheduleHeaderTemp] ([PlanYear], [TempSchNo], [UserId], [CompoundId], [OrderNo], [ItemNo])
SELECT [PlanYear], [TempSchNo], [UserId], [CompoundId], [OrderNo], [ItemNo] FROM [MISTEST].[dbo].[PlanScheduleHeaderTemp];
GO
-- ---------- PlanSchedulingCease ----------
INSERT INTO [dbo].[PlanSchedulingCease] ([PlanYear], [SchNo], [CeaseID], [CeaseMin])
SELECT [PlanYear], [SchNo], [CeaseID], [CeaseMin] FROM [MISTEST].[dbo].[PlanSchedulingCease];
GO
-- ---------- PlanTools ----------
INSERT INTO [dbo].[PlanTools] ([ToolsId], [Qty], [TypeId], [StateId], [Description], [RegisterDate], [HasLayout], [Comment], [Section], [ExpQty], [ExpYear], [MachineId], [EnterDate], [ItemNo])
SELECT [ToolsId], [Qty], [TypeId], [StateId], [Description], [RegisterDate], [HasLayout], [Comment], [Section], [ExpQty], [ExpYear], [MachineId], [EnterDate], [ItemNo] FROM [MISTEST].[dbo].[PlanTools];
GO
-- ---------- PlanToolsAccessSteps ----------
INSERT INTO [dbo].[PlanToolsAccessSteps] ([UserId], [TStepId], [AccessType], [UserType])
SELECT [UserId], [TStepId], [AccessType], [UserType] FROM [MISTEST].[dbo].[PlanToolsAccessSteps];
GO
-- ---------- PlanToolsAccessToolsType ----------
INSERT INTO [dbo].[PlanToolsAccessToolsType] ([UserdId], [ToolsTypeId])
SELECT [UserdId], [ToolsTypeId] FROM [MISTEST].[dbo].[PlanToolsAccessToolsType];
GO
-- ---------- PlanToolsEvent ----------
INSERT INTO [dbo].[PlanToolsEvent] ([EventId], [PlanYear], [TypeId], [ToolsId], [Date], [LayNO], [Qty], [Description], [UserId])
SELECT [EventId], [PlanYear], [TypeId], [ToolsId], [Date], [LayNO], [Qty], [Description], [UserId] FROM [MISTEST].[dbo].[PlanToolsEvent];
GO
-- ---------- PlanToolsEventChecked ----------
INSERT INTO [dbo].[PlanToolsEventChecked] ([PlanYear], [EventId], [TStepId], [OptionId], [PrimaryUser], [PrimaryDate], [SecondaryUser], [SecondaryDate], [CheckState], [PrimaryHour], [SecondryHour])
SELECT [PlanYear], [EventId], [TStepId], [OptionId], [PrimaryUser], [PrimaryDate], [SecondaryUser], [SecondaryDate], [CheckState], [PrimaryHour], [SecondryHour] FROM [MISTEST].[dbo].[PlanToolsEventChecked];
GO
-- ---------- PlanToolsEventCheckedComment ----------
INSERT INTO [dbo].[PlanToolsEventCheckedComment] ([PlanYear], [EventId], [TStepId], [Comment])
SELECT [PlanYear], [EventId], [TStepId], [Comment] FROM [MISTEST].[dbo].[PlanToolsEventCheckedComment];
GO
-- ---------- PlanToolsEventSchedule ----------
INSERT INTO [dbo].[PlanToolsEventSchedule] ([PlanYear], [SchNo], [EventId])
SELECT [PlanYear], [SchNo], [EventId] FROM [MISTEST].[dbo].[PlanToolsEventSchedule];
GO
-- ---------- PlanToolsLayout ----------
INSERT INTO [dbo].[PlanToolsLayout] ([ToolsId], [Qty], [LayNO], [Description], [RegisterDate], [ExpQty], [ExpYear], [StateId], [TypeId])
SELECT [ToolsId], [Qty], [LayNO], [Description], [RegisterDate], [ExpQty], [ExpYear], [StateId], [TypeId] FROM [MISTEST].[dbo].[PlanToolsLayout];
GO
-- ---------- PlanToolsLocation ----------
INSERT INTO [dbo].[PlanToolsLocation] ([LocationId], [ToolsId], [Qty], [TypeId])
SELECT [LocationId], [ToolsId], [Qty], [TypeId] FROM [MISTEST].[dbo].[PlanToolsLocation];
GO
-- ---------- PlanToolsLocationList ----------
INSERT INTO [dbo].[PlanToolsLocationList] ([LocationId], [LocationName], [Section], [TypeId])
SELECT [LocationId], [LocationName], [Section], [TypeId] FROM [MISTEST].[dbo].[PlanToolsLocationList];
GO
-- ---------- PlanToolsState ----------
INSERT INTO [dbo].[PlanToolsState] ([StateId], [StateName])
SELECT [StateId], [StateName] FROM [MISTEST].[dbo].[PlanToolsState];
GO
-- ---------- PlanToolsStep ----------
INSERT INTO [dbo].[PlanToolsStep] ([TStepId], [Name], [TypeId], [SecondryTitle])
SELECT [TStepId], [Name], [TypeId], [SecondryTitle] FROM [MISTEST].[dbo].[PlanToolsStep];
GO
-- ---------- PlanToolsStepCheckList ----------
INSERT INTO [dbo].[PlanToolsStepCheckList] ([TStepId], [OptionId], [Description])
SELECT [TStepId], [OptionId], [Description] FROM [MISTEST].[dbo].[PlanToolsStepCheckList];
GO
-- ---------- PlanToolsTemp ----------
INSERT INTO [dbo].[PlanToolsTemp] ([PlanYear], [TempEventId], [UserId])
SELECT [PlanYear], [TempEventId], [UserId] FROM [MISTEST].[dbo].[PlanToolsTemp];
GO
-- ---------- PlanToolsType ----------
INSERT INTO [dbo].[PlanToolsType] ([TypeId], [TypeName], [LayoutTitle], [Section])
SELECT [TypeId], [TypeName], [LayoutTitle], [Section] FROM [MISTEST].[dbo].[PlanToolsType];
GO
-- ---------- PlanTurnWorks ----------
INSERT INTO [dbo].[PlanTurnWorks] ([TurnId], [Description])
SELECT [TurnId], [Description] FROM [MISTEST].[dbo].[PlanTurnWorks];
GO
-- ---------- PlanTurnWorkTime ----------
INSERT INTO [dbo].[PlanTurnWorkTime] ([TurnWorkTimeId], [TurnWorkName], [StartTime], [EndTime], [IsOverTime])
SELECT [TurnWorkTimeId], [TurnWorkName], [StartTime], [EndTime], [IsOverTime] FROM [MISTEST].[dbo].[PlanTurnWorkTime];
GO
-- ---------- PlanWaste ----------
INSERT INTO [dbo].[PlanWaste] ([WasteId], [Title], [Active])
SELECT [WasteId], [Title], [Active] FROM [MISTEST].[dbo].[PlanWaste];
GO
-- ---------- ToolsAccessories ----------
INSERT INTO [dbo].[ToolsAccessories] ([ToolsId], [AccessoriesId])
SELECT [ToolsId], [AccessoriesId] FROM [MISTEST].[dbo].[ToolsAccessories];
GO
-- ---------- ToolsMachine ----------
INSERT INTO [dbo].[ToolsMachine] ([ToolsId], [MachineId])
SELECT [ToolsId], [MachineId] FROM [MISTEST].[dbo].[ToolsMachine];
GO
PRINT 'OffsetPlaning data copied.';
GO
