using MediatR;
using OffsetPlaning.Dto.Admin;

namespace OffsetPlaning.Application.Services.Admin.Commands
{
    public class AddCommand : IRequest<Dto.ResultDto>
    {
        public Dto.Admin.AddDto? Admin { get; set; }

        public AddCommand(AddDto? admin)
        {
            Admin = admin;
        }
    }
}
