using MediatR;
using OffsetPlaning.Dto.Admin;

namespace OffsetPlaning.Application.Services.Admin.Commands
{
    public class UpdateCommand : IRequest<Dto.ResultDto>
    {
        public Dto.Admin.GetAdminDto? Admin { get; set; }

        public UpdateCommand(GetAdminDto? admin)
        {
            Admin = admin;
        }
    }
}
