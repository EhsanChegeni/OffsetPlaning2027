using MediatR;

namespace OffsetPlaning.Application.Services.RoleAction.Queries
{
    public class SpRoleActionsQuery : IRequest<List<Dto.RoleAction.SpRoleActionsDto>?>
    {
        public string? roleId { get; set; }

        public SpRoleActionsQuery(string? roleId)
        {
            this.roleId = roleId;
        }
    }
}
