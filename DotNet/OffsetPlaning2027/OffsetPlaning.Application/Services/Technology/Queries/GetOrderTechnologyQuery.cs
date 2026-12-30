using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Application.Services.Technology.Queries
{
    public class GetOrderTechnologyQuery : IRequest<OrderTechnologyDto?>
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }

        public GetOrderTechnologyQuery(int saleYear, int section, int docNumber)
        {
            SaleYear = saleYear;
            Section = section;
            DocNumber = docNumber;
        }
    }

    public class GetOrderTechnologyQueryHandler : IRequestHandler<GetOrderTechnologyQuery, OrderTechnologyDto?>
    {
        private readonly ITechnologyRepository _repository;

        public GetOrderTechnologyQueryHandler(ITechnologyRepository repository)
        {
            _repository = repository;
        }

        public Task<OrderTechnologyDto?> Handle(GetOrderTechnologyQuery request, CancellationToken cancellationToken)
        {
            return _repository.GetOrderTechnology(request.SaleYear, request.Section, request.DocNumber);
        }
    }
}
