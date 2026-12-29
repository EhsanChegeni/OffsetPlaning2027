using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Admin;

namespace OffsetPlaning.Application.Services.Admin.Queries
{
    public class GetAdminQueryHandler : IRequestHandler<GetAdminQuery, Dto.Admin.GetAdminDto?>
    {
        private readonly IAdminRepository _adminRepository;

        public GetAdminQueryHandler(IAdminRepository adminRepository)
        {
            _adminRepository = adminRepository;
        }

        public async Task<GetAdminDto?> Handle(GetAdminQuery request, CancellationToken cancellationToken)
        {
            return await _adminRepository.GetAdmin(request.AdminId);
        }
    }
}
