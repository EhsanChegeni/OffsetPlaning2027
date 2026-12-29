using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Commands
{
    public class ReceiveOrderCommandHandler : IRequestHandler<ReceiveOrderCommand, OrderReceiveResultDto>
    {
        private readonly IOrderRepository _repository;

        public ReceiveOrderCommandHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<OrderReceiveResultDto> Handle(ReceiveOrderCommand request, CancellationToken cancellationToken)
        {
            return await _repository.ReceiveOrder(
                request.SaleYear,
                request.Section,
                request.DocNumber,
                request.ReceiveDate,
                request.ProductRows,
                request.UserCode);
        }
    }
}
