using MediatR;
using OffsetPlaning.Domain.Interfaces;

namespace OffsetPlaning.Application.Services.RoleAction.Queries
{
    public class GetAllowRoleActionQueryHandler : IRequestHandler<GetAllowRoleActionQuery, bool>
    {
        private readonly IRoleActionRepository _roleActionRepository;

        public GetAllowRoleActionQueryHandler(IRoleActionRepository roleActionRepository)
        {
            _roleActionRepository = roleActionRepository;
        }

        public async Task<bool> Handle(GetAllowRoleActionQuery request, CancellationToken cancellationToken)
        {
            return await _roleActionRepository.GetAllowRole(request.RoleId, request.ActionId);
        }
    }
}
