using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Queries
{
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
