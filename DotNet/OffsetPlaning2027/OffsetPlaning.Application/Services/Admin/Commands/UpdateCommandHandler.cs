using MediatR;
using OffsetPlaning.Domain.Interfaces;

namespace OffsetPlaning.Application.Services.Admin.Commands
{
    public class UpdateCommandHandler : IRequestHandler<UpdateCommand, Dto.ResultDto>
    {
        private readonly IAdminRepository _adminRepository;

        public UpdateCommandHandler(IAdminRepository adminRepository)
        {
            _adminRepository = adminRepository;
        }

        public async Task<Dto.ResultDto> Handle(UpdateCommand request, CancellationToken cancellationToken)
        {
            return await _adminRepository.Update(request.Admin);
        }
    }
}
