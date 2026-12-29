using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class GetJobTicketQueryHandler : IRequestHandler<GetJobTicketQuery, OrderJobTicketDto?>
    {
        private readonly IOrderRepository _repository;

        public GetJobTicketQueryHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<OrderJobTicketDto?> Handle(GetJobTicketQuery request, CancellationToken cancellationToken)
        {
            return await _repository.GetJobTicket(request.SaleYear, request.DocNumber, request.ItemNo);
        }
    }
}
