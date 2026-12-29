using MediatR;

namespace OffsetPlaning.Application.Services.RoleAction.Queries
{
    public class GetAllowRoleActionQuery : IRequest<bool>
    {
        public string? RoleId { get; set; }
        public string? ActionId { get; set; }

        public GetAllowRoleActionQuery(string? roleId, string? actionId)
        {
            RoleId = roleId;
            ActionId = actionId;
        }
    }
}
