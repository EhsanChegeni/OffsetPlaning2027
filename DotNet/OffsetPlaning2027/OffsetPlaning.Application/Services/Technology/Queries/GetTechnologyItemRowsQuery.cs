using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Technology;

namespace OffsetPlaning.Application.Services.Technology.Queries
{
    public class GetTechnologyItemRowsQuery : IRequest<List<OrderTechnologyRowDto>>
    {
        public int Section { get; set; }
        public string ItemProd { get; set; } = string.Empty;
        public int Version { get; set; }

        public GetTechnologyItemRowsQuery(int section, string itemProd, int version)
        {
            Section = section;
            ItemProd = itemProd;
            Version = version;
        }
    }

    public class GetTechnologyItemRowsQueryHandler : IRequestHandler<GetTechnologyItemRowsQuery, List<OrderTechnologyRowDto>>
    {
        private readonly ITechnologyRepository _repository;

        public GetTechnologyItemRowsQueryHandler(ITechnologyRepository repository)
        {
            _repository = repository;
        }

        public Task<List<OrderTechnologyRowDto>> Handle(GetTechnologyItemRowsQuery request, CancellationToken cancellationToken)
        {
            return _repository.GetItemRows(request.ItemProd, request.Version, request.Section);
        }
    }
}
