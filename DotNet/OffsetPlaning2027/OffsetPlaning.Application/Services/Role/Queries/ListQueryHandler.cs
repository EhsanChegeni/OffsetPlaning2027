using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Role;

namespace OffsetPlaning.Application.Services.Role.Queries
{
    public class ListQueryHandler : IRequestHandler<ListQuery, IReadOnlyList<Dto.Role.ListDto>?>
    {
        private readonly IRoleRepository _repository;

        public ListQueryHandler(IRoleRepository repository)
        {
            _repository = repository;
        }

        public async Task<IReadOnlyList<ListDto>?> Handle(ListQuery request, CancellationToken cancellationToken)
        {
            return await _repository.List();
        }
    }
}
