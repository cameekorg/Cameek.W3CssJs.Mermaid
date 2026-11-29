using Cameek.W3CssJs.Mermaid.Samples;
using Cameek.W3CssJs.Mermaid.Samples.WebServer;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddRazorComponents().AddInteractiveServerComponents();

var app = builder.Build();
app.UseAntiforgery();
app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode()
    .AddAdditionalAssemblies(typeof(SampleRoutes).Assembly);
app.Run();
