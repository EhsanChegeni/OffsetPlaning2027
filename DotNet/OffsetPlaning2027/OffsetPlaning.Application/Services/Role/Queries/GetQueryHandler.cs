using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Role;

namespace OffsetPlaning.Application.Services.Role.Queries
{
    public class GetQueryHandler : IRequestHandler<GetQuery, Dto.Role.GetDto?>
    {
        private readonly IRoleRepository _repository;

        public GetQueryHandler(IRoleRepository repository)
        {
            _repository = repository;
        }

        public async Task<GetDto?> Handle(GetQuery request, CancellationToken cancellationToken)
        {
            return await _repository.Get(request.RoleId);
        }
    }
}
