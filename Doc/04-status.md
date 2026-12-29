# وضعیت پروژه

آخرین به‌روزرسانی: ۱۴۰۵/۱۰/۰۸ (2026-12-29)

## انجام‌شده

- ساختار هدف و پوشه‌های `Doc`، `DotNet`، `Html`، `IntegrationDB` ایجاد شد.
- ویوهای `IntegrationDB` بازبینی نهایی شدند: ۱۴ ویوی `Tadvin` (فایل در `01_Tadvin`) و ۱۷ mirror در `Integration`، به‌علاوهٔ ۳ ویوی قدیمی بدون تغییر (`Users`, `Labels`, `JointTypes`). فقط ستون‌هایی ماندند که در افست WinForms با `Section = 2` مصرف واقعی دارند و نام ستون‌ها به نام‌های نهایی WinForms/گزارش/شرط تغییر کرد.
- در بازبینی نهایی، ویوهای بی‌مصرف `ItemGroups`، `PrintClasses` و `Processes` (Tadvin و Integration) حذف شدند؛ `CardBoardTypes`/`vw_ERP_CardBoardTypes` برای `MoghvaMasrafi` برگه کار اضافه شد؛ `vw_IngratTypes` (`IdIngrat`, `Geramaj`)، `vw_IngratModels` (`IdIngratModel`, `Chapkhane`) و `vw_OrderAdaptations` (۵ ستون) اصلاح شدند. جزئیات در `Doc/07-integration-views.md`.
- ویوهایی که از قبل در DB بودند هیچ ستونی از دست ندادند: ستون‌های قدیمی (مثل `CustomerId`, `InventoryYear`, `ProductId`, `OrderYear`, `SurfaceSheet`) با همان نام و منبع ماندند و فقط داده‌های جدید (که هنوز در ویو نبودند) اضافه شد؛ ستون تکراری با نام دوم اضافه نشد. `vw_OrderItemSpecs` ۳۰ ستون، `vw_Inventory` ۱۳ ستون، `vw_OrderItems` ۱۷ ستون، `vw_Orders` ۱۵ ستون، `vw_Products` ۱۰ ستون و `vw_Customers` ۴ ستون دارد. همهٔ ۱۴۴ ستون قدیمی حفظ شدند (۲۹۲ ستون در ۳۲ ویو).
- اسکریپت‌های `OffsetPlaning` (۵۱ جدول افست + ۳ جدول احراز هویت) و اسکریپت ثبت کلاینت Auth نوشته شد.
- اعتبارسنجی SQL روی سرور تست در ترنزکشن `ROLLBACK` انجام شد و بدون خطا بود:
  - ایجاد همهٔ ویوهای `Tadvin` و `Integration` + `SELECT TOP 0` از همهٔ ۱۷ ویوی `Integration` (exit 0)؛
  - ایجاد ۵۱ جدول اسکیما + ۳ جدول احراز هویت در `OffsetPlaning`.
- لایه‌های Domain/Application/Infrastructure و ثبت DI با Dapper و MediatR پیاده‌سازی شد.
- احراز هویت OIDC با کوکی `app.offsetplaning`، کنترل کاربر محلی و `app_access=offsetplaning` پیاده‌سازی شد.
- سیستم کنترل دسترسی از پروژه جانمایی منتقل شد: جداول `Admin`/`Role`/`ActionType`/`Action`/`RoleAction`، Stored Procedureهای `Sp_GetAllowRoleAction`/`SP_RoleActions`/`Sp_GetErpUser`، صفحات `/Admin/List`، `/Admin/{AdminId}`، `/Admin/Profile` و `/Role/List` (مدیریت کاربران و مجوز نقش‌ها)، و `PageAuthorizedComponentBase`/`SectionRoleWrapper` بر پایهٔ `RoleAction`. دادهٔ اولیهٔ درخواستی هم در `03_AuthTables.sql` قرار گرفت: `ActionType` کامل، نقش‌های `Expert-IT` و `Officer-IT`، کاربر `AdminId = 7104`، ردیف‌های `Action` و `RoleAction` نقش `Officer-IT` (به‌علاوه دسترسی صفحات فعلی افست برای همین نقش).
- تمپلیت `Html/Admin` در `wwwroot/admin/assets` کپی شد؛ چیدمان (سایدبار دستی، نوار بالا، حالت روشن/تاریک، منوی کاربر، خروج)، داشبورد، پروفایل و صفحات پایه با تمپلیت ساخته شدند.
- صفحات `Login`، `Logout`، `AccessDenied` و `_LoginLayout` ساخته شد.
- صفحهٔ `Html/Admin/login-sso.html` به تمپلیت اضافه شد.
- صفحهٔ `/Orders` تکمیل شد: لیست سفارش‌ها با `Sp_OrderList` (صفحه‌بندی/مرتب‌سازی/فیلتر ستونی سمت سرور، KPI برگ روز جاری، راهنمای رنگ وضعیت و رنگ‌بندی ردیف‌ها بر اساس `Approved`/`MTOed`/`SCHed`/`CloseValue`)، برگه کار سفارشنامه و منوی عملیات ردیف. هدر جدول و ردیف فیلتر ستونی همیشه نمایش داده می‌شوند؛ هنگام بارگذاری یا خالی‌بودن نتیجه (مثلاً بعد از تغییر بازهٔ زمانی) پیام در `tbody` با `colspan="19"` نمایش داده می‌شود و فیلترها قابل ویرایش می‌مانند.
- قابلیت «دریافت سفارش» و «حذف دریافت» در `/Orders` پیاده‌سازی شد: اسکریپت `IntegrationDB/03_OffsetPlaning/07_OrderReceive_Procedure.sql` (`Sp_OrderReceiveInfo`/`Sp_ReceiveOrder`/`Sp_RemoveOrderReceive`)، DTOها، متدهای ریپازیتوری Dapper، کوئری/کامندهای MediatR، و مودال دریافت (خلاصهٔ سفارش بدون انبار و تاریخ دریافت، جدول انتخاب ردیف‌ها با ستون‌های مونتاژ/تعداد تعدیل/تلورانس تولید، تیک پیش‌فرض محصولات و نمایش مراحل تکنولوژی ساخت ساخته‌شده؛ تاریخ دریافت پیش‌فرض امروز و بدون نمایش در UI) و مودال تأیید حذف دریافت؛ حذف برای سفارش‌های برنامه‌ریزی‌شده غیرفعال است. پس از هر رندر صفحه، `offsetApp.refreshIcons()` برای آیکون‌های پویا صدا زده می‌شود.
- رفع باگ بسته‌شدن/بازنشدن مودال‌های Blazor: `DialogModal` و `DeleteModal` اکنون `data-blazor-modal`/`data-modal-close` دارند تا کلیک پس‌زمینه و Escape به‌جای حذف مستقیم کلاس `open` توسط JS، به دکمهٔ بستن Blazor هدایت شود؛ `DialogModal` رویداد `OnClose` هم دارد تا صفحه وضعیت خود را پاک کند (در `/Orders` با `ResetReceiveState`).
- نوشتن/حذف در `TFMIS.dbo.PlanRqstHeder`/`PlanRqstDetail` از `03_OffsetPlaning/07_OrderReceive_Procedure.sql` حذف و به لایه‌بندی `IntegrationDB` منتقل شد: `01_Tadvin/Sp_SaveOrderPlanRequest.sql` و `01_Tadvin/Sp_RemoveOrderPlanRequest.sql` (دسترسی مستقیم به TFMIS فقط در لایهٔ `Tadvin`) و رابط‌های `02_Integration/Sp_ERP_SaveOrderPlanRequest.sql` و `02_Integration/Sp_ERP_RemoveOrderPlanRequest.sql`؛ `Sp_OrderReceiveInfo` فقط از ویوهای `Integration.vw_ERP_*` می‌خواند و `Sp_ReceiveOrder`/`Sp_RemoveOrderReceive` فقط `Integration.Sp_ERP_*` را صدا می‌زنند (قاعدهٔ ۵ `Doc/03-rules.md` به‌روزرسانی شد).
- تمپلیت `Html/Admin/orders.html` با نمونهٔ مودال‌های دریافت سفارش (بدون انبار/فی/تاریخ دریافت و با ستون‌های مونتاژ/تعداد تعدیل/تلورانس تولید) و نتیجهٔ موفق و منوی دریافت/حذف دریافت به‌روزرسانی شد (بدون کلاس CSS جدید؛ `admin.css` در تمپلیت و `wwwroot` همگام است).
- بیلد `dotnet build OffsetPlaning2027.slnx` بدون خطا موفق است (چند هشدار nullable/CS0108 از کدهای قبلی صفحات Admin و `ResultDto` باقی است؛ فایل‌های جدید دریافت سفارش هشداری ندارند).
- اجرای کوتاه برنامه در Development تأیید شد: Kestrel روی `https://172.20.25.26:7240` بالا آمد، `/` به `/Login` هدایت شد، `/AccessDenied` و فایل‌های `admin/assets` با کد ۲۰۰ سرو شدند.

## در انتظار / انجام‌نشده

- اجرای دستی اسکریپت‌های `IntegrationDB` توسط کاربر روی سرور (ویوها، جداول، داده، احراز هویت، ثبت کلاینت). تا اجرا نشدن آن‌ها، صفحات وابسته به دیتابیس در runtime قابل تست نیستند.
- تست ورود end-to-end: سرور Auth در زمان توسعه در دسترس نبود (`https://172.20.25.26:7237` پاسخ نداد) و `/Login` به‌دلیل خطای discovery کد ۵۰۰ داد؛ ورود واقعی مشاهده نشده است.
- پیاده‌سازی صفحات عملیاتی: سفارش‌ها، تکنولوژی ساخت، برنامه‌ریزی، ثبت عملکرد، قالب و ابزار و گزارش‌ها (فعلاً `UnderConstructionPage`). مدیریت کاربران و نقش‌ها پیاده‌سازی شد (`/Admin/List`, `/Admin/{AdminId}`, `/Admin/Profile`, `/Role/List`).
- اجرای دستی نسخهٔ به‌روزشدهٔ `IntegrationDB/03_OffsetPlaning/07_OrderReceive_Procedure.sql` روی سرور با `sqlcmd -f 65001` (افزودن `MouldNo` محاسبه‌شده/`AdaptQty`/`AllowTolerance`/`ToleranceQty` به `Sp_OrderReceiveInfo` و حذف `UnitPrice` از خروجی) و سپس تست runtime دریافت/حذف دریافت سفارش، ستون‌های جدید مودال و بازشدن مجدد مودال پس از انصراف/بستن.
- اتصال داشبورد به آمار واقعی.
- انتقال/بازنویسی ویوهای قدیمی `TFV_Offset_*`، توابع و استورهای `MISTEST` (در حال حاضر منتقل نشده‌اند).
- اجرای دستی اسکریپت به‌روزشدهٔ `03_AuthTables.sql` برای ساخت جداول کنترل دسترسی جدید در `OffsetPlaning` (اعتبارسنجی در ترنزکشن ROLLBACK انجام شد).
- مشاهدهٔ بصری صفحات در مرورگر (فقط پاسخ HTTP و محتوای پایه بررسی شد).

## محدودیت‌های تأیید

- `02_OffsetTables_Data.sql` اجرا/اعتبارسنجی کامل نشد چون کپی حجم بالا (میلیون‌ها ردیف) در ترنزکشن برگشتی سنگین است؛ ساختار آن با الگوی INSERT ... SELECT تولید شده است.
- خطاهای runtime مربوط به نبود ویو/جدول تا اجرای دستی اسکریپت‌ها ممکن است دیده شوند.
- فقط HTTPS روی `172.20.25.26:7240` در Development گوش می‌دهد؛ آدرس `http://localhost:5200` (که به‌عنوان Redirect URI ثبت شده) فعلاً listener ندارد.
