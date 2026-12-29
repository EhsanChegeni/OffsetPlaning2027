using MediatR;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Commands
{
    public class ReceiveOrderCommand : IRequest<OrderReceiveResultDto>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }
        public string ReceiveDate { get; set; } = string.Empty;

        /// <summary>لیست OrderRowهای انتخاب‌شده به‌صورت "1,2,3"؛ برای هیچ ردیفی "0".</summary>
        public string? ProductRows { get; set; }

        /// <summary>کد کاربر تدوین؛ مطابق WinForms پیش‌فرض 6210.</summary>
        public string UserCode { get; set; } = "6210";

        public ReceiveOrderCommand(int saleYear, int section, int docNumber, string receiveDate, string? productRows, string? userCode = null)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
            ReceiveDate = receiveDate;
            ProductRows = productRows;
            if (!string.IsNullOrWhiteSpace(userCode))
                UserCode = userCode;
        }
    }
}
