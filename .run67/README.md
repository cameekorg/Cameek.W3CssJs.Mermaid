# Cameek.W3CssJs.Mermaid project actions

Start Run67 from this checkout or one of its subdirectories.

```bash
cd /path/to/Cameek.W3CssJs.Mermaid
run67
```

Choose an action in the project favorites tab. Each flow locates the checkout with
`git rev-parse --show-toplevel`, so the same favorite works from a sample folder.

| Action | Purpose |
| --- | --- |
| [♻️ Restore](flows/dotnet/restore.run67.yaml) | Restore the root `.slnx` solution |
| [🔨 Build](flows/dotnet/build.run67.yaml) | Build in Release |
| [🧪 Test](flows/dotnet/test.run67.yaml) | Run the release and project command regression suites |
| [📦 Package](flows/dotnet/package.run67.yaml) | Create local NuGet packages |
| [🧹 Cleanup](flows/dotnet/cleanup.run67.yaml) | Confirm cleaning generated Debug and Release output |
| [▶️ Run WebServer](flows/dotnet/run-webserver.run67.yaml) / [🔄 Run & Watch WebServer](flows/dotnet/watch-webserver.run67.yaml) | Start the Blazor Server sample on port 5092, optionally with Hot Reload |
| [▶️ Run WebAssembly](flows/dotnet/run-webassembly.run67.yaml) / [🔄 Run & Watch WebAssembly](flows/dotnet/watch-webassembly.run67.yaml) | Start the Blazor WebAssembly PWA sample on port 5093, optionally with Hot Reload |
| [🌿 Git status](flows/git/status.run67.yaml) | Show the branch, version and local changes |
| [📸 Git snapshot](flows/git/create-git-project-snapshot.run67.yaml) | Archive committed source, recent commit patches and checksums |
| [🏷️ Increase version](flows/git/increase-version.run67.yaml) | Preview and apply a patch/minor/major version change |
| [🏷️ Tag current version](flows/git/tag-latest-version.run67.yaml) | Preview and push the current committed version tag |
| [🚀 Increase & release](flows/git/increase-and-release-version.run67.yaml) | Preview, confirm, bump, commit, push and tag |

Build, restore and clean invoke `dotnet` at the solution root. Package invokes
`dotnet pack` inside the Razor library to select its .NET 10 SDK and writes to
`artifacts/nuget/`. Test runs the two regression suites as separate steps.

Each sample favorite opens a terminal in the selected host directory. **Run**
executes `dotnet run --configuration Release`. **Run & Watch** executes
`dotnet watch` with the SDK’s default Debug configuration. Press Ctrl+C to stop the host.

A matching version tag starts the NuGet and private image workflows. For an image-only release, run **Publish private Mermaid test images** on `main` from GitHub Actions.

The three version entrypoints are `.scripts/increase-version.sh`,
`.scripts/tag-latest-version.sh` and `.scripts/increase-and-tag-version.sh`.
The version actions expose `bumpType` (`patch`, `minor`, `major`, default `patch`).
Use the scripts directly for custom versions, interactive selection and dry runs;
see [the script guide](../.scripts/README.md).

Each snapshot creates a new directory under `artifacts/snapshots/` with an archive
of the committed source, a patch for the requested recent commits and SHA-256 checksums.
