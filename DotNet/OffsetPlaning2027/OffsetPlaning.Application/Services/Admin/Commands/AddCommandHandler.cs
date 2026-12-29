using MediatR;
using OffsetPlaning.Domain.Interfaces;

namespace OffsetPlaning.Application.Services.Admin.Commands
{
    public class AddCommandHandler : IRequestHandler<AddCommand, Dto.ResultDto>
    {
        private readonly IAdminRepository _adminRepository;

        public AddCommandHandler(IAdminRepository adminRepository)
        {
            _adminRepository = adminRepository;
        }

        public async Task<Dto.ResultDto> Handle(AddCommand request, CancellationToken cancellationToken)
        {
            return await _adminRepository.Add(request.Admin);
        }
    }
}
