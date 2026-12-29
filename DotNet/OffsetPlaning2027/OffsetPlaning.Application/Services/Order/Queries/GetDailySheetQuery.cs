using MediatR;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class GetDailySheetQuery : IRequest<int>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public string Date { get; set; } = string.Empty;

        public GetDailySheetQuery(int saleYear, int section, string date)
        {
            SaleYear = saleYear;
            Section = section;
            Date = date;
        }
    }
}
