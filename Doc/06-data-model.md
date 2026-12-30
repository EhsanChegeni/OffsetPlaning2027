# مدل داده — دیتابیس OffsetPlaning

دیتابیس مقصد: `OffsetPlaning` روی سرور `172.20.20.12` (در ابتدا خالی و فقط شامل schema `dbo` بود).

## اسکریپت‌ها

| فایل | کار |
| --- | --- |
| `IntegrationDB/03_OffsetPlaning/01_OffsetTables_Schema.sql` | ایجاد ۵۱ جدول افست با PK، ایندکس‌ها و Defaultها |
| `IntegrationDB/03_OffsetPlaning/02_OffsetTables_Data.sql` | کپی داده از `MISTEST.dbo.*` به `OffsetPlaning.dbo.*` با حفظ IDENTITY؛ یک‌بار پس از ایجاد جداول |
| `IntegrationDB/03_OffsetPlaning/03_AuthTables.sql` | ایجاد `Admin`، `Role`، `ActionType`، `Action`، `RoleAction` + Stored Procedureهای `Sp_GetAllowRoleAction`/`SP_RoleActions`/`Sp_GetErpUser` + seed دادهٔ کنترل دسترسی (همان سیستم جانمایی) |

اسکریپت اسکیما برای دیتابیس خالی نوشته شده است؛ اگر جداول از قبل وجود داشته باشند اجرای مجدد خطا می‌دهد. اسکریپت داده نیز فقط برای دیتابیس خالی/یک‌بار اجرا مناسب است. اسکریپت‌ها روی سرور تست فقط در ترنزکشن `ROLLBACK` اعتبارسنجی شده‌اند و اجرای واقعی با کاربر است.

## خواندن لیست سفارش‌ها (صفحهٔ `/Orders`)

- کوئری این صفحه در Stored Procedure `dbo.Sp_OrderList(@SaleYear, @Section, @StartDate, @EndDate, @CurrentRow, @PageSize, @SortColumn, @SortDirection, @FilterDocNumber, @FilterItemNo, @FilterItemnoFdesc)` (صفحه‌بندی سمت سرور با `OFFSET/FETCH` و ستون `TotalItem`) است (`IntegrationDB/03_OffsetPlaning/04_OrderList_Procedure.sql`) و ریپازیتوری آن را با `CommandType.StoredProcedure` صدا می‌زند.
- برگه کار سفارشنامه (صفحهٔ `/Report/PrintOrder`) از Stored Procedure `dbo.Sp_OrderJobTicket(@SaleYear, @DocNumber, @ItemNo)` خوانده می‌شود (`IntegrationDB/03_OffsetPlaning/05_OrderJobTicket_Procedure.sql`). مبنای نمایش، گزارش `frmJobTicket` افست و خروجی `Sp_OffsetPrintOrder` است.
- KPI «تعداد برگ روز جاری» بالای صفحهٔ `/Orders` از `dbo.Sp_OrderDailySheet(@SaleYear, @Section, @Date)` خوانده می‌شود (`IntegrationDB/03_OffsetPlaning/06_OrderDailySheet_Procedure.sql`).
- منبع داده: `OffsetPlaning.dbo.PlanPeriod` (سال مالی پیش‌فرض فعال برای `Section = 2`)، `IntegrationDB.Integration.vw_ERP_Orders`، `vw_ERP_OrderItems`، `vw_ERP_OrderItemSpecs`، `vw_ERP_Products`، `vw_ERP_Customers`، `vw_ERP_OrderAdaptations`، `vw_ERP_Inventory` و جداول محلی `PlanOrderApprove`، `PlanMTOrder`، `PlanScheduleDetail`.
- فیلترها مثل `frmOrders`: `DocumentType = 62`، `Store IN (6, 7)`، `SectionId = 2`، `OrderYear = سال مالی` و `DocumentDate` بین تاریخ شروع/پایان (رشتهٔ شمسی `yyyy/MM/dd`).
- ستون‌های `Approved`، `MTOed`، `SCHed`، `CloseValue` و `ReceiveDate` هم در DTO خوانده می‌شوند تا در گام رنگ‌بندی ردیف‌ها استفاده شوند. `RemainDays` در C# از اختلاف `IssuDate` با امروز محاسبه می‌شود.
- پیش‌نیاز: اجرای ویوهای به‌روز `IntegrationDB/01_Tadvin` و `02_Integration` و اجرای `03_OffsetPlaning/01_OffsetTables_Schema.sql` و `02_OffsetTables_Data.sql`.

## دریافت و حذف دریافت سفارش و تکنولوژی ساخت (صفحهٔ `/Orders`)

اسکریپت `IntegrationDB/03_OffsetPlaning/07_OrderReceive_Procedure.sql` سه Stored Procedure را در `OffsetPlaning` می‌سازد (اجرای دستی با `sqlcmd -f 65001`؛ مبنا: `frmOrders`، `frmMTWizardControl` و `frmMTW1` در WinForms). خواندن‌ها فقط از ویوهای `IntegrationDB.Integration.vw_ERP_*` است و نوشتن/حذف در جداول تدوین از طریق Stored Procedureهای لایه‌بندی‌شدهٔ `IntegrationDB` انجام می‌شود:

- `dbo.Sp_OrderReceiveInfo(@SaleYear, @Section, @DocNumber)`: خروجی اول سربرگ سفارش `(SaleYear, Section, DocNumber, DocDate, IssuDate, CustomerId, CustomerName, ContractNo, Store, TotalQty)` و خروجی دوم ردیف‌های سفارش `(Seq, OrderRow, ProductId, ProductName, Quantity, IsProduct, Store, MouldNo, AdaptQty, AllowTolerance, ToleranceQty, LengthSheet, WidthSheet, ColorQty, PrintCartNo, IdPrint)` را برمی‌گرداند. `UnitPrice` فقط داخل SP برای تعیین `IsProduct` استفاده می‌شود و در خروجی/برنامه نیست (ردیف با `UnitPrice <> 1` پیش‌فرض «محصول» و تیک‌خورده است). `MouldNo` («مونتاژ») با فرمول `Sp_OrderList` محاسبه می‌شود: `(MouldNoMakus خالی/صفر ? 1 : MouldNoMakus) × (NesbatBoresh خالی ? MouldNo : MouldNo / NesbatBoresh)`؛ `AdaptQty` («تعداد تعدیل») از `Integration.vw_ERP_OrderAdaptations`؛ `AllowTolerance` و `ToleranceQty` («تلورانس تولید») از تابع مشترک `dbo.fn_GetAllowTolerance(@CustomerId, @OrderQty, @HaveUV)` (تعریف در `09_Tolerance.sql`؛ معادل `SP_GetAllowToleranceTemporary` وین‌فرمز روی `dbo.PlanOffsetBuildToleranceTemporary`) (`CustomerId` مشتری یا ۰، `Active = 1`، `HaveUV` از `LocalUV` کارت چاپ یا `-1`، حداقل/حداکثر تیراژ بر اساس تیراژ برگ `(Quantity + AdaptQty) / MouldNo`؛ ترتیب اولویت مشتری خاص سپس `MaxOrderQty` صعودی). `ToleranceQty = (Quantity + AdaptQty) × (1 + AllowTolerance / 100)` و اگر ردیفی پیدا نشود `AllowTolerance = 0` است. هیچ ارجاع مستقیمی به `TFMIS` ندارد.
- `dbo.Sp_ReceiveOrder(@SaleYear, @Section, @DocNumber, @ReceiveDate, @ProductRows = NULL, @UserCode = N'6210')`: در یک ترنزکشن، ردیف‌های سفارش را در `OffsetPlaning.dbo.PlanOrderApprove` ثبت می‌کند، تکنولوژی ساخت را در `PlanMTOrder`/`PlanMTItem` می‌سازد (مراحل برش، چاپ، ورنی/یووی/فویل، دایکات، پنجره، پوشال و بسته‌بندی مطابق الگوریتم `frmMTWizardControl`) و ثبت درخواست برنامه‌ریزی تدوین را با فراخوانی `IntegrationDB.Integration.Sp_ERP_SaveOrderPlanRequest(@SaleYear, @Section, @DocNumber, @ReceiveDate, @UserCode)` انجام می‌دهد. خروجی اول `(Status, Message)` و خروجی دوم مراحل ساخته‌شده `(ItemProd, ProductName, Priority, ProductProcessId, StepName, ProcessName, MachineId, Version)` است. `@ProductRows` لیست `OrderRow`های تیک‌خورده به‌صورت `"1,2,3"` است؛ اگر `NULL` باشد ردیف‌های `UnitPrice <> 1` انتخاب می‌شوند. سفارش دریافت‌شده دوباره پذیرفته نمی‌شود.
- `dbo.Sp_RemoveOrderReceive(@SaleYear, @Section, @DocNumber)`: خروجی `(Status, Message)`؛ فقط برای سفارش دریافت‌شده و برنامه‌ریزی‌نشده (نبود رکورد در `PlanScheduleDetail`) مجاز است و رکوردهای همان سفارش را از `PlanOrderApprove`، `PlanMTOrder`، `PlanMTItem` (در صورت استفاده نبودن در سفارش دیگر با همان `Version`) و درخواست برنامه‌ریزی تدوین (با فراخوانی `IntegrationDB.Integration.Sp_ERP_RemoveOrderPlanRequest(@SaleYear, @Section, @DocNumber, @Stores)`) حذف می‌کند.
- **لایهٔ نوشتن در تدوین (`IntegrationDB`)**: ارجاع مستقیم به `TFMIS` فقط در `IntegrationDB/01_Tadvin/Sp_SaveOrderPlanRequest.sql` (`Tadvin.Sp_SaveOrderPlanRequest`) و `Sp_RemoveOrderPlanRequest.sql` (`Tadvin.Sp_RemoveOrderPlanRequest`) است که در `TFMIS.dbo.PlanRqstHeder` و `TFMIS.dbo.PlanRqstDetail` درج/حذف می‌کنند. رابط مصرفی برنامه‌ها `IntegrationDB/02_Integration/Sp_ERP_SaveOrderPlanRequest.sql` و `Sp_ERP_RemoveOrderPlanRequest.sql` (`Integration.Sp_ERP_*`) است. هیچ اسکریپتی در `03_OffsetPlaning` مستقیماً به `TFMIS` دسترسی ندارد. به‌دلیل تراکنش بین‌دیتابیسی، کاربر اتصال برنامه باید علاوه بر `EXECUTE` روی SPهای `Integration.Sp_ERP_*`، روی دو جدول تدوین هم دسترسی نوشتن داشته باشد (مگر ownership chaining بین دو دیتابیس فعال باشد).
- در برنامه: DTOهای `OrderReceiveInfoDto`/`OrderReceiveHeaderDto`/`OrderReceiveItemDto`/`OrderReceiveResultDto`/`OrderReceiveStepDto`، متدهای `GetReceiveInfo`/`ReceiveOrder`/`RemoveReceive` در `IOrderRepository`/`OrderRepository`، کوئری/کامندهای `GetOrderReceiveInfoQuery`/`ReceiveOrderCommand`/`RemoveOrderReceiveCommand` و مودال‌های دریافت/حذف دریافت در صفحهٔ `/Orders`. مودال دریافت «انبار»، «فی» و «تاریخ دریافت» را نمایش نمی‌دهد؛ تاریخ دریافت مثل WinForms پیش‌فرض امروز است و در `Sp_ReceiveOrder` ارسال می‌شود.
- پیش‌نیاز اجرا: اسکریپت‌های `01_Tadvin/Sp_SaveOrderPlanRequest.sql`، `01_Tadvin/Sp_RemoveOrderPlanRequest.sql`، `02_Integration/Sp_ERP_SaveOrderPlanRequest.sql` و `02_Integration/Sp_ERP_RemoveOrderPlanRequest.sql` باید قبل از استفاده از قابلیت دریافت اجرا شده باشند.
- وضعیت اسکریپت‌ها: این چهار SP و نسخه‌های اولیهٔ SPهای دریافت روی سرور اجرا شده‌اند؛ نسخهٔ به‌روزشدهٔ `03_OffsetPlaning/07_OrderReceive_Procedure.sql` (با ستون‌های مونتاژ/تعدیل/تلورانس در `Sp_OrderReceiveInfo`) باید دستی با `sqlcmd -f 65001` دوباره اجرا شود.

## جداول اصلی افست (۵۱ جدول)

- **برنامه‌ریزی و شیفت**: `PlanScheduleHeader`, `PlanScheduleHeaderTemp`, `PlanScheduleDetail`, `PlanPeriod`, `PlanTurnWorks`, `PlanTurnWorkTime`, `PlanSchedulingCease`, `PlanCeaseLists`, `PlanOrderApprove`, `PlanOrderProcessed`, `PlanOffsetBuildTolerance`, `PlanOffsetBuildToleranceTemporary`
- **تولید، دستگاه و فرآیند**: `PlanProductionCapacity`, `PlanProductionMachine`, `PlanProductionMachineLimit`, `PlanProductionMachineProcess`, `PlanProductionProcess`, `PlanProductionStep`, `PlanMTOrder`, `PlanMTItem`, `PlanConsumeList`, `PlanWaste`, `MachineProcessWaste`, `Accessories`, `PlanItemImpactFactor`
- **عملکرد و توقفات**: `PlanPerformOffset`, `PlanPerformOffsetCease`, `PlanPerformOffsetConsume`, `PlanPerformPrintFinishing`, `PlanPerformPrintFinishingConsume`, `PlanPerformWaste`, `PlanPerformCorrugated`
- **کارتن/ترکیب (کپی‌شده برای استقلال افست)**: `PlanCorrugatedBundle`, `PlanCorrugatedCompound`
- **قالب و ابزار**: `PlanTools`, `PlanToolsAccessToolsType`, `PlanToolsAccessSteps`, `PlanToolsEvent`, `PlanToolsEventChecked`, `PlanToolsEventCheckedComment`, `PlanToolsEventSchedule`, `PlanToolsLayout`, `PlanToolsLocation`, `PlanToolsLocationList`, `PlanToolsState`, `PlanToolsStep`, `PlanToolsStepCheckList`, `PlanToolsTemp`, `PlanToolsType`, `ToolsAccessories`, `ToolsMachine`

### تصمیم کپی جداول مشترک

چون برخی جداول بین افست و کارتن مشترک‌اند (مثل `PlanScheduleHeader`, `PlanSchedulingCease`, `PlanPerformPrintFinishing`, `PlanPerformCorrugated`, `PlanCorrugatedCompound`, `PlanItemImpactFactor`, `PlanMTOrder`, `PlanTools` و ...)، برای اینکه دیتابیس افست کاملاً مستقل شود، این جداول هم در `OffsetPlaning` ایجاد و کپی شده‌اند و در `MISTEST` دست‌نخورده باقی می‌مانند. اگر تصمیم کاربر این باشد که بعضی جداول از دیتابیس کارتن مشترک خوانده شوند، باید در گام تعیین تکلیف نسخهٔ قدیمی MISTEST اصلاح شود.

### نکتهٔ نام‌گذاری ستون‌ها

نام ستون‌ها و نوع‌ها از اسکیمای واقعی `MISTEST` (از روی خود جداول) استخراج و تولید شده‌اند تا داده‌ها بدون تبدیل کپی شوند. ستون `ID` یا کلیدهای IDENTITY در اسکریپت داده با `SET IDENTITY_INSERT` حفظ می‌شوند.

## جداول کنترل دسترسی محلی (۵ جدول — همان سیستم جانمایی)

| جدول | ستون‌های کلیدی | توضیح |
| --- | --- | --- |
| `dbo.Role` | `RoleId` (PK)، `Description`، `CreateDate`، `CreateDateShow`، `Active` | نقش‌های برنامه؛ seed: `Expert-IT`, `Officer-IT` (کپی از جانمایی) |
| `dbo.Admin` | `AdminId` (PK = شمارهٔ پرسنلی)، `RoleId` (FK)، `Username`، `Password`، `Name`، `Lastname`، `Mobile`، `EnterDate`، `EnterDateShow`، `Active` | کاربر با `Username = preferred_username` از Auth تطبیق داده می‌شود؛ seed: `AdminId = 7104` (`e.babaei`, نقش `Officer-IT`) |
| `dbo.ActionType` | `ActionTypeId` (PK)، `Name`، `Active` | انواع دسترسی؛ seed: `1` صفحه، `2` دکمه، `3` بخش، `4` منو |
| `dbo.Action` | `ActionId` (PK)، `ActionTypeId` (FK)، `Name`، `Link`، `Active` | دسترسی‌ها؛ `ActionId` مسیر صفحه یا شناسهٔ بخش/منو/دکمه است |
| `dbo.RoleAction` | `(RoleId, ActionId)` (PK)، FK به `Role` و `Action` | دسترسی‌های هر نقش؛ seed: ردیف‌های `Officer-IT` کپی از جانمایی + دسترسی صفحات فعلی افست |

Stored Procedureها:
- `dbo.Sp_GetAllowRoleAction(@RoleId, @ActionId)`: بررسی وجود ردیف مجوز با `Action` و `Role` فعال.
- `dbo.SP_RoleActions(@RoleId)`: فهرست همهٔ `Action`های فعال با مقدار `Access` برای نقش.
- `dbo.Sp_GetErpUser(@UserId)`: اطلاعات پرسنلی از `IntegrationDB.Integration.vw_ERP_Users`.

نکته: جداول قبلی `AppRole`، `AppUser`، `AppRolePage` دیگر توسط برنامه استفاده نمی‌شوند و در اسکریپت جدید ساخته نمی‌شوند (حذف آن‌ها انجام نشده است).

## جداول MISTEST که منتقل نشدند

جداول مخصوص کارتن (مثل `PlanCorrugatedBundle`... در صورت وجود در گروه کارتن) و ویوها/توابع/استورهای قدیمی `TFV_Offset_*` در `OffsetPlaning` ساخته نشده‌اند. فهرست ۵۱ جدول از بستار وابستگی ویوهای قدیمی، کد WinForms و روابط FK استخراج شده است. برای اطمینان نهایی می‌توان فهرست جداول استفاده‌شده در نسخهٔ WinForms را با این فهرست مقایسه کرد.

### تنظیمات تکنولوژی ساخت (صفحهٔ `/Settings/Technology`)

- اسکریپت `IntegrationDB/03_OffsetPlaning/08_TechnologySettings.sql` دو جدول `dbo.PlanMTProcessSetting` (اولویت/فعال‌بودن/ثبت همهٔ دستگاه‌های هر فرآیند) و `dbo.PlanMTProcessCondition` (شرط‌های فعال‌شدن فرآیند بر اساس اطلاعات سفارش به‌صورت گروه‌های AND/OR) و تابع `dbo.fn_PlanMTConditionMatch` را می‌سازد.
- دادهٔ اولیه از الگوریتم WinForms و سابقهٔ `PlanMTItem` استخراج شده است: ترتیب فرآیندها (برش ۲۱ ← چاپ رو ۲۲ ← چاپ پشت ۲۳ ← ورنی موضعی ۲۴ ← یووی ۲۵ ← برجسته ۳۰ ← یووی هایبرید ۳۲ ← طلاکوب ۲۶ ← نقره‌کوب ۴۸ ← دایکات ۲۷ ← ویندوپچ ۲۸ ← چسب ۲۹ ← پوشال و بسته‌بندی ۳۱) و شرط هر فرآیند (مثلاً `ColorQty >= 1` یا `IdPrint hasValue` برای چاپ رو، `DownColor <> 0` برای چاپ پشت، `LocalVarnished = 1` برای ورنی، `Inlay = 1` برای طلاکوب، `FittingBox = 1` یا `OrderDot hasValue` برای دایکات و ...).
- مراحل تولید (`PlanProductionStep` با `Section = 2`)، نام/مرحلهٔ فرآیندها، شرط‌ها و دستگاه‌های هر فرآیند (`PlanProductionMachineProcess` با اولویت) از همین صفحه قابل ویرایش‌اند. شرط‌های یک `GroupNo` با AND و گروه‌های مختلف با OR ترکیب می‌شوند.
- `Sp_ReceiveOrder` هنگام دریافت سفارش، فرآیندهای فعال را به ترتیب `Priority` ارزیابی می‌کند و برای هر فرآیند واجد شرط، دستگاه مناسب را بر اساس اولویت و محدودیت‌های `PlanProductionMachineLimit` انتخاب می‌کند (برای فرآیندهایی مثل برش که `UseAllMachines = 1` دارند همهٔ دستگاه‌های آن فرآیند به ترتیب اولویت ثبت می‌شوند). `NextProductProcessId` همچنان در `PlanMTItem` ذخیره می‌شود ولی در خروجی وب برگردانده نمی‌شود.
