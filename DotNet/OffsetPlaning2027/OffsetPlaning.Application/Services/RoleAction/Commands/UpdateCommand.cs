using MediatR;
using OffsetPlaning.Dto.RoleAction;

namespace OffsetPlaning.Application.Services.RoleAction.Commands
{
    public class UpdateCommand : IRequest<Dto.MessageDto>
    {
        public string? RoleId { get; set; }
        public List<Dto.RoleAction.SpRoleActionsDto>? Actions { get; set; }

        public UpdateCommand(string? roleId, List<SpRoleActionsDto>? actions)
        {
            RoleId = roleId;
            Actions = actions;
        }
    }
}
