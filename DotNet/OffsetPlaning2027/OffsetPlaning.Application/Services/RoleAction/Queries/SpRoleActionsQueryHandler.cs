using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.RoleAction;

namespace OffsetPlaning.Application.Services.RoleAction.Queries
{
    public class SpRoleActionsQueryHandler : IRequestHandler<SpRoleActionsQuery, List<Dto.RoleAction.SpRoleActionsDto>?>
    {
        private readonly IRoleActionRepository _repository;

        public SpRoleActionsQueryHandler(IRoleActionRepository repository)
        {
            _repository = repository;
        }

        public async Task<List<SpRoleActionsDto>?> Handle(SpRoleActionsQuery request, CancellationToken cancellationToken)
        {
            return await _repository.SpRoleActions(request.roleId);
        }
    }
}
