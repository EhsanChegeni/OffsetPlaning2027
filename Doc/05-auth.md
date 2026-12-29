# هویت‌سنجی و دسترسی

## سرور هویت

- پروژهٔ Auth: `E:\Ehsan\Test\EhsanBit2027`
- آدرس تست: `https://172.20.25.26:7237`
- پروتکل: OpenID Connect، Authorization Code + PKCE
- کلاینت: `ClientId = offsetplaning`، `AppCode = offsetplaning`
- Redirect URIها:
  - `http://localhost:5200/signin-oidc`
  - `https://172.20.25.26:7240/signin-oidc`
- PostLogout URI: `https://172.20.25.26:7240/`
- Secret کلاینت در `appsettings.json` بخش `Oidc:ClientSecret` و در `IntegrationDB/04_Auth/Register_Client.sql` (فقط هش SHA-256 در دیتابیس) نگهداری می‌شود.

## ثبت کلاینت

فایل `IntegrationDB/04_Auth/Register_Client.sql` روی دیتابیس `AsanSoftAuth` اجرا شود. این اسکریپت کلاینت `offsetplaning` را ایجاد/به‌روزرسانی می‌کند و دسترسی `offsetplaning` را برای کاربران تست `e.babaei` و `fanni` (در صورت وجود) در `UserAppAccesses` اضافه می‌کند.

## تنظیمات برنامه

`appsettings.json` بخش `Oidc`:

```json
{
  "Authority": "https://172.20.25.26:7237",
  "ClientId": "offsetplaning",
  "ClientSecret": "<secret>",
  "AppCode": "offsetplaning",
  "RequireHttpsMetadata": false,
  "PostLogoutRedirectUri": "https://172.20.25.26:7240/"
}
```

- `RequireHttpsMetadata=false` برای گواهی self-signed محیط تست است.
- `ExternalApps` برای لینک به سامانهٔ جامع در منوی کاربر استفاده می‌شود.

## جریان ورود در کد

- `Pages/Login.cshtml.cs`: اگر کاربر وارد شده باشد به `/`، در غیر این صورت `Challenge` به طرح `OpenIdConnect` با `RedirectUri="/"`.
- `Program.cs`:
  - discovery در استارتاپ با `HttpClient` و `DangerousAcceptAnyServerCertificateValidator`؛ در صورت شکست فقط لاگ می‌شود.
  - `OnTokenValidated`: استخراج `preferred_username`، بررسی `IAdminRepository.GetByUsername` (جدول `dbo.Admin`)، بررسی `Active`، بررسی claim `app_access` برای `AppCode`، سپس ساخت Principal با role محلی (`Admin.RoleId`).
  - شکست در `OnRemoteFailure` به `/AccessDenied` هدایت می‌شود.
  - کوکی `app.offsetplaning`، `LoginPath=/Login`، `AccessDeniedPath=/AccessDenied`.
- `Pages/Logout.cshtml.cs`: خروج از کوکی و `SignOut` از OIDC با PostLogout URI.
- `Pages/AccessDenied.cshtml`: صفحهٔ ۴۰۳ با ظاهر تمپلیت.

## سیستم کنترل دسترسی (همان پروژه جانمایی)

جداول محلی در دیتابیس `OffsetPlaning`:

| جدول | نقش |
| --- | --- |
| `dbo.Admin` | کاربران برنامه (`AdminId` = شمارهٔ پرسنلی، `Username` = نام کاربری AD، `RoleId`، `Active`) |
| `dbo.Role` | نقش‌ها (`RoleId`، `Description`، `Active`) |
| `dbo.ActionType` | انواع دسترسی: `1` صفحه، `2` دکمه، `3` بخش، `4` منو |
| `dbo.Action` | دسترسی‌ها (`ActionId` = مسیر صفحه یا شناسهٔ بخش/منو/دکمه، `ActionTypeId`، `Name`، `Link`، `Active`) |
| `dbo.RoleAction` | دسترسی‌های هر نقش (`RoleId`، `ActionId`) |

Stored Procedureها: `Sp_GetAllowRoleAction` (بررسی مجوز نقش/دسترسی)، `SP_RoleActions` (همهٔ دسترسی‌ها با وضعیت انتخاب برای یک نقش)، `Sp_GetErpUser` (اطلاعات پرسنلی از `IntegrationDB.Integration.vw_ERP_Users`).

اسکریپت ساخت جداول، Stored Procedureها و دادهٔ اولیه: `IntegrationDB/03_OffsetPlaning/03_AuthTables.sql`. دادهٔ اولیه (کپی از جانمایی): `ActionType` کامل (۴ ردیف)، نقش‌های `Expert-IT` و `Officer-IT`، کاربر `AdminId = 7104` (`e.babaei` با نقش `Officer-IT`)، همهٔ ردیف‌های `Action` مورد استفاده، ردیف‌های `RoleAction` نقش `Officer-IT`، به‌علاوه دسترسی صفحات فعلی افست برای همین نقش.

## کنترل دسترسی صفحات

کلاس پایه `Components/Shared/PageAuthorizedComponentBase.cs`:

1. اگر احراز هویت برقرار نباشد -> `/Login`.
2. نقش کاربر از claim `ClaimTypes.Role` خوانده می‌شود.
3. `GetAllowRoleActionQuery(roleId, PageUrl)` با Stored Procedure `Sp_GetAllowRoleAction` بررسی می‌کند ردیف `(RoleId, ActionId)` در `dbo.RoleAction` وجود داشته باشد و `Action` و `Role` فعال باشند.
4. در غیر این صورت -> `/AccessDenied`.

هر صفحهٔ جدید باید از این کلاس ارث ببرد و `PageUrl` را با مسیر `@page` یکسان برگرداند. برای دسترسی نقش‌ها، ردیف‌های `Action` و `RoleAction` را اضافه کنید (یا از صفحهٔ «نقش ها» در `/Role/List` استفاده کنید).

نمایش/پنهان منوها با کامپوننت `SectionRoleWrapper` و `SectionId` برابر `ActionId` (مسیر صفحه یا شناسهٔ منو) انجام می‌شود.

## صفحات مدیریت دسترسی

- `/Admin/List` (`Components/Pages/Admin/Index.razor`): لیست/جستجوی کاربران و افزودن کاربر با شمارهٔ پرسنلی از `Sp_GetErpUser`.
- `/Admin/{AdminId}` (`Components/Pages/Admin/Detail.razor`): ویرایش نقش و وضعیت کاربر.
- `/Admin/Profile` (`Components/Pages/Admin/Profile.razor`): پروفایل کاربر واردشده.
- `/Role/List` (`Components/Pages/Admin/Role.razor`): مدیریت نقش‌ها و انتخاب دسترسی‌های هر نقش.

## عیب‌یابی

- ورود به `/AccessDenied` می‌رود: کاربر در `dbo.Admin` نیست/غیرفعال است، یا دسترسی `offsetplaning` در Auth (UserAppAccesses) ندارد، یا کاربر Auth با نام AD متفاوتی وارد شده است، یا برای نقش او ردیف `Action`/`RoleAction` صفحهٔ مقصد ثبت نشده است.
- خطای discovery: دسترسی شبکه به `https://172.20.25.26:7237` و روشن بودن Auth را بررسی کنید.
- عدم تطابق Redirect URI: مقدار ثبت‌شده در کلاینت باید دقیقاً با آدرس مرورگر شروع ورود یکسان باشد.
