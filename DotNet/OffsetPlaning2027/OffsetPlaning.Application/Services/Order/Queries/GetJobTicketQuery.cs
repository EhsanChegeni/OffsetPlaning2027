using MediatR;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class GetJobTicketQuery : IRequest<OffsetPlaning.Dto.Order.OrderJobTicketDto?>
    {
        public int SaleYear { get; set; }
        public int DocNumber { get; set; }
        public string ItemNo { get; set; } = string.Empty;

        public GetJobTicketQuery(int saleYear, int docNumber, string itemNo)
        {
            SaleYear = saleYear;
            DocNumber = docNumber;
            ItemNo = itemNo;
        }
    }
}
