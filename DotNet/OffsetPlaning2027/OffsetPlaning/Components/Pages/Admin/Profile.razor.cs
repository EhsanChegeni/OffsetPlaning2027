using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using Microsoft.AspNetCore.Components.Authorization;
using OffsetPlaning.Application.Services.Admin.Queries;
using OffsetPlaning.Dto;
using System.Security.Claims;

namespace OffsetPlaning.Components.Pages.Admin
{
    [Authorize]
    public partial class Profile
    {
        protected override string PageUrl => "/Admin/Profile";
        [Inject] public AuthenticationStateProvider AuthenticationStateProvider { get; set; } = default!;
        [Inject] public IMediator Mediator { get; set; } = default!;
        public int? AdminId { get; set; }
        public Dto.MessageDto? Message { get; set; }
        public Dto.Admin.GetAdminDto? Admin { get; set; }
        public string DisplayName { get; set; } = "-";

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            var authState = await AuthenticationStateProvider.GetAuthenticationStateAsync();
            AdminId = int.Parse(authState.User.Claims.Where(e => e.Type == ClaimTypes.NameIdentifier).Select(e => e.Value).SingleOrDefault() ?? "0");
            DisplayName = authState.User.Claims.Where(e => e.Type == ClaimTypes.Name).Select(e => e.Value).SingleOrDefault() ?? "-";
            if (AdminId.HasValue)
                Admin = await Mediator.Send(new GetAdminQuery(AdminId));
        }
    }
}
