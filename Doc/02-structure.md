# ساختار پروژه

```
OffsetPlaning2027/
├─ Doc/                          مستندات عامل‌های هوش مصنوعی (فارسی)
├─ DotNet/
│  └─ OffsetPlaning2027/
│     ├─ OffsetPlaning2027.slnx
│     ├─ OffsetPlaning.Domain/           موجودیت‌ها و اینترفیس ریپازیتوری
│     │  ├─ Admin.cs, Role.cs, Action.cs, ActionType.cs, RoleAction.cs
│     │  └─ Interfaces/
│     │     ├─ IAdminRepository.cs
│     │     ├─ IRoleRepository.cs
│     │     └─ IRoleActionRepository.cs
│     ├─ OffsetPlaning.Application/      MediatR Query/Handler
│     │  └─ Services/
│     │     ├─ Admin/Queries و Commands
│     │     ├─ Role/Queries و Commands
│     │     └─ RoleAction/Queries و Commands
│     ├─ OffsetPlaning.Infrastructure/   Dapper و ریپازیتوری‌ها
│     │  ├─ Persistence/Dapper/DapperContext.cs
│     │  ├─ Helpers/PersianDateTime.cs
│     │  ├─ Repositories/AdminRepository.cs
│     │  ├─ Repositories/RoleRepository.cs
│     │  ├─ Repositories/RoleActionRepository.cs
│     │  └─ ServiceInjection.cs
│     ├─ OffsetPlaning.Dto/              Admin/Role/RoleAction، ResultDto، MessageDto، Setting
│     ├─ OffsetPlaning.Services/         رزرو سرویس‌های آینده
│     └─ OffsetPlaning/                  پروژهٔ وب
│        ├─ Program.cs                   OIDC، DI، رانتایم
│        ├─ appsettings.json
│        ├─ appsettings.Development.json
│        ├─ Components/
│        │  ├─ App.razor, Routes.razor, _Imports.razor
│        │  ├─ Layout/MainLayout.razor, SideMenu.razor, Navbar.razor
│        │  ├─ Shared/PageAuthorizedComponentBase.cs, UserRoleWrapper.razor, SectionRoleWrapper.razor, Alert.razor, SearchContent.razor, Pager.razor
│        │  ├─ Shared/Modal/DialogModal.razor, DeleteModal.razor
│        │  ├─ Shared/UnderConstructionPage.razor
│        │  └─ Pages/ (Home, Orders, Technology, Planning, Perform, Tools, Reports, Admin/Index, Admin/Detail, Admin/Profile, Admin/Role, NotFound, Error)
│        ├─ Pages/                       Razor Pages
│        │  ├─ Login.cshtml(.cs), Logout.cshtml(.cs), AccessDenied.cshtml(.cs)
│        │  └─ Shared/_LoginLayout.cshtml
│        └─ wwwroot/
│           ├─ admin/assets/             کپی assets تمپلیت Html/Admin
│           ├─ js/app-init.js
│           └─ app.css
├─ Html/Admin/                   تمپلیت سایت (مرجع ظاهر و کلاس‌ها)
│  └─ login-sso.html             صفحهٔ ورود SSO (اضافه‌شده به تمپلیت)
└─ IntegrationDB/
   ├─ README.md                  ترتیب اجرای اسکریپت‌ها
   ├─ 01_Tadvin/                 ویوهای منبع TFMIS (۱۴ فایل)
   ├─ 02_Integration/            ویوهای استاندارد ERP (۱۷ فایل)
   ├─ 03_OffsetPlaning/
   │  ├─ 01_OffsetTables_Schema.sql   DDL ۵۱ جدول افست
   │  ├─ 02_OffsetTables_Data.sql     کپی داده از MISTEST (یک‌بار)
   │  └─ 03_AuthTables.sql            Admin/Role/ActionType/Action/RoleAction + SPها + seed
   └─ 04_Auth/
      └─ Register_Client.sql     ثبت کلاینت offsetplaning در AsanSoftAuth
```

## قواعد نام‌گذاری

- مسیر صفحات Blazor: `/Orders`, `/Technology`, `/Planning`, `/Perform`, `/Tools`, `/Reports`, `/Admin/List`, `/Admin/{AdminId}`, `/Admin/Profile`, `/Role/List`.
- `ActionId` ثبت‌شده در `Action`/`RoleAction` باید دقیقاً با `@page` همان صفحه یکسان باشد.
- ویوهای منبع: `[Tadvin].[vw_*]`؛ ویوهای استاندارد: `[Integration].[vw_ERP_*]`.
- فضای نام .NET: `OffsetPlaning.*`.
- جدول‌های کنترل دسترسی محلی نام‌های سیستم جانمایی را دارند (`Admin`, `Role`, `ActionType`, `Action`, `RoleAction`)؛ سایر جداول نام اصلی نسخهٔ قدیمی را حفظ کرده‌اند.
