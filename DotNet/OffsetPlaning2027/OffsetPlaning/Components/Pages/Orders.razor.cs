using System.Globalization;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using Microsoft.AspNetCore.Components.Web;
using Microsoft.JSInterop;
using OffsetPlaning.Application.Services.Order.Commands;
using OffsetPlaning.Application.Services.Order.Queries;
using OffsetPlaning.Components.Shared;
using OffsetPlaning.Components.Shared.Modal;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Order;
using OffsetPlaning.Infrastructure.Helpers;

namespace OffsetPlaning.Components.Pages
{
    [Authorize]
    public partial class Orders
    {
        protected override string PageUrl => "/Orders";

        [Inject] public IJSRuntime JS { get; set; } = default!;

        protected override async Task OnAfterRenderAsync(bool firstRender)
        {
            await base.OnAfterRenderAsync(firstRender);
            try
            {
                // منوی ردیف و مودال دریافت به‌صورت پویا رندر می‌شوند؛ آیکون‌های Lucide باید دوباره ساخته شوند.
                await JS.InvokeVoidAsync("offsetApp.refreshIcons");
            }
            catch (JSDisconnectedException)
            {
            }
            catch (TaskCanceledException)
            {
            }
        }

        public OrderListParameter SearchParameter { get; set; } = new();
        public IReadOnlyList<OrderListDto>? OrderItems { get; set; }
        public MessageDto? Message { get; set; }
        public string StartDateStr { get; set; } = string.Empty;
        public string EndDateStr { get; set; } = string.Empty;
        public string ActiveRange { get; set; } = "week";
        public bool Loading { get; set; }
        public int TotalItems { get; set; }

        // KPI نوار بالای صفحه
        public int? TodaySheet { get; set; }
        public string TodayDate { get; set; } = string.Empty;

        public IEnumerable<KpiItem> KpiItems => new[]
        {
            new KpiItem
            {
                Label = "تعداد برگ روز جاری",
                Value = (TodaySheet ?? 0).ToString("N0", CultureInfo.InvariantCulture),
                Unit = "برگ",
                Icon = "layers",
                Tone = (TodaySheet ?? 0) > 0 ? "success" : "neutral",
                Hint = string.IsNullOrEmpty(TodayDate) ? "مجموع تعداد برگ سفارش‌های بخش افست" : "مجموع تعداد برگ سفارش‌های بخش افست در " + TodayDate
            }
        };

        // مرتب‌سازی سمت سرور
        public string SortColumn { get; set; } = string.Empty;
        public string SortDirection { get; set; } = "asc";

        // فیلترهای ستون‌ها (سمت سرور)
        public string? FilterDocNumber { get; set; }
        public string? FilterItemNo { get; set; }
        public string? FilterItemnoFdesc { get; set; }

        private string _appliedFilterKey = "||";

        public int CurrentPage => SearchParameter.PageSize <= 0 ? 0 : SearchParameter.CurrentRow / SearchParameter.PageSize;

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            if (!IsAuthorized) return;

            SearchParameter.Section = 2;
            try
            {
                SearchParameter.SaleYear = await Mediator.Send(new GetDefaultSaleYearQuery());
            }
            catch (Exception ex)
            {
                Message = new MessageDto("خطا در خواندن سال مالی: " + ex.Message);
                return;
            }
            TodayDate = PersianDateTime.GetDate();
            try
            {
                TodaySheet = await Mediator.Send(new GetDailySheetQuery(SearchParameter.SaleYear, SearchParameter.Section, TodayDate));
            }
            catch
            {
                TodaySheet = null;
            }
            SetRange(7, "week");
            await Load();
        }

        public void SetRange(int days, string rangeKey)
        {
            EndDateStr = PersianDateTime.GetDate();
            StartDateStr = PersianDateTime.GetDateBeforeDays(days);
            ActiveRange = rangeKey;
        }

        public async Task ApplyRange(string rangeKey, int days)
        {
            SetRange(days, rangeKey);
            SearchParameter.CurrentRow = 0;
            await Load();
        }

        public async Task Search()
        {
            ActiveRange = "custom";
            SearchParameter.CurrentRow = 0;
            await Load();
        }

        public async Task OnPageChanged(int page)
        {
            SearchParameter.CurrentRow = page * SearchParameter.PageSize;
            await Load();
        }

        public async Task OnPageSizeChanged(int size)
        {
            SearchParameter.PageSize = size;
            SearchParameter.CurrentRow = 0;
            await Load();
        }

        public async Task OnSort(string column)
        {
            if (string.IsNullOrEmpty(column)) return;

            if (string.Equals(SortColumn, column, StringComparison.OrdinalIgnoreCase))
            {
                SortDirection = SortDirection == "asc" ? "desc" : "asc";
            }
            else
            {
                SortColumn = column;
                SortDirection = "asc";
            }

            SearchParameter.CurrentRow = 0;
            await Load();
        }

        public async Task OnFilterKeyDown(KeyboardEventArgs e)
        {
            if (e.Key == "Enter")
            {
                await ApplyFilters();
            }
        }

        public async Task ApplyFilters()
        {
            var key = string.Join("|",
                NormalizeFilter(FilterDocNumber, true),
                NormalizeFilter(FilterItemNo, true),
                NormalizeFilter(FilterItemnoFdesc, false));
            if (key == _appliedFilterKey) return;

            _appliedFilterKey = key;
            SearchParameter.CurrentRow = 0;
            await Load();
        }

        private static string? NormalizeFilter(string? value, bool digits)
        {
            var text = (digits ? PersianDateTime.ToEnglishDigits(value) : value)?.Trim();
            return string.IsNullOrEmpty(text) ? null : text;
        }

        /// <summary>کلید وضعیت سفارش برای رنگ‌بندی ردیف (اولویت: بسته‌شده، برنامه‌ریزی‌شده، تکنولوژی ساخت، تأییدشده).</summary>
        public static string GetStatusKey(OrderListDto item)
        {
            if (item.CloseValue <= 1) return "closed";
            if (item.SCHed) return "scheduled";
            if (item.MTOed) return "mto";
            if (item.Approved) return "approved";
            return "new";
        }

        /// <summary>عنوان فارسی وضعیت برای راهنمای شناور روی نقطهٔ رنگی.</summary>
        public static string GetStatusTitle(OrderListDto item)
        {
            return GetStatusKey(item) switch
            {
                "closed" => "بسته‌شده (مانده سفارش تمام شده)",
                "scheduled" => "برنامه‌ریزی‌شده",
                "mto" => "تکنولوژی ساخت ثبت شده",
                "approved" => "تأیید‌شده",
                _ => "در انتظار تأیید"
            };
        }

        // منوی عملیات ردیف
        public OrderListDto? MenuItem { get; set; }
        public int MenuX { get; set; }
        public int MenuY { get; set; }

        private static string RowKey(OrderListDto item) => item.DocNumber + "|" + item.ItemNo;

        public void ToggleRowMenu(OrderListDto item, MouseEventArgs e)
        {
            if (MenuItem != null && RowKey(MenuItem) == RowKey(item))
            {
                MenuItem = null;
                return;
            }
            MenuItem = item;
            MenuX = (int)Math.Round(e.ClientX);
            MenuY = (int)Math.Round(e.ClientY);
        }

        public void CloseRowMenu() => MenuItem = null;

        // دریافت سفارش
        public DialogModal ReceiveModal { get; set; } = default!;
        public DeleteModal RemoveModal { get; set; } = default!;

        public OrderListDto? ReceiveOrderRef { get; set; }
        public OrderReceiveInfoDto? ReceiveInfo { get; set; }
        public OrderReceiveResultDto? ReceiveResult { get; set; }
        public MessageDto? ReceiveMessage { get; set; }
        public bool ReceiveLoading { get; set; }
        public bool ReceiveBusy { get; set; }

        public static string GetToleranceTitle(OrderReceiveItemDto row)
        {
            var toleranceAmount = row.ToleranceQty - (row.Quantity + row.AdaptQty);
            return $"درصد تلورانس: {row.AllowTolerance:0.#}% | مقدار تلورانس: {toleranceAmount:0.##} | تیراژ با تلورانس: {row.ToleranceQty:0.##}";
        }

        public async Task OpenReceiveModal(OrderListDto item)
        {
            MenuItem = null;
            if (item.Approved) return;

            ReceiveOrderRef = item;
            ReceiveInfo = null;
            ReceiveResult = null;
            ReceiveMessage = null;
            ReceiveLoading = true;
            ReceiveModal.ShowModal(true);

            try
            {
                ReceiveInfo = await Mediator.Send(
                    new GetOrderReceiveInfoQuery(item.SaleYear, item.Section, item.DocNumber));
                if (ReceiveInfo == null || !ReceiveInfo.Items.Any())
                {
                    ReceiveInfo = null;
                    ReceiveMessage = new MessageDto("ردیفی برای این سفارش پیدا نشد.");
                }
            }
            catch (Exception ex)
            {
                ReceiveMessage = new MessageDto("خطا در خواندن اطلاعات دریافت سفارش: " + ex.Message);
            }
            finally
            {
                ReceiveLoading = false;
                StateHasChanged();
            }
        }

        public async Task ConfirmReceive()
        {
            if (ReceiveBusy) return;
            ReceiveMessage = null;
            if (ReceiveOrderRef == null || ReceiveInfo == null) return;

            // تاریخ دریافت در مودال نمایش داده نمی‌شود و مثل WinForms پیش‌فرض امروز است.
            var receiveDate = PersianDateTime.GetDate();

            var selectedRows = ReceiveInfo.Items
                .Where(x => x.Selected)
                .Select(x => x.OrderRow)
                .ToList();
            var productRows = selectedRows.Count > 0 ? string.Join(",", selectedRows) : "0";

            ReceiveBusy = true;
            try
            {
                var result = await Mediator.Send(new ReceiveOrderCommand(
                    ReceiveOrderRef.SaleYear,
                    ReceiveOrderRef.Section,
                    ReceiveOrderRef.DocNumber,
                    receiveDate,
                    productRows));

                if (result.Success)
                {
                    ReceiveResult = result;
                    ReceiveMessage = new MessageDto(MessageStatus.success, result.Message ?? "دریافت سفارش با موفقیت انجام شد.");
                    await Load();
                    Message = new MessageDto(MessageStatus.success, result.Message ?? "دریافت سفارش با موفقیت انجام شد.");
                }
                else
                {
                    ReceiveMessage = new MessageDto(result.Message ?? "خطا در دریافت سفارش.");
                }
            }
            catch (Exception ex)
            {
                ReceiveMessage = new MessageDto("خطا در دریافت سفارش: " + ex.Message);
            }
            finally
            {
                ReceiveBusy = false;
                StateHasChanged();
            }
        }

        public void ResetReceiveState()
        {
            ReceiveOrderRef = null;
            ReceiveInfo = null;
            ReceiveResult = null;
            ReceiveMessage = null;
            ReceiveLoading = false;
            ReceiveBusy = false;
        }

        public void CloseReceiveModal()
        {
            ResetReceiveState();
            ReceiveModal.ShowModal(false);
        }

        // حذف دریافت سفارش
        public OrderListDto? RemoveOrderRef { get; set; }

        public void AskRemoveReceive(OrderListDto item)
        {
            MenuItem = null;
            if (!item.Approved || item.SCHed) return;
            RemoveOrderRef = item;
            RemoveModal.Show();
        }

        public async Task OnConfirmRemove(bool confirm)
        {
            var order = RemoveOrderRef;
            RemoveOrderRef = null;
            if (!confirm || order == null) return;

            Message = null;
            try
            {
                var result = await Mediator.Send(
                    new RemoveOrderReceiveCommand(order.SaleYear, order.Section, order.DocNumber));
                await Load();
                Message = result;
            }
            catch (Exception ex)
            {
                Message = new MessageDto("خطا در حذف دریافت سفارش: " + ex.Message);
            }
        }

        private async Task Load()
        {
            MenuItem = null;
            Message = null;
            var startDate = PersianDateTime.NormalizeDate(StartDateStr);
            var endDate = PersianDateTime.NormalizeDate(EndDateStr);
            if (string.IsNullOrEmpty(startDate) || string.IsNullOrEmpty(endDate))
            {
                OrderItems = null;
                TotalItems = 0;
                Message = new MessageDto("تاریخ شروع و پایان را انتخاب کنید");
                return;
            }
            if (string.CompareOrdinal(startDate, endDate) > 0)
            {
                OrderItems = null;
                TotalItems = 0;
                Message = new MessageDto("تاریخ شروع نباید بعد از تاریخ پایان باشد");
                return;
            }

            SearchParameter.StartDate = startDate;
            SearchParameter.EndDate = endDate;
            SearchParameter.SortColumn = string.IsNullOrEmpty(SortColumn) ? null : SortColumn;
            SearchParameter.SortDirection = SortDirection == "desc" ? "desc" : "asc";
            SearchParameter.FilterDocNumber = NormalizeFilter(FilterDocNumber, true);
            SearchParameter.FilterItemNo = NormalizeFilter(FilterItemNo, true);
            SearchParameter.FilterItemnoFdesc = NormalizeFilter(FilterItemnoFdesc, false);
            Loading = true;
            try
            {
                OrderItems = await Mediator.Send(new ListQuery(SearchParameter));
                TotalItems = OrderItems != null && OrderItems.Any() ? OrderItems[0].TotalItem : 0;
            }
            catch (Exception ex)
            {
                OrderItems = null;
                TotalItems = 0;
                Message = new MessageDto("خطا در دریافت لیست سفارش‌ها: " + ex.Message);
            }
            finally
            {
                Loading = false;
            }
        }
    }
}
