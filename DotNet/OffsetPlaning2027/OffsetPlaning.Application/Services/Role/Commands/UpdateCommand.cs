using MediatR;
using OffsetPlaning.Dto.Role;

namespace OffsetPlaning.Application.Services.Role.Commands
{
    public class UpdateCommand : IRequest<Dto.MessageDto>
    {
        public Dto.Role.GetDto? Role { get; set; }

        public UpdateCommand(GetDto? role)
        {
            Role = role;
        }
    }
}
