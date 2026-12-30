using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using OffsetPlaning.Application.Services.Admin.Queries;
using OffsetPlaning.Dto;
using OffsetPlaning.Services.Notifications;

namespace OffsetPlaning.Components.Pages.Admin
{
    [Authorize]
    public partial class Detail
    {
        protected override string PageUrl => "/Admin/Detail";
        [Parameter] public int? AdminId { get; set; }
        [Inject] public IMediator Mediator { get; set; } = default!;
        [Inject] public IToastService Toast { get; set; } = default!;
        public Dto.Admin.GetAdminDto? Admin { get; set; }
        public IReadOnlyList<Dto.Role.ListDto>? Roles { get; set; }

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            if (AdminId.HasValue)
                Admin = await Mediator.Send(new GetAdminQuery(AdminId));
            Roles = await Mediator.Send(new Application.Services.Role.Queries.ListQuery());
        }

        public async Task Update()
        {
            if (Admin == null) return;
            var result = await Mediator.Send(new Application.Services.Admin.Commands.UpdateCommand(Admin));
            Notify(result);
        }

        private void Notify(ResultDto result)
        {
            if (result.Status) Toast.Success(result.Message);
            else Toast.Error(result.Message);
        }
    }
}
