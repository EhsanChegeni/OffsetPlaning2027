using MediatR;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class GetOrderReceiveInfoQuery : IRequest<OrderReceiveInfoDto?>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }

        public GetOrderReceiveInfoQuery(int saleYear, int section, int docNumber)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
        }
    }
}
