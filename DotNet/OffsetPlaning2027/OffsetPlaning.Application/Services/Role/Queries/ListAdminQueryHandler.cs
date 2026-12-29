using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Role;

namespace OffsetPlaning.Application.Services.Role.Queries
{
    public class ListAdminQueryHandler : IRequestHandler<ListAdminQuery, IReadOnlyList<Dto.Role.ListAdminDto>?>
    {
        private readonly IRoleRepository _repository;

        public ListAdminQueryHandler(IRoleRepository repository)
        {
            _repository = repository;
        }

        public async Task<IReadOnlyList<ListAdminDto>?> Handle(ListAdminQuery request, CancellationToken cancellationToken)
        {
            return await _repository.ListAdmin();
        }
    }
}
