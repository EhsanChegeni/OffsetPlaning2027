using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Application.Services.RoleAction.Commands
{
    public class UpdateCommandHandler : IRequestHandler<UpdateCommand, Dto.MessageDto>
    {
        private readonly IRoleActionRepository _repository;

        public UpdateCommandHandler(IRoleActionRepository repository)
        {
            _repository = repository;
        }

        public async Task<MessageDto> Handle(UpdateCommand request, CancellationToken cancellationToken)
        {
            return await _repository.Update(request.RoleId, request.Actions);
        }
    }
}
