# قرارداد استفاده از تمپلیت سایت

تمپلیت مرجع در `Html/Admin` قرار دارد و شامل فایل‌های `index.html`, `table.html`, `forms.html`, `detail.html`, `report.html`, `profile.html`, `settings.html`, `components.html`, `login.html`, `login-sso.html`, `403.html`, `error.html` و پوشهٔ `assets` است.

## کپی به برنامه

- `Html/Admin/assets/css/admin.css` -> `DotNet/OffsetPlaning2027/OffsetPlaning/wwwroot/admin/assets/css/admin.css`
- `Html/Admin/assets/js/admin.js` -> `wwwroot/admin/assets/js/admin.js`
- `Html/Admin/assets/vendor/lucide/lucide.min.js` و فونت‌ها -> همان مسیر نسبی در `wwwroot/admin/assets`

مسیر ارجاع در `App.razor`:
- `/admin/assets/css/admin.css`
- `/admin/assets/vendor/lucide/lucide.min.js`
- `/admin/assets/js/admin.js`
- `/js/app-init.js`
- `/_framework/blazor.web.js`

## چه چیزهایی پیاده‌سازی شد

- **App shell**: `.app-shell`, `.app-main`, `main.page-content`
- **سایدبار دستی**: `aside#sidebar.sidebar-brand.scroll-sidebar` با `.sidebar-item`, `.sidebar-link`, `.nav-small-cap`, `.card-collapse`, `.items-list`, `.inner-link`؛ چون `#sidebar` وجود دارد، `admin.js` پوستهٔ خودکار نمی‌سازد.
- **نوار بالا**: `header.topbar` با `.topbar-search`, `.topbar-actions`, `.icon-btn`, `.dropdown`, `data-dropdown-toggle`, `data-dropdown-id`, `data-theme-toggle`, `.avatar`, `.dropdown-item`.
- **صفحات**: `.page-head`, `.breadcrumb-list`, `.card`, `.card-head`, `.table-wrap`, `.data-table`, `.badge`, `.btn`, `.alert`, `.dash-grid`, `.dash-card`, `.dash-thumb`, `.dash-body`, `.dash-title`, `.dash-value`, `.dash-sub`, `.empty-state`, `.empty-icon`.
- **ورود/خطا**: صفحه‌های Razor `Login` و `AccessDenied` با چیدمان مستقل `.auth-body`, `.auth-card`, `.auth-brand`, `.brand-mark`, `.auth-foot` (استایل inline مطابق `login.html` در `_LoginLayout.cshtml`).

## آیتم‌های اضافه‌شده به تمپلیت

- `Html/Admin/login-sso.html`: صفحهٔ ورود با هویت‌سنجی OpenID (هم‌راستا با `Login.cshtml` برنامه). هیچ کلاس CSS جدیدی به `admin.css` اضافه نشد و از استایل inline مشابه `login.html` استفاده شد.
- `Html/Admin/README.md`: توضیح کوتاه آیتم اضافه‌شده.

## اجزای لیست سفارش‌ها (همگام با `/Orders` برنامه)

- `Html/Admin/orders.html`: نمونهٔ صفحهٔ لیست سفارش‌ها شامل نوار جستجوی فشرده (`.orders-filter-card`, `.orders-filter*`)، دکمه‌های بالای صفحه (`.page-head-actions`)، راهنمای رنگ وضعیت (`.order-status-legend`)، سرستون مرتب‌پذیر (`.th-sortable`, `.sort-btn`, `.sort-icon`)، ردیف فیلتر (`.filter-row`, `.filter-input`)، عرض ستون‌های شرح (`.col-desc`)، رنگ‌بندی ردیف‌ها (`.order-row-closed/scheduled/mto/approved`)، نقطهٔ وضعیت (`.order-status-dot`)، ستون عملیات چسبان (`.cell-actions`) با دکمه‌های ردیف (`.row-actions`) و منوی عملیات (`.row-action-menu`, `.row-menu-backdrop`) و pager (`.pager-row`). هدر جدول و ردیف فیلتر در `/Orders` همیشه نمایش داده می‌شوند؛ حالت‌های بارگذاری و بدون نتیجه داخل `tbody` با `colspan="19"` و کلاس‌های موجود (`page-loading`/`empty-state`) رندر می‌شوند تا فیلتر ستونی پس از خالی‌شدن لیست قابل ویرایش بماند.
- `Html/Admin/assets/css/admin.css`: بخش‌های `Sort & Filter`، `Table scroll`، `Orders filter`، `Orders table`، `Orders status` و `List actions` با برنامه همگام شد.
- `Html/Admin/table.html`: کلاس `cell-actions` به سرستون و سلول «عملیات» اضافه شد؛ sticky بودن ستون عملیات فقط با این کلاس اعمال می‌شود، نه روی آخرین ستون هر جدول.
- `Html/Admin/README.md`: بخش «اجزای لیست سفارش‌ها» اضافه شد.
- `Html/Admin/orders.html`: نمونهٔ مودال دریافت سفارش (`#receive-order-modal`) با خلاصهٔ سفارش (بدون انبار و تاریخ دریافت)، جدول انتخاب ردیف‌ها با ستون‌های مونتاژ، تعداد تعدیل و تلورانس تولید (درصد + تیراژ مجاز) و نمونهٔ نتیجهٔ موفق (`#receive-order-result-modal`) با `Alert` و جدول مراحل تکنولوژی ساخت؛ همه با کلاس‌های موجود تمپلیت (از جمله `grid-3`) و بدون کلاس جدید در `admin.css`. در `/Orders` آیکون‌های پویا پس از هر رندر صفحه با `offsetApp.refreshIcons()` بازسازی می‌شوند.
- **مودال‌های Blazor**: کامپوننت‌های `DialogModal` و `DeleteModal` باید `data-blazor-modal="true"` روی `.modal-overlay` و `data-modal-close` روی دکمه‌های بستن/انصراف داشته باشند تا JS برای کلیک پس‌زمینه و Escape کلیک را به دکمهٔ Blazor هدایت کند (حذف مستقیم کلاس `open` توسط JS باعث می‌شود Blazor وضعیت باز را نگه دارد و مودال دفعهٔ بعد باز نشود). برای پاک‌شدن وضعیت صفحه هنگام بستن با ضربدر/پس‌زمینه/Escape، هندلر `OnClose` به `DialogModal` بدهید.

## برگه کار سفارشنامه (پرینت سفارشنامه)

- `Html/Admin/order-print.html`: نمونهٔ صفحهٔ چاپ سفارشنامه در ابعاد A4 با چیدمان `frmJobTicket` افست؛ بخش‌های `مشخصات سفارش`، `مشخصات محصول`، `مشخصات تولید`، `توضیحات`، امضاها و سربرگ.
- کلاس‌های `jt-*` و `print-shell` در `admin.css` (بخش `Order print`) شامل استایل نمایش پیش‌نمایش و `@media print` (چاپ فقط کاغذ A4 بدون منو و ابزارها).
- در برنامه، دکمهٔ چاپ از `offsetApp.printPage()` در `wwwroot/js/app-init.js` استفاده می‌کند.

## نوار شاخص‌های صفحه (KPI Strip)

- کلاس‌های `.kpi-strip`, `.kpi-item`, `.kpi-icon`, `.kpi-content`, `.kpi-label`, `.kpi-value`, `.kpi-unit`, `.kpi-hint` در `admin.css` (بخش `KPI Strip`)؛ فشرده و یک‌خطی، با شکستن خودکار در موبایل.
- رنگ هر شاخص با `tone-success` (خوب)، `tone-warning` (هشدار)، `tone-danger` (منفی)، `tone-info` یا `tone-neutral` تعیین می‌شود و روی آیکون و مقدار اثر می‌گذارد.
- نمونه در `Html/Admin/orders.html` (شاخص «تعداد برگ روز جاری»).
- در برنامه، کامپوننت مشترک `Components/Shared/KpiStrip.razor` با مدل `KpiItem` (`Label`, `Value`, `Unit`, `Icon`, `Tone`, `Hint`) این نوار را می‌سازد.

## قواعد صفحهٔ جدید

1. ساختار صفحه را از یکی از فایل‌های تمپلیت (مثلاً `table.html` یا `index.html`) بردارید: `page-head` + مسیر (breadcrumb) + کارت/جدول.
2. اگر کلاس یا جزء جدیدی لازم شد، ابتدا آن را در `Html/Admin` (فایل نمونه + در صورت لزوم `admin.css`) اضافه کنید و سپس در برنامه استفاده کنید؛ تغییر را در همین فایل مستند کنید.
3. آیکون‌ها با `data-lucide="..."`؛ بعد از تغییر DOM در Blazor، `offsetApp.refreshIcons()` را صدا بزنید (در `MainLayout` بعد از هر رندر/ناوبری انجام می‌شود).
4. رفتارهای تعاملی `admin.js` (dropdown، مودال `data-modal-*`، Toast `data-toast`، تم روشن/تاریک، سایدبار موبایل) را با نوشتن JS تکراری جایگزین نکنید.
5. برای مودال‌های Blazor از `DialogModal`/`DeleteModal` استفاده کنید و کلاس `open` را دستی با JS حذف نکنید؛ این کامپوننت‌ها خودشان `data-blazor-modal`/`data-modal-close` و `OnClose` را مدیریت می‌کنند.
6. صفحه باید فارسی/RTL باشد و از `PageAuthorizedComponentBase` استفاده کند.

## ساختار پوشهٔ صفحات

- هر صفحهٔ جدید را در پوشهٔ همان قابلیت زیر `Components/Pages/<Feature>/` بگذارید تا ریشهٔ `Pages` شلوغ نشود.
- نمونه‌ها: `Pages/Orders/Orders.razor(.cs)`، `Pages/Reports/PrintOrder.razor(.cs)`، `Pages/Admin/*`، و صفحات placeholder در `Pages/Home`، `Pages/Planning`، `Pages/Perform`، `Pages/Reports`، `Pages/Technology`، `Pages/Tools`.
- مسیر `@page` مستقل از نام پوشه است و تغییر نمی‌کند؛ فقط namespace صفحات دارای code-behind باید با نام پوشه هم‌خوان باشد.
- در ریشهٔ `Pages` فقط صفحات سراسری مثل `Error.razor` و `NotFound.razor` بمانند.
