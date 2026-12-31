using SteamKit2;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

// This bridge deliberately exposes capability/status only. It does not accept
// passwords, Steam Guard codes, refresh tokens, or other account secrets.
app.MapGet("/health", () => Results.Ok(new
{
    service = "steamkit-bridge",
    status = "ready",
    authenticated = false
}));

app.MapGet("/api/steam/capabilities", () => Results.Ok(new
{
    integration = "SteamKit2",
    assemblyVersion = typeof(SteamClient).Assembly.GetName().Version?.ToString(),
    localLibraryDiscovery = false,
    accountSession = "not configured",
    operations = new[] { "capability discovery" },
    note = "Local library discovery is handled by the Flutter app's VDF and appmanifest readers."
}));

app.Run();
