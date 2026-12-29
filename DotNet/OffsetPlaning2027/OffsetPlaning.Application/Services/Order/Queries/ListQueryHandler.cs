using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Order;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class ListQueryHandler : IRequestHandler<ListQuery, IReadOnlyList<OrderListDto>?>
    {
        private readonly IOrderRepository _repository;

        public ListQueryHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<IReadOnlyList<OrderListDto>?> Handle(ListQuery request, CancellationToken cancellationToken)
        {
            return await _repository.List(request.Parameter);
        }
    }
}
