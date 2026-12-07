# Developing Cameek.W3CssJs.Mermaid

## Project layout

- `Cameek.W3CssJs.Mermaid/` contains the Razor class library published to NuGet.
- `samples/Cameek.W3CssJs.Mermaid.Samples/` contains demo pages and components shared by both hosts. Add new demos here so they run in both environments.
- `samples/Cameek.W3CssJs.Mermaid.Samples.WebServer/` and `samples/Cameek.W3CssJs.Mermaid.Samples.WebAssembly/` contain the server host and standalone WebAssembly PWA. Keep hosting, startup and PWA assets in the appropriate host.

Refresh Mermaid with `bash .scripts/download-mermaid.sh`. Keep the ESM entry point and the chunks it imports together under `wwwroot/`, along with the upstream MIT notice. Exercise rendering a diagram in both hosts when updating the bundled distribution or `PathsMermaid`.

## Build and verify

Use the SDK selected by `global.json`. From the repository root, build all four projects and run the release and project script tests.

```bash
dotnet build Cameek.W3CssJs.Mermaid.slnx -c Release
bash .scripts/test-release-scripts.sh
bash .scripts/test-project-scripts.sh
```

To try a change in a browser, start either host with `dotnet run --project samples/Cameek.W3CssJs.Mermaid.Samples.WebServer` or `dotnet run --project samples/Cameek.W3CssJs.Mermaid.Samples.WebAssembly`. The Run67 favorites include Run and Watch for each host. When editing a flow, show the native command and arguments, give each step a brief purpose comment and an emoji title, and leave a blank line between steps. [Run67 actions](.run67/README.md)

## Package and release

- `bash .scripts/pack-library.sh` writes local NuGet artifacts under `artifacts/nuget/`. Verify the packaged assets and license notices when changing distribution contents.
- The library project holds the package version. Release tags use `v<version>`. The NuGet workflow verifies the tag, and the image workflow smoke-tests both sample hosts and checks GHCR package visibility. Follow the workflow conventions when editing these jobs. [Workflow instructions](.github/AGENTS.md)
