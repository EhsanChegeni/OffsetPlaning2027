using System.Security.Claims;
using MediatR;
using OffsetPlaning.Application.Services.RoleAction.Queries;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;
using OffsetPlaning.Services.Export;

namespace OffsetPlaning
{
    /// <summary>
    /// Endpointهای خروجی اکسل. برای صفحهٔ جدید یک MapGet جدید اضافه کنید و ستون‌هایش را با ExcelExporter تعریف کنید.
    /// </summary>
    public static class ExportEndpoints
    {
        public static IEndpointRouteBuilder MapExportEndpoints(this IEndpointRouteBuilder endpoints)
        {
            endpoints.MapGet("/Export/Orders", ExportOrdersAsync).RequireAuthorization();
            return endpoints;
        }

        private static async Task<IResult> ExportOrdersAsync(
            HttpContext http,
            IMediator mediator,
            IOrderRepository repository,
            string? year,
            string? start,
            string? end,
            string? sortColumn,
            string? sortDir,
            string? doc,
            string? item,
            string? desc,
            string? status)
        {
            var roleId = http.User.FindFirst(ClaimTypes.Role)?.Value;
            if (string.IsNullOrWhiteSpace(roleId) ||
                !await mediator.Send(new GetAllowRoleActionQuery(roleId, "/Orders")))
                return Results.Forbid();

            if (!int.TryParse(year, out var saleYear) || saleYear <= 0 ||
                string.IsNullOrWhiteSpace(start) || string.IsNullOrWhiteSpace(end))
                return Results.BadRequest("پارامترهای سال مالی و بازهٔ تاریخ الزامی است.");

            var parameter = new OrderListParameter
            {
                SaleYear = saleYear,
                Section = 2,
                StartDate = start.Trim(),
                EndDate = end.Trim(),
                CurrentRow = 0,
                // Sp_OrderList از OFFSET/FETCH استفاده می‌کند؛ برای خروجی کامل از فیلتر، سقف بزرگ می‌دهیم.
                PageSize = 100000,
                SortColumn = string.IsNullOrWhiteSpace(sortColumn) ? null : sortColumn.Trim(),
                SortDirection = string.Equals(sortDir, "desc", StringComparison.OrdinalIgnoreCase) ? "desc" : "asc",
                FilterDocNumber = Normalize(doc),
                FilterItemNo = Normalize(item),
                FilterItemnoFdesc = Normalize(desc),
                FilterStatus = Normalize(status)?.ToLowerInvariant()
            };

            var rows = await repository.List(parameter) ?? Array.Empty<OrderListDto>();
            var columns = new[]
            {
                ExcelColumn<OrderListDto>.Number("مانده به تحویل", x => x.RemainDays, 13),
                ExcelColumn<OrderListDto>.Number("شماره سفارش", x => x.DocNumber, 15),
                ExcelColumn<OrderListDto>.Text("شرح سفارش", x => x.ItemnoFdesc, 38),
                ExcelColumn<OrderListDto>.Text("تاریخ سفارش", x => x.DocDate, 12),
                ExcelColumn<OrderListDto>.Text("کد محصول", x => x.ItemNo, 17),
                ExcelColumn<OrderListDto>.Number("تیراژ سفارش", x => x.OrderQty, 14),
                ExcelColumn<OrderListDto>.Text("موعد تحویل", x => x.IssuDate, 12),
                ExcelColumn<OrderListDto>.Text("شرح مشتری", x => x.CustomerName, 30),
                ExcelColumn<OrderListDto>.Number("طول شیت", x => x.LengthSheet, 11),
                ExcelColumn<OrderListDto>.Number("عرض مقوا", x => x.WidthSheet, 11),
                ExcelColumn<OrderListDto>.Text("ش. قالب", x => x.QalebNo, 14),
                ExcelColumn<OrderListDto>.Text("کارت چاپی", x => x.IdPrint, 16),
                ExcelColumn<OrderListDto>.Number("تعداد برگ", x => x.MoghavaQty, 12),
                ExcelColumn<OrderListDto>.Number("تعداد رنگ", x => x.ColorQty, 11),
                ExcelColumn<OrderListDto>.Number("تعداد تعدیل", x => x.AdaptQty, 13),
                ExcelColumn<OrderListDto>.Number("مونتاژ", x => x.MouldNo, 11),
                ExcelColumn<OrderListDto>.Number("رسید انبار", x => x.InvQty, 12),
                ExcelColumn<OrderListDto>.Text("تاریخ دریافت", x => x.ReceiveDate, 12),
                ExcelColumn<OrderListDto>.Text("وضعیت", x => GetStatusTitle(x), 16)
            };

            var bytes = ExcelExporter.Create(rows, columns, "سفارش‌های فروش");
            var fileName = $"Orders_{saleYear}_{start.Replace('/', '-')}_{end.Replace('/', '-')}.xlsx";
            return Results.File(bytes, ExcelExporter.ContentType, fileName);
        }

        private static string? Normalize(string? value)
        {
            var text = value?.Trim();
            return string.IsNullOrEmpty(text) ? null : text;
        }

        private static string GetStatusTitle(OrderListDto item)
        {
            if (item.CloseValue <= 1) return "بسته‌شده";
            if (item.SCHed) return "برنامه‌ریزی‌شده";
            if (item.MTOed) return "تکنولوژی ساخت";
            if (item.Approved) return "تأیید‌شده";
            return "در انتظار تأیید";
        }
    }
}
