using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Application.Services.Role.Commands
{
    public class UpdateCommandHandler : IRequestHandler<UpdateCommand, Dto.MessageDto>
    {
        private readonly IRoleRepository _repository;

        public UpdateCommandHandler(IRoleRepository repository)
        {
            _repository = repository;
        }

        public async Task<MessageDto> Handle(UpdateCommand request, CancellationToken cancellationToken)
        {
            return await _repository.Update(request.Role);
        }
    }
}
