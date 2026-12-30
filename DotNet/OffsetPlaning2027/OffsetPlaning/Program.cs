using System.Net;
using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.OpenIdConnect;
using Microsoft.IdentityModel.Protocols.OpenIdConnect;
using Microsoft.IdentityModel.Tokens;
using OffsetPlaning;
using OffsetPlaning.Components;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Infrastructure;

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

builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents();
builder.Services.AddRazorPages();

builder.Services.AddOffsetPlaningServices(builder.Configuration);
builder.Services.AddScoped<OffsetPlaning.Services.Notifications.IToastService, OffsetPlaning.Services.Notifications.ToastService>();
builder.Services.AddHttpContextAccessor();

// تنظیمات OIDC (بخش «Oidc» در appsettings)
var oidcSection = builder.Configuration.GetSection("Oidc");
var oidcAuthority = oidcSection["Authority"] ?? "http://localhost:5200";
var oidcClientId = oidcSection["ClientId"] ?? "offsetplaning";
var oidcClientSecret = oidcSection["ClientSecret"] ?? string.Empty;
var oidcAppCode = oidcSection["AppCode"] ?? "offsetplaning";
var oidcRequireHttpsMetadata = bool.TryParse(oidcSection["RequireHttpsMetadata"], out var rh) && rh;

// واکشی دستی metadata و کلیدهای امضای Auth (مثل پروژه جانمایی)
OpenIdConnectConfiguration? oidcConfiguration = null;
try
{
    var configuration = new OpenIdConnectConfiguration();
    var httpHandler = new HttpClientHandler
    {
        ServerCertificateCustomValidationCallback = HttpClientHandler.DangerousAcceptAnyServerCertificateValidator
    };
    using var httpClient = new HttpClient(httpHandler) { Timeout = TimeSpan.FromSeconds(10) };
    var discoveryJson = await httpClient.GetStringAsync(oidcAuthority + "/.well-known/openid-configuration");
    using var discoveryDoc = JsonDocument.Parse(discoveryJson);
    var root = discoveryDoc.RootElement;
    configuration.AuthorizationEndpoint = root.GetProperty("authorization_endpoint").GetString()!;
    configuration.TokenEndpoint = root.GetProperty("token_endpoint").GetString()!;
    configuration.UserInfoEndpoint = root.GetProperty("userinfo_endpoint").GetString()!;
    configuration.JwksUri = root.GetProperty("jwks_uri").GetString()!;
    configuration.Issuer = root.GetProperty("issuer").GetString()!;
    if (root.TryGetProperty("end_session_endpoint", out var endSession))
        configuration.EndSessionEndpoint = endSession.GetString();

    var jwksJson = await httpClient.GetStringAsync(configuration.JwksUri);
    var jwks = new JsonWebKeySet(jwksJson);
    foreach (var key in jwks.Keys)
        configuration.SigningKeys.Add(key);

    oidcConfiguration = configuration;
}
catch (Exception ex)
{
    // اگر سرور هویت در زمان اجرا در دسترس نباشد، برنامه بالا می‌آید و handler خودش discovery را دوباره می‌گیرد.
    Console.WriteLine($"OIDC discovery failed at startup: {ex.Message}");
}

builder.Services.AddAuthentication(options =>
{
    options.DefaultScheme = CookieAuthenticationDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = OpenIdConnectDefaults.AuthenticationScheme;
})
.AddCookie(options =>
{
    options.Cookie.Name = "app.offsetplaning";
    options.Cookie.SameSite = SameSiteMode.Lax;
    options.LoginPath = "/Login";
    options.AccessDeniedPath = "/AccessDenied";
    options.ExpireTimeSpan = TimeSpan.FromDays(1);
})
.AddOpenIdConnect(options =>
{
    options.Authority = oidcAuthority;
    options.ClientId = oidcClientId;
    options.ClientSecret = oidcClientSecret;
    options.RequireHttpsMetadata = oidcRequireHttpsMetadata;
    if (!oidcRequireHttpsMetadata)
    {
        var handler = new HttpClientHandler
        {
            ServerCertificateCustomValidationCallback = HttpClientHandler.DangerousAcceptAnyServerCertificateValidator
        };
        options.BackchannelHttpHandler = handler;
        options.Backchannel = new HttpClient(handler);
    }
    options.ResponseType = "code";
    options.UsePkce = true;
    options.SaveTokens = false;
    options.MapInboundClaims = false;
    if (oidcConfiguration is not null)
        options.Configuration = oidcConfiguration;
    options.ProtocolValidator = new LaxOidcProtocolValidator();
    options.CallbackPath = "/signin-oidc";
    options.Scope.Clear();
    options.Scope.Add("openid");
    options.Scope.Add("profile");
    options.Scope.Add("email");
    options.TokenValidationParameters.NameClaimType = "name";
    options.TokenValidationParameters.RoleClaimType = "role";

    options.Events.OnRemoteFailure = context =>
    {
        context.Response.Redirect("/AccessDenied");
        context.HandleResponse();
        return Task.CompletedTask;
    };

    options.Events.OnTokenValidated = async context =>
    {
        var preferredUsername = context.Principal?.FindFirst("preferred_username")?.Value;
        if (string.IsNullOrWhiteSpace(preferredUsername))
        {
            context.Fail("preferred_username claim is missing");
            return;
        }

        using var scope = context.HttpContext.RequestServices.CreateScope();
        var adminRepository = scope.ServiceProvider.GetRequiredService<IAdminRepository>();
        var admin = await adminRepository.GetByUsername(preferredUsername);
        if (admin is null || !admin.Active)
        {
            context.Fail("کاربر در برنامهٔ افست تعریف نشده یا غیرفعال است");
            return;
        }

        // کنترل دسترسی ورود به برنامه (app_access از Auth)
        var appAccessClaims = context.Principal?.Claims
            .Where(c => c.Type == "app_access")
            .Select(c => c.Value)
            .ToList() ?? new List<string>();
        var hasAppAccess = appAccessClaims.Any(v =>
            v == oidcAppCode ||
            v.Contains("\"" + oidcAppCode + "\"") ||
            v.Contains(oidcAppCode));
        if (!hasAppAccess)
        {
            context.Fail("حساب شما اجازهٔ ورود به این برنامه را ندارد");
            return;
        }

        var originalSub = context.Principal?.FindFirst("sub")?.Value;
        var authDisplayName = context.Principal?.FindFirst("name")?.Value;
        if (string.IsNullOrWhiteSpace(authDisplayName))
            authDisplayName = $"{admin.Name} {admin.Lastname}".Trim();

        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, admin.AdminId.ToString()),
            new(ClaimTypes.Name, authDisplayName),
            new("name", authDisplayName),
            new(ClaimTypes.Role, admin.RoleId ?? ""),
            new("preferred_username", preferredUsername),
        };
        if (!string.IsNullOrEmpty(originalSub))
            claims.Add(new Claim("sub", originalSub));
        foreach (var c in context.Principal?.Claims.Where(c => c.Type == "app_access") ?? Enumerable.Empty<Claim>())
            claims.Add(new Claim("app_access", c.Value));
        foreach (var c in context.Principal?.Claims.Where(c => c.Type == "email") ?? Enumerable.Empty<Claim>())
            claims.Add(new Claim("email", c.Value));

        context.Principal = new ClaimsPrincipal(new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme));
    };
});

builder.Services.AddAuthorization(options =>
{
    options.AddPolicy("app-access", policy =>
        policy.RequireAuthenticatedUser()
              .RequireClaim("app_access", oidcAppCode));
});

builder.Services.AddCascadingAuthenticationState();

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.UseAntiforgery();

app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();
app.MapRazorPages();
app.MapExportEndpoints();

app.Run();

internal sealed class LaxOidcProtocolValidator : OpenIdConnectProtocolValidator
{
    public LaxOidcProtocolValidator()
    {
        RequireStateValidation = false;
        RequireState = false;
        RequireSub = false;
        RequireNonce = false;
    }

    protected override void ValidateIdToken(OpenIdConnectProtocolValidationContext validationContext)
    {
        ArgumentNullException.ThrowIfNull(validationContext);
        ArgumentNullException.ThrowIfNull(validationContext.ValidatedIdToken);

        if (IdTokenValidator is not null)
        {
            try
            {
                IdTokenValidator(validationContext.ValidatedIdToken, validationContext);
            }
            catch (Exception ex)
            {
                throw new OpenIdConnectProtocolException("IdToken validation failed", ex);
            }
            return;
        }

        var idToken = validationContext.ValidatedIdToken;
        if (idToken.Payload.Aud.Count == 0)
            throw new OpenIdConnectProtocolException("aud claim missing");
        if (!idToken.Payload.Expiration.HasValue)
            throw new OpenIdConnectProtocolException("exp claim missing");
        if (idToken.Payload.Iss is null)
            throw new OpenIdConnectProtocolException("iss claim missing");
        if (RequireSub && string.IsNullOrWhiteSpace(idToken.Payload.Sub))
            throw new OpenIdConnectProtocolException("sub claim missing");
    }
}
