# IntegrationDB — اسکریپت‌های دیتابیس

همهٔ اسکریپت‌ها به‌صورت دستی اجرا می‌شوند. ترتیب پیشنهادی:
> اگر اسکریپت متن فارسی دارد (از جمله Stored Procedureهای `01_Tadvin`، `02_Integration`، `05_OrderJobTicket_Procedure.sql` و `07_OrderReceive_Procedure.sql`)، با `sqlcmd -f 65001` اجرا کنید؛ وگرنه متن فارسی داخل Stored Procedure به‌صورت نامفهوم ذخیره می‌شود.
- `08_TechnologySettings.sql`: ساخت جداول تنظیمات تکنولوژی ساخت (`PlanMTProcessSetting`, `PlanMTProcessCondition`)، تابع `fn_PlanMTConditionMatch` و دادهٔ اولیه از الگوریتم/سابقهٔ `PlanMTItem`؛ قبل از `07_OrderReceive_Procedure.sql` اجرا شود.

## ۱) اشیای IntegrationDB (روی دیتابیس `IntegrationDB`)

1. فایل‌های `01_Tadvin/*.sql` را به ترتیب اجرا کنید: ۱۴ ویو (CREATE OR ALTER VIEW) + ۲ Stored Procedure نوشتن در تدوین (`Sp_SaveOrderPlanRequest.sql`، `Sp_RemoveOrderPlanRequest.sql`).
   - سه ویوی `Tadvin.vw_Users`، `Tadvin.vw_Labels`، `Tadvin.vw_JointTypes` از قبل موجود و بدون تغییر استفاده می‌شوند.
   - دو SP جدید در `Tadvin` تنها محل دسترسی مستقیم به `TFMIS.dbo.PlanRqstHeder` و `TFMIS.dbo.PlanRqstDetail` هستند (درج/حذف درخواست برنامه‌ریزی تدوین). این فایل‌ها متن فارسی دارند و باید با `sqlcmd -f 65001` اجرا شوند.
2. فایل‌های `02_Integration/*.sql` را اجرا کنید: ۱۷ ویو (CREATE OR ALTER VIEW) + ۲ رابط Stored Procedure (`Sp_ERP_SaveOrderPlanRequest.sql`، `Sp_ERP_RemoveOrderPlanRequest.sql`).
   - این اشیا به ویوها/SPهای `Tadvin` وابسته‌اند؛ پس از مرحلهٔ ۱ اجرا شوند.
   - ویوهای جدید و ستون‌های جدید فقط بر اساس مصرف واقعی افست WinForms هستند و فیلتر `Section = 2` در خود ویوها اعمال نمی‌شود (در برنامهٔ افست اعمال می‌شود). ویوهایی که از قبل در DB بودند هیچ ستونی از دست نمی‌دهند؛ ستون قدیمی با همان نام و منبع می‌ماند و هر ستون منبع فقط یک بار در ویو می‌آید (جزئیات در `Doc/07-integration-views.md`).
   - رابط‌های `Integration.Sp_ERP_SaveOrderPlanRequest` و `Integration.Sp_ERP_RemoveOrderPlanRequest` مصرف‌کنندهٔ لایهٔ `Tadvin` هستند و برنامه‌ها فقط این‌ها را صدا می‌زنند؛ بنابراین `03_OffsetPlaning/07_OrderReceive_Procedure.sql` هیچ ارجاع مستقیمی به `TFMIS` ندارد.

## ۲) دیتابیس OffsetPlaning (روی دیتابیس `OffsetPlaning`)

1. `03_OffsetPlaning/01_OffsetTables_Schema.sql` — ایجاد ۵۱ جدول افست (روی دیتابیس خالی).
2. `03_OffsetPlaning/02_OffsetTables_Data.sql` — کپی داده از `MISTEST` (یک‌بار، پس از اسکیما؛ سنگین).
3. `03_OffsetPlaning/03_AuthTables.sql` — ایجاد `Admin`, `Role`, `ActionType`, `Action`, `RoleAction` و Stored Procedureهای `Sp_GetAllowRoleAction`/`SP_RoleActions`/`Sp_GetErpUser` + seed (همان سیستم جانمایی: `ActionType` کامل، نقش‌های `Expert-IT`/`Officer-IT`، کاربر `AdminId=7104` و `RoleAction`های `Officer-IT` + صفحات فعلی افست).
4. `03_OffsetPlaning/04_OrderList_Procedure.sql` — ایجاد Stored Procedure `Sp_OrderList` (کوئری بزرگ فهرست سفارش‌های صفحهٔ `/Orders`؛ فیلتر `Section = @Section` و بقیهٔ شرط‌های افست داخل SP است). مرتب‌سازی (`@SortColumn`/`@SortDirection`) و فیلتر ستونی (`@FilterDocNumber`/`@FilterItemNo`/`@FilterItemnoFdesc`) هم سمت سرور است.
5. `03_OffsetPlaning/05_OrderJobTicket_Procedure.sql` — ایجاد Stored Procedure `Sp_OrderJobTicket(@SaleYear, @DocNumber, @ItemNo)` (یک ردیف داده برگه کار سفارشنامه برای دکمهٔ «پرینت سفارشنامه» صفحهٔ `/Orders`؛ منبع آن ویوهای `IntegrationDB.Integration.vw_ERP_*` است).
6. `03_OffsetPlaning/06_OrderDailySheet_Procedure.sql` — ایجاد Stored Procedure `Sp_OrderDailySheet(@SaleYear, @Section, @Date)` (جمع تعداد برگ روز جاری بخش افست برای نوار KPI صفحهٔ `/Orders`؛ مبنا: `SelectDailySheet` در `frmOrders`).
7. `03_OffsetPlaning/09_Tolerance.sql` — ایجاد تابع مشترک `dbo.fn_GetAllowTolerance(@CustomerId, @OrderQty, @HaveUV)` (معادل دقیق `SP_GetAllowToleranceTemporary` وین‌فرمز؛ درصد تلورانس ساخت بر اساس `PlanOffsetBuildToleranceTemporary`). این تابع در هر SP یا کوئری قابل استفاده است و در برنامهٔ وب با سرویس `IToleranceService` (`OffsetPlaning.Infrastructure/Services/ToleranceService.cs`) صدا زده می‌شود. قبل از `07_OrderReceive_Procedure.sql` اجرا شود.
8. `03_OffsetPlaning/07_OrderReceive_Procedure.sql` — ایجاد Stored Procedureهای دریافت سفارش: `Sp_OrderReceiveInfo(@SaleYear, @Section, @DocNumber)` (سربرگ و ردیف‌های سفارش برای مودال دریافت؛ فقط از ویوهای `Integration.vw_ERP_*` به‌علاوهٔ تابع مشترک `dbo.fn_GetAllowTolerance` برای محاسبهٔ درصد و تیراژ تلورانس تولید؛ خروجی شامل مونتاژ محاسبه‌شده، تعداد تعدیل و تلورانس است و `UnitPrice` را برنمی‌گرداند)، `Sp_ReceiveOrder(@SaleYear, @Section, @DocNumber, @ReceiveDate, @ProductRows, @UserCode)` (درج `PlanOrderApprove`، `PlanMTOrder`، `PlanMTItem` + ساخت مراحل تکنولوژی ساخت + فراخوانی `Integration.Sp_ERP_SaveOrderPlanRequest` برای ثبت درخواست برنامه‌ریزی تدوین) و `Sp_RemoveOrderReceive(@SaleYear, @Section, @DocNumber)` (حذف دریافت در صورت دریافت‌شده و برنامه‌ریزی‌نشده بودن + فراخوانی `Integration.Sp_ERP_RemoveOrderPlanRequest`). با `sqlcmd -f 65001` اجرا شود.
   - پیش‌نیاز: چهار SP مرحلهٔ ۱ و ۲ (`01_Tadvin/Sp_SaveOrderPlanRequest.sql`، `01_Tadvin/Sp_RemoveOrderPlanRequest.sql`، `02_Integration/Sp_ERP_SaveOrderPlanRequest.sql`، `02_Integration/Sp_ERP_RemoveOrderPlanRequest.sql`) باید از قبل اجرا شده باشند.
   - این SPها مستقیم به `TFMIS` دسترسی ندارند؛ نوشتن/حذف در `TFMIS.dbo.PlanRqstHeder` و `TFMIS.dbo.PlanRqstDetail` فقط داخل SPهای `Tadvin` انجام می‌شود. به‌دلیل تراکنش بین‌دیتابیسی، کاربر اتصال برنامه باید `EXECUTE` روی `Integration.Sp_ERP_*` و دسترسی نوشتن روی آن دو جدول `TFMIS` را داشته باشد (مگر ownership chaining بین دو دیتابیس فعال باشد).

## ۳) ثبت کلاینت هویت (روی دیتابیس `AsanSoftAuth`)

1. `04_Auth/Register_Client.sql` — ثبت/به‌روزرسانی کلاینت `offsetplaning` و دسترسی کاربران تست.

## نکات

- اسکریپت‌های ویوها و اسکیمای جداول/احراز هویت در ترنزکشن `ROLLBACK` اعتبارسنجی شده‌اند؛ اسکریپت داده به‌دلیل حجم بالا اجرای برگشتی نشده است.
- چهار SP نوشتن در تدوین (`01_Tadvin/Sp_SaveOrderPlanRequest.sql`، `01_Tadvin/Sp_RemoveOrderPlanRequest.sql`، `02_Integration/Sp_ERP_SaveOrderPlanRequest.sql`، `02_Integration/Sp_ERP_RemoveOrderPlanRequest.sql`) و نسخه‌های اولیهٔ `03_OffsetPlaning/07_OrderReceive_Procedure.sql` روی سرور اجرا شده‌اند؛ پس از تغییر اخیر `Sp_OrderReceiveInfo` (مونتاژ/تعداد تعدیل/تلورانس تولید)، فایل `07_OrderReceive_Procedure.sql` باید دستی دوباره اجرا شود.
- هیچ اسکریپتی جداول `MISTEST` را تغییر نمی‌دهد یا حذف نمی‌کند.
- `Register_Client.sql` دارای هش SHA-256 کلاینت است؛ مقدار خام کلاینت در `appsettings.json` بخش `Oidc:ClientSecret` قرار دارد.
- ترتیب ۳ مستقل از ۱ و ۲ است.
- ویوهای بی‌استفادهٔ `vw_InventoryShelves`/`vw_ERP_InventoryShelves`، `vw_LayerTypes`/`vw_ERP_LayerTypes`، `vw_ItemGroups`/`vw_ERP_ItemGroups`، `vw_PrintClasses`/`vw_ERP_PrintClasses` و `vw_Processes`/`vw_ERP_Processes` حذف شدند. `vw_CardBoardTypes`/`vw_ERP_CardBoardTypes` برای `MoghvaMasrafi` برگه کار اضافه شد و `vw_IngratTypes`/`vw_ERP_IngratTypes` به `IdIngrat` و `Geramaj` محدود شد.
