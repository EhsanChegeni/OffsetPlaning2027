using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Components;
using OffsetPlaning.Application.Services.Admin.Commands;
using OffsetPlaning.Application.Services.Admin.Queries;
using OffsetPlaning.Dto;

namespace OffsetPlaning.Components.Pages.Admin
{
    [Authorize]
    public partial class Index
    {
        protected override string PageUrl => "/Admin/List";
        [Inject] public IMediator Mediator { get; set; } = default!;
        [Inject] public NavigationManager Nav { get; set; } = default!;

        public IReadOnlyList<Dto.Admin.ListDto>? Admins { get; set; }
        public Dto.Admin.ListParameter SearchParameter { get; set; } = new();
        public int TotalItems { get; set; }
        public Dto.Admin.AddDto NewAdmin { get; set; } = new();
        public IReadOnlyList<Dto.Role.ListDto>? Roles { get; set; }

        public Shared.Modal.DialogModal NewModal { get; set; } = default!;
        public Dto.MessageDto? Message { get; set; }

        public int CurrentPage => SearchParameter.PageSize <= 0 ? 0 : SearchParameter.CurrentRow / SearchParameter.PageSize;

        protected override async Task OnInitializedAsync()
        {
            await base.OnInitializedAsync();
            await List();
            Roles = await Mediator.Send(new Application.Services.Role.Queries.ListQuery());
        }

        public async Task List()
        {
            Admins = await Mediator.Send(new ListQuery(SearchParameter));
            TotalItems = Admins is not null && Admins.Any() ? Admins[0].TotalItem : 0;
        }

        public async Task Search()
        {
            SearchParameter.CurrentRow = 0;
            await List();
        }

        public async Task OnPageChanged(int page)
        {
            SearchParameter.CurrentRow = page * SearchParameter.PageSize;
            await List();
        }

        public async Task OnPageSizeChanged(int size)
        {
            SearchParameter.PageSize = size;
            SearchParameter.CurrentRow = 0;
            await List();
        }

        public async Task New()
        {
            Message = null;
            var result = await Mediator.Send(new AddCommand(NewAdmin));
            if (!result.Status)
            {
                Message = new MessageDto(result.Message);
                return;
            }
            Message = new MessageDto(MessageStatus.success, result.Message);
            Nav.NavigateTo($"/Admin/{result.ModelId}");
        }

        public Shared.SearchContent SearchContentComponent { get; set; } = default!;
        public bool ShowSearchContentVisible { get; set; } = false;

        public void ShowSearchContent(bool visible)
        {
            ShowSearchContentVisible = visible;
            SearchContentComponent.ShowSearch(visible);
        }
    }
}
