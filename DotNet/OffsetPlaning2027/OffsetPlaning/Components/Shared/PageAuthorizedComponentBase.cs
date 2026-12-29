using System.Security.Claims;
using MediatR;
using Microsoft.AspNetCore.Components;
using Microsoft.AspNetCore.Components.Authorization;
using OffsetPlaning.Application.Services.RoleAction.Queries;

namespace OffsetPlaning.Components.Shared
{
    public abstract class PageAuthorizedComponentBase : ComponentBase
    {
        [Inject] public IMediator Mediator { get; set; } = default!;
        [Inject] public AuthenticationStateProvider AuthStateProvider { get; set; } = default!;
        [Inject] public NavigationManager Navigation { get; set; } = default!;

        protected abstract string PageUrl { get; }
        protected bool IsAuthorized;

        protected override async Task OnInitializedAsync()
        {
            var authState = await AuthStateProvider.GetAuthenticationStateAsync();
            var user = authState.User;
            if (user.Identity?.IsAuthenticated != true)
            {
                Navigation.NavigateTo("/Login", forceLoad: true);
                return;
            }

            var roleId = user.Claims.FirstOrDefault(e => e.Type == ClaimTypes.Role)?.Value;
            var allowed = await Mediator.Send(new GetAllowRoleActionQuery(roleId, PageUrl));
            if (!allowed)
            {
                Navigation.NavigateTo("/AccessDenied", forceLoad: true);
                return;
            }

            IsAuthorized = true;
        }
    }
}
