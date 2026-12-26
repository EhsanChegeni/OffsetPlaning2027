using OffsetPlaning.Components;
using System.Net;

var builder = WebApplication.CreateBuilder(args);
if (builder.Environment.IsDevelopment())
{
    builder.WebHost.ConfigureKestrel((context, options) =>
    {
        var host = Dns.GetHostEntry(Dns.GetHostName());
        if (host.AddressList.Any())
        {
            options.Listen(IPAddress.Parse("172.20.25.26"), 7240, listenOptions =>
            {
                listenOptions.UseHttps();
            });
        }
    });
}
// Add services to the container.
builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
    app.UseHsts();
}
app.UseStatusCodePagesWithReExecute("/not-found", createScopeForStatusCodePages: true);
app.UseHttpsRedirection();

app.UseAntiforgery();

app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();

app.Run();
