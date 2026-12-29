using MediatR;

namespace OffsetPlaning.Application.Services.Admin.Queries
{
    public class GetAdminQuery : IRequest<Dto.Admin.GetAdminDto?>
    {
        public int? AdminId { get; set; }

        public GetAdminQuery(int? adminId)
        {
            AdminId = adminId;
        }
    }
}
