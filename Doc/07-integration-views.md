# ویوهای IntegrationDB

دیتابیس `IntegrationDB` روی سرور تست از قبل دارای schemaهای `Tadvin`، `Integration` و `Rahkaran` و ۹ ویوی استاندارد مرتبط با جانمایی بود. قواعد بازبینی نهایی:

- لایهٔ `Tadvin.vw_*` مستقیماً از `TFMIS` می‌خواند.
- لایهٔ `Integration.vw_ERP_*` فقط از ویوهای `Tadvin` می‌خواند و مصرف‌کنندهٔ نهایی برنامه است.
- همهٔ ستون‌ها CAST/TRY_CAST صریح دارند.
- **کالیشن ستون‌های کلیدی**: ستون‌های متنی TFMIS کالیشن `SQL_Latin1_General_CP1256_CI_AS` دارند. فقط کلیدهای رشته‌ای که در JOIN با جدول‌های `OffsetPlaning` (با کالیشن `Persian_100_CI_AI`) یا با این کلیدها شرکت می‌کنند با `COLLATE DATABASE_DEFAULT` تبدیل می‌شوند: `vw_Products.ProductId`، `vw_OrderItems.ProductId`، `vw_OrderAdaptations.ItemNo` و `vw_Inventory.ProductId`. بقیهٔ ستون‌های متنی کالیشن منبع را نگه می‌دارند تا هزینهٔ تبدیل کالیشن اضافه نشود.
- **حفظ ستون‌های ویوهای موجود**: ویویی که از قبل در `IntegrationDB` وجود دارد نباید هیچ ستونی از دست بدهد. ستون‌های قدیمی با همان نام و همان منبع می‌مانند. ستون جدید فقط برای ستونی اضافه می‌شود که هنوز در ویو نیست؛ اگر همان ستون منبع قبلاً در ویو آمده (مثل `c.IdCustomer` که با نام `CustomerId` آمده)، نام دوم اضافه نمی‌شود. هر ستون منبع فقط یک بار در ویو می‌آید. این قاعده برای هر دو schema `Tadvin` و `Integration` است.
- **ملاک مصرف واقعی**: ویوهای جدید و ستون‌های جدید باید حتماً در افست WinForms با `Section = 2` مصرف داشته باشند (کد فرم/گزارش/محاسبه/شرط فیلتر/خروجی نمایش‌داده‌شده). صرف وجود نام در `SELECT` یک ویوی قدیمی یا یک ستون مخفی/خوانده‌نشده کافی نیست.
- **نام نهایی ستون**: ستون‌های جدید (غیرتکراری) با نام‌های نهایی مصرفی در افست WinForms اضافه شده‌اند (`Geramaj`, `Chapkhane`, `MoghvaMasrafi`, `MoghvaBrand`, `PrintCartNo`, `DesignPackageNo`, `MapNo`, `BargQty`, `NesbatBoresh`, `TirajMachine`, `MouldNoMakus`, `Edgesheet`, `ingratFact`, `PaletQty`, `PackageQty`, `AdersIssu`, `VendorSite`, `MaterialNo`, `DocFdesc`, ...).
- سه ویوی موجود `Tadvin.vw_Users`، `Tadvin.vw_Labels` و `Tadvin.vw_JointTypes` دست‌نخورده می‌مانند (فایلی در `01_Tadvin` ندارند).

## فهرست ویوها

### حذف‌شده‌ها (بی‌مصرف در Section=2)
- `vw_ItemGroups` / `vw_ERP_ItemGroups`: شرط ظرفیت Section=2 فقط روی کد خام `ItemNo.ItemGroup` است؛ نام گروه (`ItemGroup.Fdesc`) در گرید مخفی است و خوانده نمی‌شود.
- `vw_PrintClasses` / `vw_ERP_PrintClasses`: `ClassType` در گریدها مخفی است و `IdPrintClass` در هیچ فرم/شرط/گزارش افست خوانده نمی‌شود.
- `vw_Processes` / `vw_ERP_Processes`: `PlanProcess` فقط در `TFV_Offset_IdentityQalebAsan` آمده و `ProcessName` آن در فرم‌های افست خوانده نمی‌شود؛ فرآیندهای UI از `PlanProductionProcess.ProductProcessName` می‌آیند.
- قبلاً نیز `vw_InventoryShelves` و `vw_LayerTypes` حذف شده بودند.

### اضافه‌شده
- `vw_CardBoardTypes` / `vw_ERP_CardBoardTypes`: جدول `SaleCardboardType` در `Sp_OffsetPrintOrder` روی `SaleDetailCNSHeder.CardBoardType` JOIN می‌شود و `MoghvaMasrafi` را برای برگه کار `frmJobTicket` می‌دهد.

## Tadvin (`IntegrationDB/01_Tadvin/` — ۱۴ فایل ویو + ۲ فایل Stored Procedure)

ستون‌های جدول‌های زیر به ترتیب: ابتدا ستون‌های قدیمی ویوی موجود در DB، سپس ستون‌های نهایی افست Section=2.

| ویو | ستون‌ها | یادداشت |
| --- | --- | --- |
| `vw_Customers` | `CustomerId`, `CustomerName`, `CustomerDescription`, `IsActive` | `CustomerId`=IdCustomer (نام قدیمی حفظ شد)، `CustomerName`=Fdesc، `CustomerDescription`=Ldesc، `IsActive`=Active. |
| `vw_Products` | `ProductId`, `ProductName`, `ProductDescription`, `MouldCode`, `ClicheCode`, `IsActive`, `ItemGroup`, `PrintCartNo`, `DesignPackageNo`, `MapNo` | `ProductId`=IdItemNo، `ProductName`=Fdesc، `MouldCode`=OrderDot (نام قدیمی حفظ شد)؛ `PrintCartNo`=Teknical، `DesignPackageNo`=Subject10، `MapNo`=AvrageIssu. |
| `vw_PrintCards` | `IdPrint`, `UpColor`, `DownColor`, `Varnished`, `Lithography`, `QalebSazi`, `Gold`, `uv`, `Cellophane`, `FittingBox`, `Windowich`, `LocalUV`, `LocalVarnished`, `DiCut`, `OutstandingDiCut`, `UVPrint`, `silver` | ویوی جدید (در DB نبود)؛ `QalebSazi`=Mould، `Gold`=Inlay. |
| `vw_Models` | `IdModel`, `Fdesc` | ویوی جدید؛ `Fdesc` برای Color1..Color5 برگه کار و `IdModel` کلید JOIN است. |
| `vw_IngratTypes` | `IdIngrat`, `Geramaj` | ویوی جدید؛ `Geramaj`=LayerType و `IdIngrat` کلید اتصال. |
| `vw_IngratModels` | `IdIngratModel`, `Chapkhane` | ویوی جدید؛ اتصال با `WindowPatchCount` و نام نهایی `Chapkhane`. |
| `vw_CardBoardTypes` | `IdCardBoardType`, `MoghvaMasrafi` | ویوی جدید؛ اتصال با `CardBoardType` و نام نهایی `MoghvaMasrafi`. |
| `vw_OrderItemSubject1` | `IdSubject1`, `MoghvaBrand` | ویوی جدید؛ `MoghvaBrand`=Fdesc (برگه کار)؛ `Fdesc` فقط یک بار آمده است. |
| `vw_OrderItemSubject2` | `IdSubject2`, `PackageType` | ویوی جدید؛ `PackageType` نام نهایی برگه کار است. |
| `vw_Orders` | `OrderYear`, `CompanyId`, `DocumentType`, `OrderNo`, `CustomerId`, `SectionId`, `IssueDate`, `DocumentDate`, `Store`, `AdersIssu`, `Organ`, `OrganNo`, `BillNo`, `VendorSite`, `MaterialNo` | ستون‌های قدیمی حفظ شدند (OrderNo=DocNumber، CustomerId=Customer، SectionId=Section، IssueDate=IssuDate)؛ `Store`، `AdersIssu`، `Organ`، `OrganNo`، `BillNo`، `VendorSite` (WeightOff) و `MaterialNo` (TimeIn) اضافه شدند. |
| `vw_OrderItems` | `OrderYear`, `CompanyId`, `DocumentType`, `OrderNo`, `OrderRow`, `ProductId`, `CustomerId`, `SectionId`, `Quantity`, `AdaptedQuantity`, `OrderReferenceNo`, `Store`, `DocDate`, `RqstNo`, `UnitPrice`, `Subject1`, `Subject2` | ستون‌های قدیمی حفظ شدند. `OrderNo`=DocNumber و `OrderReferenceNo`=SaleDetail.OrderNo؛ `RqstNo`=شماره قرارداد داشبورد، `UnitPrice` برای `ReturnOrderItemList`/`frmMTW1`. |
| `vw_OrderItemSpecs` | ۳۰ ستون | جزئیات پایین. |
| `vw_OrderAdaptations` | `SaleYear`, `SectionId`, `OrderNo`, `RqstRow`, `ItemNo`, `AdaptQty` | ویوی جدید؛ فیلتر `DocType=63`, `SaleYear>=1400`, `Store IN (6,7)`؛ بدون فیلتر بخش (`SectionId` خروجی است و برنامهٔ افست با `Section=2` فیلتر می‌کند). |
| `vw_Inventory` | ۱۳ ستون | جزئیات پایین. |

## Integration (`IntegrationDB/02_Integration/` — ۱۷ فایل ویو + ۲ فایل Stored Procedure)

- ۱۴ mirror هم‌ستون با ویوهای `Tadvin` بالا (همان ستون‌های قدیمی بدون تکرار).
- ۳ mirror بدون تغییر: `vw_ERP_Users`, `vw_ERP_Labels`, `vw_ERP_JointTypes`.
- ۲ رابط نوشتن: `Sp_ERP_SaveOrderPlanRequest` و `Sp_ERP_RemoveOrderPlanRequest` که فقط SPهای لایهٔ `Tadvin` را صدا می‌زنند.

## Stored Procedureهای نوشتن در TFMIS (لایه‌بندی IntegrationDB)

طبق قاعدهٔ «عدم دسترسی مستقیم به TFMIS»، نوشتن/حذف در جداول تدوین فقط داخل `IntegrationDB` انجام می‌شود و اسکریپت‌های `OffsetPlaning` فقط رابط `Integration.Sp_ERP_*` را صدا می‌زنند:

| فایل | شیء | کار |
| --- | --- | --- |
| `01_Tadvin/Sp_SaveOrderPlanRequest.sql` | `Tadvin.Sp_SaveOrderPlanRequest(@SaleYear, @Section, @DocNumber, @ReceiveDate, @UserCode = N'6210')` | حذف رکوردهای قبلی همان سفارش و درج سربرگ/جزئیات در `TFMIS.dbo.PlanRqstHeder` و `TFMIS.dbo.PlanRqstDetail` بر اساس ردیف‌های سفارش از `Tadvin.vw_Orders`/`Tadvin.vw_OrderItems`؛ در صورت نبود ردیف `RAISERROR` می‌دهد تا ترنزکشن فراخوان برگردد. |
| `01_Tadvin/Sp_RemoveOrderPlanRequest.sql` | `Tadvin.Sp_RemoveOrderPlanRequest(@SaleYear, @Section, @DocNumber, @Stores = NULL)` | حذف رکوردهای همان سفارش از `TFMIS.dbo.PlanRqstDetail` و `TFMIS.dbo.PlanRqstHeder`؛ اگر `@Stores` خالی باشد انبارها را از `Tadvin.vw_Orders` می‌خواند. |
| `02_Integration/Sp_ERP_SaveOrderPlanRequest.sql` | `Integration.Sp_ERP_SaveOrderPlanRequest(...)` | رابط مصرفی برنامه‌ها؛ فقط `Tadvin.Sp_SaveOrderPlanRequest` را صدا می‌زند. |
| `02_Integration/Sp_ERP_RemoveOrderPlanRequest.sql` | `Integration.Sp_ERP_RemoveOrderPlanRequest(...)` | رابط مصرفی برنامه‌ها؛ فقط `Tadvin.Sp_RemoveOrderPlanRequest` را صدا می‌زند. |

- این چهار SP در تراکنش فراخوان (`Sp_ReceiveOrder`/`Sp_RemoveOrderReceive`) اجرا می‌شوند و با `XACT_ABORT ON` خطای آن‌ها باعث برگشت کل تراکنش می‌شود.
- به‌دلیل دسترسی بین‌دیتابیسی به `TFMIS`، کاربر اتصال برنامه (یا کاربر اجراکننده در تست) باید روی `TFMIS.dbo.PlanRqstHeder` و `TFMIS.dbo.PlanRqstDetail` دسترسی نوشتن داشته باشد، مگر ownership chaining بین `IntegrationDB` و `TFMIS` فعال باشد.
- فایل‌های دارای متن فارسی باید با `sqlcmd -f 65001` اجرا شوند.
- **وضعیت اعتبارسنجی**: این چهار SP جدید هنوز روی سرور اجرا/اعتبارسنجی نشده‌اند؛ فقط ویوهای قبلی در ترنزکشن `ROLLBACK` اعتبارسنجی شده بودند.

## جزئیات `vw_OrderItemSpecs` (۳۰ ستون)

- ستون‌های قدیمی حفظ‌شده: `OrderYear`, `CompanyId`, `DocumentType`, `OrderNo`, `OrderRow`, `MouldNo`, `WidthSheet`, `LengthSheet`, `SurfaceSheet`, `JointTypeId`.
- اتصال‌ها و مقادیر جدید: `IdPrint`، `IngratType`، `WindowPatchCount`، `CardBoardType`، `Color1`..`Color5` (کد مدل رنگ برای JOIN با `vw_Models`)، `ColorQty` (محاسبه از Color1..Color6)، `BargQty` (Height), `BottomDoorSize`, `HeightLineSize`, `Edgesheet`, `ingratFact`, `NesbatBoresh` (ColorPrice), `TirajMachine` (SurfaceType), `MouldNoMakus` (Vent), `PackageQty`, `PaletQty`.
- `MouldNo` نوع `DECIMAL(18,4)` دارد (قبلاً `INT` بود) چون مصرف‌کنندگان افست مقدار اعشاری می‌خوانند.

## جزئیات `vw_Inventory` (۱۳ ستون)

- ستون‌های قدیمی حفظ‌شده (نام‌های مصرفی افست): `InventoryYear`, `CompanyId`, `StoreId`, `DocumentType`, `DocumentNo`, `DocumentRow`, `DocumentDate`, `OrderNo`, `ProductId`, `Quantity`.
- ستون‌های جدید: `DocFdesc`, `FormType`, `RqstNo`.
- `DocFdesc` نام نهایی ستون نوع سند در داشبورد/گرید ردیابی است.

## اعتبارسنجی

- همهٔ ۱۴ اسکریپت ویوی `Tadvin` و ۱۷ اسکریپت ویوی `Integration` در یک ترنزکشن `ROLLBACK` روی `IntegrationDB` اجرا شدند (exit 0).
- مقایسهٔ ستون‌های ویوهای موجود در DB با ویوهای جدید انجام شد: هیچ‌کدام از ۱۴۴ ستون قدیمی حذف نشده‌اند و هیچ ستون منبعی دو بار نیامده است (۲۹۲ ستون در مجموع ۳۲ ویو).
- چهار SP نوشتن در تدوین (`Sp_SaveOrderPlanRequest`/`Sp_RemoveOrderPlanRequest` در `Tadvin` و `Sp_ERP_SaveOrderPlanRequest`/`Sp_ERP_RemoveOrderPlanRequest` در `Integration`) نوشته شده‌اند ولی هنوز اجرا/اعتبارسنجی نشده‌اند.
- اسکریپت‌ها به‌صورت خودکار روی سرور اجرا نشده‌اند؛ کاربر باید فایل‌ها را دستی اجرا کند.

## محدودیت‌ها

- اعتبارسنجی نحوی/ستونی در ترنزکشن برگشتی انجام شد؛ اعتبارسنجی داده‌ای و تست کوئری‌های عملیاتی پس از اجرای دستی روی سرور انجام می‌شود.
- ویوهای قدیمی `TFV_Offset_*`، توابع و استورهای `MISTEST` هنوز منتقل نشده‌اند.
