using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.OpenIdConnect;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace OffsetPlaning.Pages
{
    public class LogoutModel : PageModel
    {
        private readonly IConfiguration _configuration;

        public LogoutModel(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        public async Task<IActionResult> OnGetAsync()
        {
            var postLogoutRedirectUri = _configuration["Oidc:PostLogoutRedirectUri"] ?? "/";
            await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
            var properties = new AuthenticationProperties { RedirectUri = postLogoutRedirectUri };
            return SignOut(properties, OpenIdConnectDefaults.AuthenticationScheme);
        }
    }
}
