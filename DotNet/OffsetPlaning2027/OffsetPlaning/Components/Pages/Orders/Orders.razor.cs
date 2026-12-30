using System.Globalization;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using Microsoft.AspNetCore.Components.Web;
using Microsoft.JSInterop;
using OffsetPlaning.Application.Services.Order.Commands;
using OffsetPlaning.Application.Services.Order.Queries;
using OffsetPlaning.Components.Shared;
using OffsetPlaning.Services.Notifications;
using OffsetPlaning.Dto;
using OffsetPlaning.Dto.Order;
using OffsetPlaning.Infrastructure.Helpers;

namespace OffsetPlaning.Components.Pages.Orders
{
    [Authorize]
    public partial class Orders
    {
        [Inject] public IJSRuntime JS { get; set; } = default!;
        [Inject] public IToastService Toast { get; set; } = default!;

        protected override string PageUrl => "/Orders";

        public OrderListParameter SearchParameter { get; set; } = new();
        public IReadOnlyList<OrderListDto>? OrderItems { get; set; }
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
        public string? FilterStatus { get; set; }

        private string _appliedFilterKey = "||";

        public int CurrentPage => SearchParameter.PageSize <= 0 ? 0 : SearchParameter.CurrentRow / SearchParameter.PageSize;

        public bool CanExport => !Loading && OrderItems != null && OrderItems.Any();

        /// <summary>آدرس خروجی اکسل بر اساس فیلترها، مرتب‌سازی و بازهٔ تاریخ اعمال‌شده (SearchParameter).</summary>
        public string ExportUrl
        {
            get
            {
                var query = new List<string>
                {
                    "year=" + SearchParameter.SaleYear,
                    "start=" + Uri.EscapeDataString(SearchParameter.StartDate ?? string.Empty),
                    "end=" + Uri.EscapeDataString(SearchParameter.EndDate ?? string.Empty)
                };
                if (!string.IsNullOrWhiteSpace(SearchParameter.SortColumn))
                {
                    query.Add("sortColumn=" + Uri.EscapeDataString(SearchParameter.SortColumn));
                    query.Add("sortDir=" + Uri.EscapeDataString(SearchParameter.SortDirection));
                }
                if (!string.IsNullOrWhiteSpace(SearchParameter.FilterDocNumber))
                    query.Add("doc=" + Uri.EscapeDataString(SearchParameter.FilterDocNumber));
                if (!string.IsNullOrWhiteSpace(SearchParameter.FilterItemNo))
                    query.Add("item=" + Uri.EscapeDataString(SearchParameter.FilterItemNo));
                if (!string.IsNullOrWhiteSpace(SearchParameter.FilterItemnoFdesc))
                    query.Add("desc=" + Uri.EscapeDataString(SearchParameter.FilterItemnoFdesc));
                if (!string.IsNullOrWhiteSpace(SearchParameter.FilterStatus))
                    query.Add("status=" + Uri.EscapeDataString(SearchParameter.FilterStatus));
                return "/Export/Orders?" + string.Join("&", query);
            }
        }

        // دریافت سفارش
        public OrderReceiveInfoDto? ReceiveInfo { get; set; }
        public bool ReceiveModalOpen { get; set; }
        public bool ReceiveLoading { get; set; }
        public bool ReceiveSaving { get; set; }
        public string? ReceiveError { get; set; }
        public OrderReceiveResultDto? ReceiveResult { get; set; }
        public bool ReceiveCompleted => ReceiveResult != null && ReceiveResult.Status == 1;
        public bool HasSelectedProductRows => ReceiveInfo?.Items.Any(i => i.IsProduct) == true;

        // منوی سایر عملیات ردیف
        public OrderListDto? ActionMenuItem { get; set; }
        public double ActionMenuLeft { get; set; }
        public double ActionMenuTop { get; set; }

        // حذف دریافت
        public OrderListDto? DeleteTarget { get; set; }
        public bool DeleteSaving { get; set; }
        public string? DeleteError { get; set; }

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
                Toast.Error("خطا در خواندن سال مالی: " + ex.Message);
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

        public async Task OnStatusChanged(ChangeEventArgs e)
        {
            FilterStatus = e.Value?.ToString();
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

        // ---------- منوی سایر عملیات ردیف ----------
        private bool _refreshMenuIconsAfterRender;

        public void ToggleActionMenu(OrderListDto item, MouseEventArgs e)
        {
            if (ActionMenuItem == item)
            {
                CloseActionMenu();
                return;
            }
            ActionMenuItem = item;
            ActionMenuLeft = e.ClientX - 10;
            ActionMenuTop = e.ClientY + 8;
            _refreshMenuIconsAfterRender = true;
        }

        protected override async Task OnAfterRenderAsync(bool firstRender)
        {
            if (_refreshMenuIconsAfterRender)
            {
                _refreshMenuIconsAfterRender = false;
                await RefreshIconsAsync();
            }
        }

        public void CloseActionMenu()
        {
            ActionMenuItem = null;
        }

        // ---------- دریافت سفارش ----------
        public async Task OpenReceive(OrderListDto item)
        {
            if (item.Approved) return;
            CloseActionMenu();
            ReceiveModalOpen = true;
            ReceiveInfo = null;
            ReceiveResult = null;
            ReceiveError = null;
            ReceiveSaving = false;
            ReceiveLoading = true;
            await RefreshIconsAsync();

            try
            {
                ReceiveInfo = await Mediator.Send(new GetOrderReceiveInfoQuery(item.SaleYear, item.Section, item.DocNumber));
                if (ReceiveInfo == null || !ReceiveInfo.Items.Any())
                {
                    ReceiveError = "اطلاعات این سفارش پیدا نشد.";
                }
            }
            catch (Exception ex)
            {
                ReceiveError = "خطا در دریافت اطلاعات سفارش: " + ex.Message;
            }
            finally
            {
                ReceiveLoading = false;
                await RefreshIconsAsync();
            }
        }

        public async Task ConfirmReceive()
        {
            if (ReceiveInfo == null || ReceiveSaving) return;

            if (!ReceiveInfo.Items.Any(i => i.IsProduct))
            {
                ReceiveError = "حداقل یک ردیف محصول را انتخاب کنید.";
                return;
            }

            ReceiveSaving = true;
            ReceiveError = null;
            try
            {
                var productRows = string.Join(",", ReceiveInfo.Items.Where(i => i.IsProduct).Select(i => i.OrderRow));
                var result = await Mediator.Send(new ReceiveOrderCommand(
                    ReceiveInfo.SaleYear, ReceiveInfo.Section, ReceiveInfo.DocNumber,
                    PersianDateTime.GetDate(), productRows));

                if (result.Status == 1)
                {
                    ReceiveResult = result;
                    TodayDate = PersianDateTime.GetDate();
                    try
                    {
                        TodaySheet = await Mediator.Send(new GetDailySheetQuery(SearchParameter.SaleYear, SearchParameter.Section, TodayDate));
                    }
                    catch { }
                    await Load();
                }
                else
                {
                    ReceiveError = result.Message ?? "خطا در دریافت سفارش";
                }
            }
            catch (Exception ex)
            {
                ReceiveError = "خطا در دریافت سفارش: " + ex.Message;
            }
            finally
            {
                ReceiveSaving = false;
                await RefreshIconsAsync();
            }
        }

        public void CloseReceiveModal()
        {
            if (ReceiveSaving) return;
            var completed = ReceiveResult?.Status == 1;
            var msg = ReceiveResult?.Message;
            ReceiveModalOpen = false;
            ReceiveInfo = null;
            ReceiveResult = null;
            ReceiveError = null;
            ReceiveLoading = false;
            if (completed)
            {
                Toast.Success(msg ?? "دریافت سفارش با موفقیت انجام شد.");
            }
        }

        // ---------- حذف دریافت ----------
        public void OpenDeleteReceive(OrderListDto item)
        {
            if (!item.Approved) return;
            CloseActionMenu();
            DeleteTarget = item;
            DeleteError = null;
            DeleteSaving = false;
        }

        public void CloseDeleteModal()
        {
            if (DeleteSaving) return;
            DeleteTarget = null;
            DeleteError = null;
        }

        public async Task ConfirmDeleteReceive()
        {
            if (DeleteTarget == null || DeleteSaving) return;

            DeleteSaving = true;
            DeleteError = null;
            try
            {
                var target = DeleteTarget;
                var result = await Mediator.Send(new RemoveOrderReceiveCommand(target.SaleYear, target.Section, target.DocNumber));
                if (result.Status == 1)
                {
                    DeleteTarget = null;
                    await Load();
                    Toast.Success(result.Message ?? "دریافت سفارش حذف گردید.");
                }
                else
                {
                    DeleteError = result.Message ?? "خطا در حذف دریافت سفارش";
                }
            }
            catch (Exception ex)
            {
                DeleteError = "خطا در حذف دریافت سفارش: " + ex.Message;
            }
            finally
            {
                DeleteSaving = false;
                await RefreshIconsAsync();
            }
        }

        private async Task RefreshIconsAsync()
        {
            try
            {
                await JS.InvokeVoidAsync("offsetApp.refreshIcons");
            }
            catch { }
        }

        private async Task Load()
        {
            var startDate = PersianDateTime.NormalizeDate(StartDateStr);
            var endDate = PersianDateTime.NormalizeDate(EndDateStr);
            if (string.IsNullOrEmpty(startDate) || string.IsNullOrEmpty(endDate))
            {
                OrderItems = null;
                TotalItems = 0;
                Toast.Warning("تاریخ شروع و پایان را انتخاب کنید");
                return;
            }
            if (string.CompareOrdinal(startDate, endDate) > 0)
            {
                OrderItems = null;
                TotalItems = 0;
                Toast.Warning("تاریخ شروع نباید بعد از تاریخ پایان باشد");
                return;
            }

            SearchParameter.StartDate = startDate;
            SearchParameter.EndDate = endDate;
            SearchParameter.SortColumn = string.IsNullOrEmpty(SortColumn) ? null : SortColumn;
            SearchParameter.SortDirection = SortDirection == "desc" ? "desc" : "asc";
            SearchParameter.FilterDocNumber = NormalizeFilter(FilterDocNumber, true);
            SearchParameter.FilterItemNo = NormalizeFilter(FilterItemNo, true);
            SearchParameter.FilterItemnoFdesc = NormalizeFilter(FilterItemnoFdesc, false);
            SearchParameter.FilterStatus = string.IsNullOrWhiteSpace(FilterStatus) ? null : FilterStatus;
            CloseActionMenu();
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
                Toast.Error("خطا در دریافت لیست سفارش‌ها: " + ex.Message);
            }
            finally
            {
                Loading = false;
            }
        }
    }
}
