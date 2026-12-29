using MediatR;

namespace OffsetPlaning.Application.Services.Role.Commands
{
    public class DeleteCommand : IRequest<Dto.MessageDto>
    {
        public string? RoleId { get; set; }

        public DeleteCommand(string? roleId)
        {
            RoleId = roleId;
        }
    }
}
