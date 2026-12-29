# مستندات برنامه‌ریزی و تولید افست (نسخهٔ وب)

این پوشه راهنمای عامل‌های هوش مصنوعی و توسعه‌دهندگان است. پیش از هر تغییر، فایل‌های مرتبط را بخوانید.

## فهرست فایل‌ها

| فایل | موضوع |
| --- | --- |
| [01-architecture.md](01-architecture.md) | معماری کلی، لایه‌ها و جریان احراز هویت |
| [02-structure.md](02-structure.md) | ساختار پوشه‌ها و پروژه‌ها |
| [03-rules.md](03-rules.md) | قوانین اجباری توسعه |
| [04-status.md](04-status.md) | وضعیت فعلی پروژه و کارهای باقی‌مانده |
| [05-auth.md](05-auth.md) | هویت‌سنجی OpenID و دسترسی‌ها |
| [06-data-model.md](06-data-model.md) | دیتابیس OffsetPlaning و جداول آن |
| [07-integration-views.md](07-integration-views.md) | ویوهای IntegrationDB |
| [08-template.md](08-template.md) | قرارداد استفاده از تمپلیت سایت |
| [09-legacy-migration.md](09-legacy-migration.md) | مهاجرت از نسخهٔ ویندوز فرم |
| [10-operations.md](10-operations.md) | اجرا، بیلد و استقرار |
| [11-open-questions.md](11-open-questions.md) | تصمیم‌ها و ابهام‌های باز |

## اطلاعات سریع

- ریشهٔ پروژه: `F:\AzureDevops2025\WebCollection\OffsetPlaning2027`
- فریم‌ورک: .NET 10 (SDK نصب‌شده: 11.0.101)
- سرور تست دیتابیس: `172.20.20.12`؛ دیتابیس‌ها: `OffsetPlaning`، `IntegrationDB`، `MISTEST`، `TFMIS`، `AsanSoftAuth`
- سرور هویت: `https://172.20.25.26:7237` (پروژهٔ `E:\Ehsan\Test\EhsanBit2027`)
- رانتایم وب: `https://172.20.25.26:7240` و `http://localhost:5200`
- پروژهٔ مرجع معماری و OIDC: `F:\AzureDevops2025\PlacementStore`
- پروژهٔ قدیمی: `F:\AzureDevops2025\WindowsCollection\OffsetPlanning`
