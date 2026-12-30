using System.Security.Claims;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using Microsoft.JSInterop;
using OffsetPlaning.Application.Services.Order.Queries;
using OffsetPlaning.Dto.Order;
using OffsetPlaning.Infrastructure.Helpers;

namespace OffsetPlaning.Components.Pages.Reports
{
    [Authorize]
    public partial class PrintOrder
    {
        protected override string PageUrl => "/Report/PrintOrder";

        [Inject] public IJSRuntime JS { get; set; } = default!;

        [SupplyParameterFromQuery(Name = "year")] public int? Year { get; set; }
        [SupplyParameterFromQuery(Name = "doc")] public int? DocNumber { get; set; }
        [SupplyParameterFromQuery(Name = "item")] public string? ItemNo { get; set; }

        public OrderJobTicketDto? Ticket { get; set; }
        public bool Loading { get; set; } = true;
        public string? Error { get; set; }
        public string PrintDate { get; set; } = string.Empty;
        public string UserName { get; set; } = string.Empty;

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            if (!IsAuthorized) return;

            PrintDate = PersianDateTime.GetDate();
            try
            {
                var state = await AuthStateProvider.GetAuthenticationStateAsync();
                UserName = state.User.FindFirst(ClaimTypes.Name)?.Value
                           ?? state.User.Identity?.Name
                           ?? string.Empty;
            }
            catch
            {
                UserName = string.Empty;
            }

            if (DocNumber == null || DocNumber <= 0 || string.IsNullOrWhiteSpace(ItemNo))
            {
                Error = "شماره سفارش یا کد محصول مشخص نشده است";
                Loading = false;
                return;
            }

            try
            {
                var saleYear = Year ?? await Mediator.Send(new GetDefaultSaleYearQuery());
                Ticket = await Mediator.Send(new GetJobTicketQuery(saleYear, DocNumber.Value, ItemNo));
                if (Ticket == null)
                {
                    Error = "سفارشنامه‌ای برای این سفارش و کد محصول پیدا نشد";
                }
            }
            catch (Exception ex)
            {
                Error = "خطا در دریافت سفارشنامه: " + ex.Message;
            }
            finally
            {
                Loading = false;
            }
        }

        public async Task Print()
        {
            await JS.InvokeVoidAsync("offsetApp.printPage");
        }

        public static string F(decimal? value) => value.HasValue ? value.Value.ToString("0.##") : string.Empty;
        public static string D(double? value) => value.HasValue ? value.Value.ToString("0.##") : string.Empty;
        public static string Check(bool value) => value ? "✓" : string.Empty;
    }
}
