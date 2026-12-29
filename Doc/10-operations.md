# اجرا و عملیات

## پیش‌نیازها

- .NET SDK (روی این سیستم 11.0.101 نصب است؛ هدف net10.0 است)
- SQL Server روی `172.20.20.12` با دسترسی کاربر `EhsanLogin`
- سرور هویت `EhsanBit2027` روی `https://172.20.25.26:7237` (برای ورود واقعی)
- `sqlcmd` در مسیر: `C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\170\Tools\Binn\sqlcmd.exe`

## بیلد

```bash
cd F:/AzureDevops2025/WebCollection/OffsetPlaning2027/DotNet/OffsetPlaning2027
dotnet build OffsetPlaning2027.slnx
```

## اجرا

```bash
cd F:/AzureDevops2025/WebCollection/OffsetPlaning2027/DotNet/OffsetPlaning2027/OffsetPlaning
dotnet run --launch-profile http-Development
```

- در محیط Development، `Program.cs` با `ConfigureKestrel` روی `https://172.20.25.26:7240` با HTTPS گوش می‌دهد و آدرس پروفایل `launchSettings.json` (`http://localhost:5200`) را override می‌کند (در لاگ Kestrel هشدار Overriding address دیده می‌شود). پس آدرس فعال مرورگر `https://172.20.25.26:7240` است.
- Redirect URI ثبت‌شده برای دو آدرس است: `https://172.20.25.26:7240/signin-oidc` (فعال) و `http://localhost:5200/signin-oidc` (نیازمند listener جدا؛ در حالت فعلی فعال نیست).
- اگر می‌خواهید برنامه روی `http://localhost:5200` هم در دسترس باشد، باید یک `options.ListenLocalhost(5200)` در `Program.cs` اضافه شود؛ پیش از آن بررسی کنید پورت 5200 در سرور هویت آزاد باشد.
- برای ورود واقعی، سرور Auth باید روشن و در دسترس باشد؛ در غیر این صورت `/Login` خطای discovery (کد ۵۰۰) می‌دهد.

## ترتیب اجرای اسکریپت‌های IntegrationDB (دستی)

1. روی دیتابیس `IntegrationDB`:
   - همهٔ فایل‌های `IntegrationDB/01_Tadvin/*.sql` (ابتدا ویوهای `Tadvin`)
   - سپس همهٔ فایل‌های `IntegrationDB/02_Integration/*.sql`
2. روی دیتابیس `OffsetPlaning` (خالی):
   - `IntegrationDB/03_OffsetPlaning/01_OffsetTables_Schema.sql`
   - `IntegrationDB/03_OffsetPlaning/02_OffsetTables_Data.sql` (کپی از `MISTEST`؛ یک‌بار و سنگین)
   - `IntegrationDB/03_OffsetPlaning/03_AuthTables.sql`
3. روی دیتابیس `AsanSoftAuth`:
   - `IntegrationDB/04_Auth/Register_Client.sql`

ترتیب مرحلهٔ ۳ مستقل از ۱ و ۲ است. راهنمای کوتاه در `IntegrationDB/README.md` هم آمده است.

### اعتبارسنجی بدون اجرای ماندگار

در این پروژه اسکریپت‌ها روی سرور تست به شکل زیر اعتبارسنجی شدند (بدون تغییر ماندگار):

- ویوها + `SELECT TOP 0` از آن‌ها در یک `BEGIN TRAN ... ROLLBACK` روی `IntegrationDB`.
- اسکیمای جداول + جداول کنترل دسترسی (`Admin`, `Role`, `ActionType`, `Action`, `RoleAction`) و Stored Procedureها در یک `BEGIN TRAN ... ROLLBACK` روی `OffsetPlaning` (اعتبارسنجی شامل تعداد ردیف‌ها و `Sp_GetAllowRoleAction`/`SP_RoleActions`/`Sp_GetErpUser`).

اسکریپت داده (`02_OffsetTables_Data.sql`) اجرای کامل و برگشتی نشد؛ حجم جداول بزرگ است و اجرای آن به کاربر سپرده شده است.

## تنظیمات برنامه

- `ConnectionStrings:DefaultConnection` در `appsettings.json` و `appsettings.Development.json` به `OffsetPlaning` روی `172.20.20.12` اشاره می‌کند.
- بخش `Oidc` در `appsettings.json` (Authority, ClientId, ClientSecret, AppCode, RequireHttpsMetadata, PostLogoutRedirectUri).
- `ExternalApps` لینک‌های منوی کاربر (سامانهٔ جامع آسان سافت).
- برای محیط عملیاتی، مقادیر `Oidc:Authority` و `PostLogoutRedirectUri` و Redirect URI کلاینت در Auth و رشتهٔ اتصال باید با سرور واقعی تنظیم شوند.

## عیب‌یابی سریع

- اگر صفحه‌ها خطای دیتابیس می‌دهند: اسکریپت‌های `IntegrationDB` اجرا نشده‌اند یا اتصال اشتباه است.
- اگر `/Login` خطای OIDC می‌دهد: دسترسی به Auth و درست بودن Redirect URI را بررسی کنید.
- اگر پس از ورود به `/AccessDenied` می‌روید: `Admin` و مجوز `Action`/`RoleAction` نقش و `app_access` را بخش `05-auth.md` ببینید.
- اگر آیکون‌ها یا dropdownها بعد از ناوبری کار نمی‌کنند: `offsetApp.refreshIcons` و بارگذاری `admin.js` را بررسی کنید.
