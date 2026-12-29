using MediatR;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Application.Services.Role.Commands
{
    public class DeleteCommandHandler : IRequestHandler<DeleteCommand, Dto.MessageDto>
    {
        private readonly IRoleRepository _repository;

        public DeleteCommandHandler(IRoleRepository repository)
        {
            _repository = repository;
        }

        public async Task<MessageDto> Handle(DeleteCommand request, CancellationToken cancellationToken)
        {
            return await _repository.Delete(request.RoleId);
        }
    }
}
