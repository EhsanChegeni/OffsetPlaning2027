-- ============================================================
-- AsanSoftAuth :: ثبت کلاینت برنامهٔ OffsetPlaning در سرور هویت
-- روی سرور تست 172.20.20.12 و دیتابیس AsanSoftAuth اجرا شود.
-- client_id = offsetplaning ، app_code = offsetplaning
-- کلید محرمانهٔ کلاینت: op-client-secret-7c1f5a9e4b2d6f80a3c9e1d5b7f2a4c6
-- (همان مقدار در appsettings.json برنامه تنظیم شده است)
-- ============================================================
USE [AsanSoftAuth];
GO

DECLARE @SecretHash NVARCHAR(128) = N'614e5854016e797537870cf3e946513fe76350bdd14460d78f6ad2598cc58bde';
DECLARE @RedirectUris NVARCHAR(MAX) = N'http://localhost:5200/signin-oidc' + CHAR(10) + N'https://172.20.25.26:7240/signin-oidc';
DECLARE @PostLogoutUris NVARCHAR(MAX) = N'https://172.20.25.26:7240/';

IF EXISTS (SELECT 1 FROM dbo.Clients WHERE ClientId = N'offsetplaning')
BEGIN
    UPDATE dbo.Clients
    SET AppCode = N'offsetplaning',
        DisplayName = N'برنامه‌ریزی و تولید افست',
        Description = N'نسخه وب برنامه‌ریزی و تولید افست',
        ClientSecretHash = @SecretHash,
        RedirectUris = @RedirectUris,
        PostLogoutRedirectUris = @PostLogoutUris,
        Scopes = N'openid profile email',
        IsPublic = 0,
        IsActive = 1
    WHERE ClientId = N'offsetplaning';
END
ELSE
BEGIN
    INSERT INTO dbo.Clients
        (ClientId, AppCode, DisplayName, Description, ClientSecretHash, RedirectUris, PostLogoutRedirectUris, Scopes, IsPublic, IsActive, CreatedAt, OpenInNewTab)
    VALUES
        (N'offsetplaning', N'offsetplaning', N'برنامه‌ریزی و تولید افست', N'نسخه وب برنامه‌ریزی و تولید افست',
         @SecretHash, @RedirectUris, @PostLogoutUris, N'openid profile email', 0, 1, SYSDATETIMEOFFSET(), 1);
END
GO

-- دسترسی ورود به برنامه برای کاربران تست (در صورت وجود کاربر)
INSERT INTO dbo.UserAppAccesses (UserId, AppCode)
SELECT u.Id, N'offsetplaning'
FROM dbo.Users AS u
WHERE u.Username IN (N'e.babaei', N'fanni')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.UserAppAccesses AS a WHERE a.UserId = u.Id AND a.AppCode = N'offsetplaning'
  );
GO
