using MediatR;
using OffsetPlaning.Domain.Interfaces;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class GetDefaultSaleYearQueryHandler : IRequestHandler<GetDefaultSaleYearQuery, int>
    {
        private readonly IOrderRepository _repository;

        public GetDefaultSaleYearQueryHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<int> Handle(GetDefaultSaleYearQuery request, CancellationToken cancellationToken)
        {
            return await _repository.GetDefaultSaleYear();
        }
    }
}
