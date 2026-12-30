using MediatR;
using OffsetPlaning.Domain.Interfaces;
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

    public class GetOrderReceiveInfoQueryHandler : IRequestHandler<GetOrderReceiveInfoQuery, OrderReceiveInfoDto?>
    {
        private readonly IOrderRepository _repository;

        public GetOrderReceiveInfoQueryHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<OrderReceiveInfoDto?> Handle(GetOrderReceiveInfoQuery request, CancellationToken cancellationToken)
        {
            return await _repository.GetReceiveInfo(request.SaleYear, request.Section, request.DocNumber);
        }
    }
}
