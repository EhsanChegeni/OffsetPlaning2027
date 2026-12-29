using MediatR;
using OffsetPlaning.Domain.Interfaces;

namespace OffsetPlaning.Application.Services.Order.Queries
{
    public class GetDailySheetQueryHandler : IRequestHandler<GetDailySheetQuery, int>
    {
        private readonly IOrderRepository _repository;

        public GetDailySheetQueryHandler(IOrderRepository repository)
        {
            _repository = repository;
        }

        public async Task<int> Handle(GetDailySheetQuery request, CancellationToken cancellationToken)
        {
            return await _repository.GetDailySheet(request.SaleYear, request.Section, request.Date);
        }
    }
}
