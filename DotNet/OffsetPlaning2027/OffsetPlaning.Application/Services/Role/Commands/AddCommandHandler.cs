using MediatR;
using OffsetPlaning.Domain.Interfaces;

namespace OffsetPlaning.Application.Services.Role.Commands
{
    public class AddCommandHandler : IRequestHandler<AddCommand, Dto.ResultDto>
    {
        private readonly IRoleRepository _repository;

        public AddCommandHandler(IRoleRepository repository)
        {
            _repository = repository;
        }

        public async Task<Dto.ResultDto> Handle(AddCommand request, CancellationToken cancellationToken)
        {
            return await _repository.Add(request.Role);
        }
    }
}
