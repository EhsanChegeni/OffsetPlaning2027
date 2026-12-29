using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Infrastructure.Persistence.Dapper;
using OffsetPlaning.Infrastructure.Repositories;

namespace OffsetPlaning.Infrastructure
{
    public static class ServiceInjection
    {
        public static IServiceCollection AddOffsetPlaningServices(this IServiceCollection services, IConfiguration configuration)
        {
            services.AddSingleton<DapperContext>();
            services.AddScoped<IAdminRepository, AdminRepository>();
            services.AddScoped<IRoleRepository, RoleRepository>();
            services.AddScoped<IRoleActionRepository, RoleActionRepository>();
            services.AddScoped<IOrderRepository, OrderRepository>();

            services.AddMediatR(cfg =>
                cfg.RegisterServicesFromAssemblyContaining<Application.Services.RoleAction.Queries.GetAllowRoleActionQueryHandler>());

            return services;
        }
    }
}
