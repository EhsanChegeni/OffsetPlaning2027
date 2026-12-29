using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Admin;

namespace OffsetPlaning.Application.Services.Admin.Queries
{
    public class ListQueryHandler : IRequestHandler<ListQuery, IReadOnlyList<Dto.Admin.ListDto>?>
    {
        private readonly IAdminRepository _adminRepository;

        public ListQueryHandler(IAdminRepository adminRepository)
        {
            _adminRepository = adminRepository;
        }

        public async Task<IReadOnlyList<ListDto>?> Handle(ListQuery request, CancellationToken cancellationToken)
        {
            return await _adminRepository.List(request.Parameter);
        }
    }
}
