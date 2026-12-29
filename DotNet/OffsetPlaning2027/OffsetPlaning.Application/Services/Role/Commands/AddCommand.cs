using MediatR;
using OffsetPlaning.Dto.Role;

namespace OffsetPlaning.Application.Services.Role.Commands
{
    public class AddCommand : IRequest<Dto.ResultDto>
    {
        public Dto.Role.AddDto? Role { get; set; }

        public AddCommand(AddDto? role)
        {
            Role = role;
        }
    }
}
