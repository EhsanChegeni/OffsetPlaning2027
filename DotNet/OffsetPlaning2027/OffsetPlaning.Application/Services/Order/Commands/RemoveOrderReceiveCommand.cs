using MediatR;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Application.Services.Order.Commands
{
    public class RemoveOrderReceiveCommand : IRequest<MessageDto>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }

        public RemoveOrderReceiveCommand(int saleYear, int section, int docNumber)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
        }
    }
}
