# معماری

## نمای کلی

برنامه یک وب‌اپ Blazor Web App (رندر تعاملی Server) با الگوی لایه‌ای است:

```
Web (Blazor + Razor Pages)
  -> Application (MediatR: Query/Handler)
    -> Domain (موجودیت‌ها و اینترفیس ریپازیتوری)
  -> Infrastructure (Dapper + SqlClient پیاده‌سازی ریپازیتوری‌ها)
  -> Dto / Services (قراردادها و سرویس‌های کمکی)
```

- **Domain**: موجودیت‌های محلی برنامه و اینترفیس ریپازیتوری‌ها.
- **Application**: Query/Command و Handler با MediatR. هیچ وابستگی به زیرساخت ندارد.
- **Infrastructure**: اتصال به دیتابیس با Dapper و `Microsoft.Data.SqlClient`، و ثبت سرویس‌ها در `AddOffsetPlaningServices`.
- **Web**: Blazor Components برای صفحات، Razor Pages برای ورود/خروج/عدم دسترسی، تنظیمات OIDC.
- **Dto**: مدل‌های انتقال داده و `ResultDto`.
- **Services**: رزرو برای سرویس‌های دامنه/کاربردی آینده.

## جریان یک درخواست

1. کاربر وارد `/Login` می‌شود؛ Razor Page صفحه را به `Challenge` روی طرح `OpenIdConnect` هدایت می‌کند.
2. سرور هویت کاربر را احراز و به `/signin-oidc` برمی‌گرداند.
3. در رویداد `OnTokenValidated`:
   - claim `preferred_username` خوانده می‌شود؛
   - کاربر در `OffsetPlaning.dbo.Admin` با همان `Username` بررسی می‌شود (وجود و `Active`)؛
   - claimهای `app_access` بررسی می‌شوند و باید `offsetplaning` را داشته باشند؛
   - Principal جدید با `ClaimTypes.Role = Admin.RoleId` ساخته می‌شود.
4. کوکی `app.offsetplaning` صادر می‌شود.
5. صفحات Blazor از `PageAuthorizedComponentBase` ارث می‌برند و با `GetAllowRoleActionQuery` وجود `(RoleId, ActionId)` در `RoleAction` را با Stored Procedure `Sp_GetAllowRoleAction` کنترل می‌کنند.

## اتصال به داده‌های ERP

برنامه هرگز مستقیماً از `TFMIS` کوئری نمی‌گیرد. تمام اطلاعات سفارش، مشتری، کالا، مشخصات فنی، موجودی و کاربران از طریق ویوهای استاندارد `Integration.vw_ERP_*` در دیتابیس `IntegrationDB` خوانده می‌شود. لایهٔ `Tadvin.vw_*` جزئیات ساختار TFMIS را پنهان می‌کند تا تغییر ERP آینده (مثلاً راهکاران) فقط در `IntegrationDB` انجام شود.

جداول محلی و عملیاتی افست در دیتابیس `OffsetPlaning` قرار دارند. جداول کنترل دسترسی محلی (`Admin`، `Role`، `ActionType`، `Action`، `RoleAction`) هم در همین دیتابیس‌اند (همان سیستم پروژه جانمایی).

## نکات پیاده‌سازی

- `Program.cs` در محیط Development روی `172.20.25.26:7240` با HTTPS گوش می‌دهد و discovery مربوط به OIDC را در استارتاپ با `HttpClient` و پذیرش گواهی self-signed می‌گیرد؛ در صورت خطا برنامه بالا می‌آید و handler خودش دوباره تلاش می‌کند.
- `LaxOidcProtocolValidator` برای سازگاری با سرور هویت داخلی، بخشی از کنترل‌های سخت‌گیرانهٔ nonce/state/sub را غیرفعال می‌کند.
- منوی کنار و نوار بالا با کلاس‌های تمپلیت `Html/Admin` ساخته شده‌اند و `admin.js` وقتی `#sidebar` دستی وجود دارد پوستهٔ خودکار نمی‌سازد.
- آیکون‌های Lucide بعد از رندر Blazor با `window.offsetApp.refreshIcons()` در `wwwroot/js/app-init.js` دوباره ساخته می‌شوند.
