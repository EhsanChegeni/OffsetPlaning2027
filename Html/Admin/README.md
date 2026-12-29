# تمپلیت Html/Admin

تمپلیت مرجع ظاهر برنامه. هر صفحه/جزء جدید در برنامه باید از کلاس‌ها و ساختار این تمپلیت استفاده کند و اگر جزء جدیدی در تمپلیت نبود، پس از ساخت اینجا هم اضافه شود.

## آیتم‌های اضافه‌شده برای برنامه‌ریزی افست

- `login-sso.html`: صفحهٔ ورود با هویت‌سنجی OpenID (OpenID Connect)؛ هم‌راستا با `Pages/Login.cshtml` برنامه. استایل آن inline و مشابه `login.html` است و کلاس جدیدی به `admin.css` اضافه نشده است.

مسیر assets در برنامه: `DotNet/OffsetPlaning2027/OffsetPlaning/wwwroot/admin/assets` (کپی از `Html/Admin/assets`).
## اجزای لیست سفارش‌ها (همگام با `/Orders` برنامه)

- `orders.html`: نمونهٔ صفحهٔ لیست سفارش‌ها با نوار جستجوی فشرده (`.orders-filter-card`)، دکمه‌های بالای صفحه (`.page-head-actions`)، راهنمای رنگ وضعیت (`.order-status-legend`)، سرستون مرتب‌پذیر (`.th-sortable`, `.sort-btn`, `.sort-icon`)، ردیف فیلتر (`.filter-row`, `.filter-input`)، ستون‌های شرح با `.col-desc`، رنگ‌بندی ردیف‌ها (`.order-row-closed/scheduled/mto/approved`)، نقطهٔ وضعیت (`.order-status-dot`)، ستون عملیات چسبان (`.cell-actions`) با دکمه‌های ردیف (`.row-actions`) و منوی عملیات (`.row-action-menu`, `.row-menu-backdrop`) و pager (`.pager-row`). در برنامه هدر جدول و ردیف فیلتر حتی هنگام خالی‌بودن نتیجه یا بارگذاری نمایش داده می‌شوند تا فیلتر ستونی قابل ویرایش بماند.
- `assets/css/admin.css`: بخش‌های `Sort & Filter`، `Table scroll`، `Orders filter`، `Orders table`، `Orders status` و `List actions` اضافه شد و همانند برنامه است.
- `table.html`: کلاس `cell-actions` به سرستون و سلول «عملیات» اضافه شد؛ sticky بودن ستون عملیات فقط با این کلاس اعمال می‌شود (نه آخرین ستون هر جدول).
- `orders.html`: نمونهٔ مودال «دریافت سفارش» (`#receive-order-modal` با `.modal-card.modal-lg`) شامل خلاصهٔ سفارش در `.grid.grid-3` (بدون انبار و تاریخ دریافت) و جدول انتخاب ردیف‌ها با ستون‌های مونتاژ، تعداد تعدیل و تلورانس تولید (درصد + تیراژ مجاز) برای تکنولوژی ساخت؛ و نمونهٔ مودال نتیجهٔ موفق (`#receive-order-result-modal`) شامل `Alert` موفقیت و جدول مراحل ایجادشده؛ همه با کلاس‌های موجود تمپلیت و بدون کلاس CSS جدید.

## دریافت سفارش و حذف دریافت (همگام با `/Orders` برنامه)

- منوی عملیات ردیف در `orders.html`: دکمهٔ «دریافت سفارش» (برای سفارش دریافت‌نشده) و «حذف دریافت» (برای سفارش دریافت‌شده و برنامه‌ریزی‌نشده).
- مودال دریافت سفارش در `orders.html` با همان ساختار `DialogModal` برنامه؛ نتیجهٔ موفق شامل جدول مراحل `PlanMTItem` و وضعیت در `Alert` است.
- حذف دریافت با مودال تأیید `DeleteModal` انجام می‌شود (بدون کلاس جدید).
- در نمونهٔ مودال‌های برنامه، `DialogModal`/`DeleteModal` بلزری با `data-blazor-modal="true"` و `data-modal-close` رندر می‌شوند تا JS کلیک پس‌زمینه و Escape را به دکمهٔ بستن Blazor هدایت کند و باگ بازنشدن مودال پس از انصراف/بستن تکرار نشود؛ نمونهٔ HTML ثابت تمپلیت همچنان با JS خالص `admin.js` کار می‌کند.

## برگه کار سفارشنامه (پرینت سفارشنامه)

- `order-print.html`: نمونهٔ صفحهٔ چاپ سفارشنامه (A4) با ساختار `frmJobTicket` افست و کلاس‌های `print-shell` و `jt-*`.
- بخش `Order print` در `admin.css`: پیش‌نمایش کاغذ A4 و استایل `@media print` برای چاپ فقط خود برگه.

## نوار شاخص‌های صفحه (KPI Strip)

- `orders.html`: نمونهٔ `.kpi-strip` (شاخص «تعداد برگ روز جاری») بالای نوار جستجو.
- بخش `KPI Strip` در `admin.css`: `.kpi-strip`, `.kpi-item`, `.kpi-icon`, `.kpi-content`, `.kpi-label`, `.kpi-value`, `.kpi-unit`, `.kpi-hint` و رنگ‌های `tone-success/warning/danger/info/neutral`.
- در برنامه، کامپوننت مشترک `KpiStrip.razor` با مدل `KpiItem` استفاده می‌شود.
